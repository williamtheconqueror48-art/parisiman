#!/usr/bin/env python3
"""Projection inputs: NFHS-5 TFR by state/UT (MoHFW Rajya Sabha answer
5 Dec 2023, Annexure A) + SRS Statistical Report 2021 TFR (Statement 24:
2021 total/rural/urban, bigger states; Statement 25: average TFR
2009-11 vs 2019-21 and % change). Parsed from raw PDFs' text layer."""
import csv, os, re, subprocess

ROOT = os.path.dirname(os.path.abspath(__file__))
RP = os.path.join(ROOT, "raw-projection")

nfhs_txt = subprocess.run(["pdftotext", "-layout",
    os.path.join(RP, "nfhs5-tfr-sansad-au248-2023-12-05.pdf"), "-"],
    capture_output=True, text=True).stdout
nfhs = {}
for line in nfhs_txt.splitlines():
    m = re.match(r"\s*(?:\d+\.)?\s+(.+?)\s{2,}([\d.]+)\s*$", line)
    if m and "Annexure" not in line:
        name = m.group(1).strip()
        if name not in ("States/UT",) and len(name) > 2:
            nfhs[name] = float(m.group(2))
print("NFHS parsed", len(nfhs), nfhs)

srs = open(os.path.join(RP, "srs2021.txt")).read().splitlines()
def find(pat):
    return next(i for i, l in enumerate(srs) if pat in l)

# Statement 24
i = find("Statement 24")
stmt24 = {}
for line in srs[i:i+40]:
    m = re.match(r"\s+(.+?)\s{2,}([\d.]+)\s+([\d.]+)\s+([\d.]+)\s*$", line)
    if m and "States/UTs" not in m.group(1):
        stmt24[m.group(1).strip()] = tuple(float(m.group(j)) for j in (2, 3, 4))
print("SRS stmt24", len(stmt24), stmt24)

# Statement 25 (total columns only: avg 2009-11, 2019-21, %change)
i = find("Statement 25")
stmt25 = {}
for line in srs[i:i+45]:
    m = re.match(r"\s*(.+?)\s{2,}([\d.]+)\s+([\d.]+)\s+(-?[\d.]+)\s+"
                 r"([\d.]+)\s+([\d.]+)\s+(-?[\d.]+)\s+([\d.]+)\s+([\d.]+)\s+(-?[\d.]+)\s*$", line)
    if m:
        stmt25[m.group(1).strip()] = (float(m.group(2)), float(m.group(3)), float(m.group(4)))
print("SRS stmt25", len(stmt25), stmt25)

rows = []
for name, tfr in nfhs.items():
    s24 = stmt24.get(name) or stmt24.get(name.replace(" & ", " & "))
    s25 = stmt25.get(name)
    rows.append(dict(
        state_ut=name, nfhs5_tfr_2019_21=tfr,
        srs2021_tfr_total=s24[0] if s24 else "",
        srs2021_tfr_rural=s24[1] if s24 else "",
        srs2021_tfr_urban=s24[2] if s24 else "",
        srs_avg_tfr_2009_11=s25[0] if s25 else "",
        srs_avg_tfr_2019_21=s25[1] if s25 else "",
        srs_tfr_pct_change_2009_11_to_2019_21=s25[2] if s25 else "",
        source=("NFHS-5 TFR: MoHFW Rajya Sabha Unstarred Q.248 answer 5 Dec 2023 "
                "Annexure A (sansad.in); SRS: SRS Statistical Report 2021 "
                "(Registrar General), Statements 24-25, bigger States/UTs only "
                "(pop. >=10m); SRS Statement 25 note: Andhra Pradesh, "
                "Jammu & Kashmir, Uttar Pradesh include Telangana, Ladakh, "
                "Uttarakhand respectively")))
with open(os.path.join(ROOT, "projection-inputs-tfr.csv"), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
print("rows", len(rows))
