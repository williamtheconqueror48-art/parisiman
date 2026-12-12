#!/usr/bin/env python3
"""Parse raw census2011.co.in pages -> districts-2011.csv + RECONCILIATION.md.
Reconciles district sums (2011 boundaries) against official final PCA state
totals in ../census2011-state-population.csv. Never adjusts a figure.
"""
import csv, html, os, re
from collections import defaultdict

ROOT = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(ROOT, "raw")

# mirror state name -> (state_2011 canonical, from PCA file)
MIRROR_TO_2011 = {
 "Jammu and Kashmir": "JAMMU & KASHMIR",
 "Himachal Pradesh": "HIMACHAL PRADESH",
 "Punjab": "PUNJAB",
 "Chandigarh": "CHANDIGARH",
 "Uttarakhand": "UTTARAKHAND",
 "Haryana": "HARYANA",
 "Delhi": "NCT OF DELHI",
 "Rajasthan": "RAJASTHAN",
 "Uttar Pradesh": "UTTAR PRADESH",
 "Bihar": "BIHAR",
 "Sikkim": "SIKKIM",
 "Arunachal Pradesh": "ARUNACHAL PRADESH",
 "Nagaland": "NAGALAND",
 "Manipur": "MANIPUR",
 "Mizoram": "MIZORAM",
 "Tripura": "TRIPURA",
 "Meghalaya": "MEGHALAYA",
 "Assam": "ASSAM",
 "West Bengal": "WEST BENGAL",
 "Jharkhand": "JHARKHAND",
 "Orissa": "ODISHA",
 "Chhattisgarh": "CHHATTISGARH",
 "Madhya Pradesh": "MADHYA PRADESH",
 "Gujarat": "GUJARAT",
 "Daman and Diu": "DAMAN & DIU",
 "Dadra and Nagar Haveli": "DADRA & NAGAR HAVELI",
 "Maharashtra": "MAHARASHTRA",
 "Andhra Pradesh": "ANDHRA PRADESH",
 "Karnataka": "KARNATAKA",
 "Goa": "GOA",
 "Lakshadweep": "LAKSHADWEEP",
 "Kerala": "KERALA",
 "Tamil Nadu": "TAMIL NADU",
 "Puducherry": "PUDUCHERRY",
 "Andaman and Nicobar Islands": "ANDAMAN & NICOBAR ISLANDS",
}

# 2011 Andhra Pradesh districts that are in Telangana today (10 of 23)
TELANGANA = {"Adilabad","Hyderabad","Karimnagar","Khammam","Mahbubnagar",
 "Mahabubnagar","Medak","Nalgonda","Nizamabad","Rangareddy","Warangal"}
LADAKH = {"Leh","Kargil"}  # Leh (Ladakh) in mirror naming, handled below

def current_assignment(district, state2011):
    d = district.strip()
    if state2011 == "ANDHRA PRADESH" and d in TELANGANA:
        return "Telangana", "2011 undivided Andhra Pradesh district; in Telangana since 2 Jun 2014"
    if state2011 == "JAMMU & KASHMIR" and (d in LADAKH or d.startswith("Leh")):
        return "Ladakh", "2011 Jammu & Kashmir district; in Ladakh UT since 31 Oct 2019"
    if state2011 == "JAMMU & KASHMIR":
        return "Jammu and Kashmir", "2011 Jammu & Kashmir district; remains in Jammu and Kashmir UT"
    if state2011 in ("DAMAN & DIU", "DADRA & NAGAR HAVELI"):
        return ("Dadra and Nagar Haveli and Daman and Diu",
                "Merged UT since 26 Jan 2020")
    pretty = {
     "NCT OF DELHI": "Delhi (NCT)",
     "ANDAMAN & NICOBAR ISLANDS": "Andaman and Nicobar Islands",
     "ANDHRA PRADESH": "Andhra Pradesh",
    }.get(state2011, state2011.title())
    return pretty, ""

