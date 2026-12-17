#!/usr/bin/env python3
"""Download a Cloudflare-gated Mendeley Data file with a real Firefox engine.

Usage: mendeley_fetch.py <download_url> <out_path>
Only used when the plain curl download is challenged (HTTP 403 + cf-mitigated).
"""
import sys
from playwright.sync_api import sync_playwright

url, out = sys.argv[1], sys.argv[2]
with sync_playwright() as p:
    browser = p.firefox.launch(headless=True)
    ctx = browser.new_context(accept_downloads=True)
    page = ctx.new_page()
    # warm up on the dataset page so the challenge cookie is set
    page.goto("https://data.mendeley.com/", wait_until="domcontentloaded", timeout=90000)
    page.wait_for_timeout(12000)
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
