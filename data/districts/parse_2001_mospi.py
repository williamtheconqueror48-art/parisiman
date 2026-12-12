#!/usr/bin/env python3
"""Parse MOSPI Statistical Abstract 2006 Table 1.1/1.2 (Census 2001 final,
source: Office of Registrar General) from pdftotext -layout output."""
import csv, os, re
from collections import defaultdict

ROOT = os.path.dirname(os.path.abspath(__file__))
txt = open(os.path.join(ROOT, "raw-2001", "mospi.txt")).read().splitlines()

# Table 1.2 starts at first 'Table 1.2' header line with '( Census 2001 )'
start = next(i for i, l in enumerate(txt) if "Table 1.2 Area" in l)
# Table 1.3 start
end = next((i for i, l in enumerate(txt) if i > start and "Table 1.3-" in l), len(txt))
print("table1.2 lines", start, end)

# row: Name   area.dec   P M F   growth   rural urban   pop1991
row = re.compile(r"^(.+?)\s{2,}([\d,]+\.\d+)\*?\s+([\d,]+)\+?\s+([\d,]+)\+?\s+([\d,]+)\+?\s+"
                 r"(-?[\d.]+|\.\.)\s+([\d.]+|\.\.)\s+([\d.]+|\.\.)\s+([\d,]+)\s*$")
states, districts, cur = [], [], None
unparsed = []
for i in range(start, end):
    line = txt[i].rstrip()
    if not line.strip() or "Table 1.2" in line or "Census 2001" in line \
       or "India/ State" in line or "District" in line and "Population" in line \
       or line.strip().startswith(("1 ", "____", "P ", "Growth", "of Population")) \
       or "Decennial" in line or "Rural/Urban" in line:
        continue
    m = row.match(line.strip())
    if not m:
        if re.search(r"\d{5,}", line):
            unparsed.append((i + 1, line))
        continue
    name = m.group(1).strip().rstrip("+").strip()
    area, p, male, female = m.group(2), *(int(m.group(j).replace(",", "")) for j in (3, 4, 5))
    if name in ("A and N ISLANDS","DADRA and NAGAR HAVELI","DAMAN and DIU") or \
       (name == name.upper() and any(c.isalpha() for c in name)):
        cur = name
        states.append(dict(state=name, persons=p, males=male, females=female))
    else:
        districts.append(dict(district=name, state_2001=cur, persons=p,
                              males=male, females=female))
print("states", len(states), "districts", len(districts))
for s in states: print(s)
print("unparsed numeric lines:", len(unparsed))
for u in unparsed[:40]: print(u)
agg = defaultdict(lambda: [0, 0, 0, 0])
for d in districts:
    a = agg[d["state_2001"]]; a[0] += 1; a[1] += d["persons"]; a[2] += d["males"]; a[3] += d["females"]
print("\nreconciliation vs Table 1.2 state rows:")
for s in states:
    a = agg[s["state"]]
    print(s["state"], a[0], a[1] - s["persons"], a[2] - s["males"], a[3] - s["females"])
print("national districts sum", sum(d["persons"] for d in districts))
with open(os.path.join(ROOT, "mospi-2001-parsed.csv"), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["district","state_2001","persons","males","females"])
    w.writeheader(); w.writerows(districts)
with open(os.path.join(ROOT, "mospi-2001-states.csv"), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["state","persons","males","females"])
    w.writeheader(); w.writerows(states)
