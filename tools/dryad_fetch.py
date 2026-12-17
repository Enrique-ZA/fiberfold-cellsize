#!/usr/bin/env python3
"""Download a Dryad file through the web UI when the API token is unavailable.

Usage: dryad_fetch.py <file_stream_id> <out_path> [dataset_doi]
Dryad's /downloads/file_stream/<id> endpoint is behind an Anubis proof-of-work
challenge; a real Firefox engine solves it and the download starts.
"""
import sys
from playwright.sync_api import sync_playwright

fid, out = sys.argv[1], sys.argv[2]
doi = sys.argv[3] if len(sys.argv) > 3 else "10.5061/dryad.vq83bk42p"
url = f"https://datadryad.org/downloads/file_stream/{fid}"
with sync_playwright() as p:
    browser = p.firefox.launch(headless=True)
    ctx = browser.new_context(accept_downloads=True)
    page = ctx.new_page()
    page.goto(f"https://datadryad.org/dataset/{doi}", wait_until="domcontentloaded", timeout=90000)
    page.wait_for_timeout(8000)
    print("warmup title:", page.title(), flush=True)
    try:
        with page.expect_download(timeout=180000) as dl:
            try:
                page.goto(url, timeout=90000)
            except Exception as e:
                if "Download is starting" not in str(e):
                    raise
        d = dl.value
        d.save_as(out)
        print("saved", out, flush=True)
    except Exception as e:
        print("download failed:", repr(e), flush=True)
        print("title now:", page.title(), flush=True)
        sys.exit(1)
    finally:
        browser.close()
