#!/usr/bin/env python3
"""Fetch census2011.co.in district tables politely, with fetch log.
Lead/mirror source (unofficial). Resume-safe: existing raw files are
re-logged from disk (status recorded as 'cached') and not re-fetched.
"""
import csv, hashlib, os, re, subprocess, sys, threading, time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone, timedelta

BASE = "https://www.census2011.co.in"
ROOT = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(ROOT, "raw")
os.makedirs(os.path.join(RAW, "district"), exist_ok=True)
UA = ("Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
      "(KHTML, like Gecko) Chrome/120 Safari/537.36")
IST = timezone(timedelta(hours=5, minutes=30))
LOG = os.path.join(RAW, "fetch-log.csv")
SLEEP = 1.5  # per worker; 3 workers => <1 req/s aggregate
LOCK = threading.Lock()

STATES = ["andaman+and+nicobar+islands","andhra+pradesh","arunachal+pradesh",
 "assam","bihar","chandigarh","chhattisgarh","dadra+and+nagar+haveli",
 "daman+and+diu","delhi","goa","gujarat","haryana","himachal+pradesh",
 "jammu+and+kashmir","jharkhand","karnataka","kerala","lakshadweep",
 "madhya+pradesh","maharashtra","manipur","meghalaya","mizoram","nagaland",
 "orissa","puducherry","punjab","rajasthan","sikkim","tamil+nadu","tripura",
 "uttar+pradesh","uttarakhand","west+bengal"]

log_rows = {}
if os.path.exists(LOG):
    for r in csv.DictReader(open(LOG)):
        log_rows[r["url"]] = r

def save_log_locked():
    with LOCK: save_log()
def save_log():
    fields = ["url","fetched_at","http_status","sha256","bytes","local_path"]
    with open(LOG, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields); w.writeheader()
        for url in sorted(log_rows): w.writerow(log_rows[url])

def fetch(url, relpath):
    path = os.path.join(RAW, relpath)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path) and os.path.getsize(path) > 5000 and url in log_rows:
        return path
    if os.path.exists(path) and os.path.getsize(path) > 5000:
        data = open(path, "rb").read()
        log_rows[url] = dict(url=url, fetched_at="cached-previous-fetch",
            http_status="cached", sha256=hashlib.sha256(data).hexdigest(),
            bytes=len(data), local_path="raw/" + relpath)
        save_log_locked(); return path
    time.sleep(SLEEP)
    out = subprocess.run(["curl","-s","-A",UA,"-o",path,"-w","%{http_code}",url],
                         capture_output=True, text=True, timeout=60)
    status = out.stdout.strip()
    data = open(path,"rb").read() if os.path.exists(path) else b""
    log_rows[url] = dict(url=url,
        fetched_at=datetime.now(IST).isoformat(timespec="seconds"),
        http_status=status, sha256=hashlib.sha256(data).hexdigest(),
        bytes=len(data), local_path="raw/" + relpath)
    save_log()
    if status != "200":
        print(f"WARN {status} {url}", flush=True)
    return path

def main():
    # 1. paginated national district list (22 pages)
    for p in range(1, 23):
        fetch(f"{BASE}/district.php?page={p}", f"district-list-page-{p:02d}.html")
    print("list pages done", flush=True)
    # 2. per-state district list pages (35)
    for s in STATES:
        fetch(f"{BASE}/census/state/districtlist/{s}.html",
              f"state-{s.replace('+','-')}.html")
    print("state pages done", flush=True)
    # 3. parse list pages -> district detail URLs
    rows = []
    pat = re.compile(r'<a title="([^"]+)" href="(/census/district/[^"]+)">[^<]+</a></td>\s*'
                     r'<td class="alignleft"><a href="[^"]+">([^<]+)</a></td>\s*'
                     r'<td>([\d,]+)</td>', re.S)
    for p in range(1, 23):
        h = open(os.path.join(RAW, f"district-list-page-{p:02d}.html")).read()
        for name, href, state, pop in pat.findall(h):
            rows.append((name, href, state, int(pop.replace(",", ""))))
    print(f"parsed list rows: {len(rows)}", flush=True)
    with open(os.path.join(ROOT, "list-rows.csv"), "w", newline="") as f:
        w = csv.writer(f); w.writerow(["district","detail_path","state_mirror","persons_list"])
        w.writerows(rows)
    # 4. district detail pages (male/female)
    def one(row):
        name, href, state, pop = row
        fetch(BASE + href, f"district/{href.rsplit('/',1)[-1]}")
    with ThreadPoolExecutor(max_workers=3) as ex:
        for i, _ in enumerate(ex.map(one, rows), 1):
            if i % 50 == 0: print(f"detail {i}/{len(rows)}", flush=True)
    print("ALL FETCH DONE", len(rows), flush=True)

if __name__ == "__main__":
    main()