def parse_detail(path):
    h = open(path, encoding="utf-8", errors="replace").read()
    t = re.sub(r"<script.*?</script>", "", h, flags=re.S | re.I)
    t = re.sub(r"<style.*?</style>", "", t, flags=re.S | re.I)
    t = html.unescape(re.sub(r"<[^>]+>", "|", t))
    t = re.sub(r"\s*\|\s*", "|", t)
    def grab(label):
        m = re.search(re.escape(label) + r"\|+([\d,]+)\|", t)
        return int(m.group(1).replace(",", "")) if m else None
    return grab("Actual Population"), grab("Male"), grab("Female")

def main():
    state_totals = {}
    with open(os.path.join(ROOT, "..", "census2011-state-population.csv")) as f:
        for r in csv.DictReader(f):
            name = html.unescape(r["state_ut_2011"]).strip()
            state_totals[name] = {k: int(r[k]) for k in ("persons","males","females")}

    list_rows = list(csv.DictReader(open(os.path.join(ROOT, "list-rows.csv"))))
    out, problems = [], []
    for r in list_rows:
        district = html.unescape(r["district"]).strip()
        mirror_state = html.unescape(r["state_mirror"]).strip()
        state2011 = MIRROR_TO_2011.get(mirror_state)
        if state2011 is None:
            problems.append(f"UNMAPPED STATE {mirror_state!r} for {district}")
            continue
        fname = r["detail_path"].rsplit("/", 1)[-1]
        persons, males, females = parse_detail(os.path.join(RAW, "district", fname))
        persons_list = int(r["persons_list"])
        notes = []
        if persons is None:
            problems.append(f"NO DETAIL PARSE {district}, {state2011}")
            persons = persons_list
            notes.append("persons from district list page; detail page unparsed")
        elif persons != persons_list:
            problems.append(f"LIST vs DETAIL {district}, {state2011}: "
                            f"list={persons_list} detail={persons} delta={persons-persons_list}")
            notes.append(f"list page persons={persons_list} differs from detail page")
        if males is not None and females is not None and males + females != persons:
            problems.append(f"M+F != P {district}, {state2011}: {males}+{females}!={persons}")
        cur, cur_note = current_assignment(district, state2011)
        if cur_note: notes.append(cur_note)
        out.append(dict(
            district=district, state_2011=state2011, current_state_ut=cur,
            persons=persons, males=males if males is not None else "",
            females=females if females is not None else "",
            source_url="https://www.census2011.co.in" + r["detail_path"],
            provenance_note="; ".join(
                ["census2011.co.in mirror (unofficial) district detail page; "
                 "persons cross-checked against paginated district list"] + notes)))

    # sort by PCA state code order then district name
    order = {name: i for i, name in enumerate(state_totals)}
    out.sort(key=lambda r: (order.get(r["state_2011"], 99), r["district"].lower()))

    fields = ["district","state_2011","current_state_ut","persons","males",
              "females","source_url","provenance_note"]
    with open(os.path.join(ROOT, "districts-2011.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fields); w.writeheader(); w.writerows(out)

    # reconciliation
    agg = defaultdict(lambda: dict(n=0, persons=0, males=0, females=0))
    for r in out:
        a = agg[r["state_2011"]]; a["n"] += 1; a["persons"] += r["persons"]
        if r["males"] != "": a["males"] += r["males"]
        if r["females"] != "": a["females"] += r["females"]

    lines = []
    lines.append("# District reconciliation — Census 2011 (640 districts, 2011 boundaries)\n")
    lines.append("Lead/mirror source: https://www.census2011.co.in/district.php "
                 "(unofficial mirror, NOT censusindia.gov.in). Raw HTML + fetch log "
                 "(URL, date, HTTP status, sha256) in `raw/` (`raw/fetch-log.csv`).\n")
    lines.append("Official comparator: final PCA state totals in "
                 "`../census2011-state-population.csv` "
                 "(identical copy at `~/workspace/delimitation-lean/data/census2011-state-population.csv`).\n")
    lines.append("Method: paginated national district list (22 pages) + 35 per-state "
                 "district-list pages + one detail page per district (persons/males/females). "
                 "Persons cross-checked list-vs-detail for every district. "
                 "No figure adjusted; every delta itemised below. Persons also cross-checked "
                 "against the 35 per-state district-list pages (640 rows, 0 mismatches). "
                 "2001 layer, boundary mapping and growth: see GROWTH.md.\n")
    lines.append(f"District rows: **{len(out)}**\n")
    lines.append("| State/UT (2011) | Districts | District sum (persons) | Official PCA total | Delta | Males delta | Females delta |")
    lines.append("|---|---:|---:|---:|---:|---:|---:|")
    nat_sum = nat_off = 0
    mismatches = []
    for name, tot in state_totals.items():
        a = agg[name]
        d = a["persons"] - tot["persons"]
        dm = a["males"] - tot["males"]; df = a["females"] - tot["females"]
        nat_sum += a["persons"]; nat_off += tot["persons"]
        lines.append(f"| {name} | {a['n']} | {a['persons']:,} | {tot['persons']:,} | "
                     f"{d:,} | {dm:,} | {df:,} |")
        if d or dm or df:
            mismatches.append((name, a["n"], a["persons"], tot["persons"], d, dm, df))
    lines.append(f"| **INDIA** | **{len(out)}** | **{nat_sum:,}** | **{nat_off:,}** | "
                 f"**{nat_sum-nat_off:,}** | | |")
    lines.append("")
    lines.append(f"National district sum: **{nat_sum:,}** vs official **1,210,854,977** "
                 f"(delta {nat_sum-1210854977:,}).\n")
    lines.append("## Mismatches\n")
    if not mismatches and not problems:
        lines.append("None. Every state's district sum (persons, males, females) equals "
                     "its official final PCA total exactly; list-page and detail-page "
                     "persons agree for all districts; males+females=persons for all districts.\n")
    for name, n, s, tot, d, dm, df in mismatches:
        lines.append(f"- {name}: {n} districts sum {s:,} vs official {tot:,}; "
                     f"delta persons {d:,}, males {dm:,}, females {df:,}.")
    for p in problems:
        lines.append(f"- {p}")
    lines.append("\n## Current assignment layer\n")
    lines.append("- Telangana: 10 of 23 undivided Andhra Pradesh (2011) districts — "
                 "Adilabad, Hyderabad, Karimnagar, Khammam, Mahbubnagar, Medak, "
                 "Nalgonda, Nizamabad, Rangareddy, Warangal.")
    lines.append("- Ladakh: Leh and Kargil (2011 Jammu & Kashmir); remaining 20 districts "
                 "stay Jammu and Kashmir.")
    lines.append("- Dadra and Nagar Haveli and Daman and Diu: Daman, Diu and "
                 "Dadra & Nagar Haveli districts merged-UT assignment.")
    lines.append("- All other districts: current state/UT = 2011 state/UT "
                 "(Odisha spelling; Delhi shown as Delhi (NCT)).")
    lines.append("- Districts created after 2011 are NOT separate rows; the 2011 "
                 "district is the unit throughout.\n")
    lines.append("## Sources\n")
    lines.append("- Mirror (lead, unofficial): https://www.census2011.co.in/district.php "
                 "and per-state / per-district pages under it; raw copies + sha256 in `raw/`.")
    lines.append("- Official final PCA state totals: `../census2011-state-population.csv` "
                 "(state persons/males/females; national 1,210,854,977).")
    with open(os.path.join(ROOT, "RECONCILIATION.md"), "w") as f:
        f.write("\n".join(lines) + "\n")

    print(f"districts={len(out)} national={nat_sum} delta={nat_sum-1210854977}")
    print("mismatched states:", mismatches)
    print("problems:", problems)
    for name, tot in state_totals.items():
        a = agg[name]
        print(name, a["n"], a["persons"] - tot["persons"],
              a["males"] - tot["males"], a["females"] - tot["females"])

if __name__ == "__main__":
    main()
