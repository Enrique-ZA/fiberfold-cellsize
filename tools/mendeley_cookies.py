#!/usr/bin/env python3
"""Dump Mendeley/Cloudflare cookies after a successful small download, so
curl can fetch a large file with the same clearance.

Usage: mendeley_cookies.py
Writes CellSize/data/refsearch/mendeley_session.json
"""
import json
from playwright.sync_api import sync_playwright

SMALL = ("https://data.mendeley.com/public-files/datasets/bky3cs54z7/files/"
         "8254f682-3e7a-47a3-a792-d51afd112d03/file_downloaded")

with sync_playwright() as p:
    browser = p.firefox.launch(headless=True)
    ctx = browser.new_context(accept_downloads=True)
    page = ctx.new_page()
    page.goto("https://data.mendeley.com/", wait_until="domcontentloaded", timeout=90000)
    page.wait_for_timeout(8000)
    try:
        with page.expect_download(timeout=180000) as dl:
            try:
                page.goto(SMALL, timeout=90000)
            except Exception as e:
                if "Download is starting" not in str(e):
                    raise
        d = dl.value
        print("small download name:", d.suggested_filename)
        d.delete()
    except Exception as e:
        print("small download failed:", repr(e))
    cookies = ctx.cookies()
    ua = page.evaluate("navigator.userAgent")
    browser.close()

hdr = "; ".join(f"{c['name']}={c['value']}" for c in cookies)
json.dump({"cookie": hdr, "user_agent": ua}, open("data/refsearch/mendeley_session.json", "w"), indent=1)
print("cookie names:", [c["name"] for c in cookies])
