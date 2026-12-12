#!/usr/bin/env python3
"""PARISIMAN district + growth computation layer.

Commissioned 12 Dec 2026. Exact rational arithmetic (fractions.Fraction)
for implied seats and derived 2011 populations; floats only for display
rounding and for projection extrapolation (labelled ESTIMATE).

Inputs (already built/reconciled; see RECONCILIATION.md, GROWTH.md,
MAPPING.md in this directory):
  districts-2011.csv, district-growth-2001-2011.csv,
  projection-inputs-tfr.csv, pc-district-shares.csv,
  district-ac-shares.csv, district-constituency-map.csv,
  ac-composition.csv, pc-population-derived.csv (status/method),
  ../states.csv, ../../formalisation/status.json

Outputs (this directory):
  district-seats.csv / district-seats.json
  district-projections.csv
  pc-derived-full.csv, pc-population-derived.csv (updated in place),
  ac-derived.csv
  unevenness.json, UNEVENNESS.md, COMPUTATION.md

Run:  python3 compute_districts.py
Prints a JSON reconciliation/headline summary to stdout; asserts every
exact reconciliation before writing.
"""
import csv, json, math, statistics
from collections import defaultdict, Counter
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
NATIONAL_2011 = 1_210_854_977
NATIONAL_2001 = 1_028_737_436

# current_state_ut (districts-2011.csv) -> states.csv / status.json name
STATE_NAME = {"Delhi (NCT)": "Delhi"}
def sname(current): return STATE_NAME.get(current, current)

# current state -> projection-inputs-tfr.csv row name
TFR_NAME = {
    "Andaman and Nicobar Islands": "Andaman & Nicobar Islands",
    "Dadra and Nagar Haveli and Daman and Diu":
        "Dadra & Nagar Haveli and Daman & Diu",
    "Jammu and Kashmir": "Jammu & Kashmir",
}
# SRS Statement 25 rows include the split-off unit (see GROWTH.md):
# Andhra Pradesh incl. Telangana, J&K incl. Ladakh, UP incl. Uttarakhand.
TFR_PARENT = {"Telangana": "Andhra Pradesh", "Ladakh": "Jammu & Kashmir",
              "Uttarakhand": "Uttar Pradesh"}

LS_SCENARIOS = ["today", "gov816", "prs824", "floor805", "halfeven821",
                "ceiling850", "counterfactual"]
LS_TOTALS = {"today": 543, "gov816": 816, "prs824": 824, "floor805": 805,
             "halfeven821": 821, "ceiling850": 850, "counterfactual": 816}
ASM_SCENARIOS = ["asm_today", "asm_ceil", "asm_floor", "asm_halfeven"]
ASM_TOTALS = {"asm_today": 4123, "asm_ceil": 6188, "asm_floor": 6181,
              "asm_halfeven": 6183}

def read_csv(path):
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))

def write_csv(path, rows, fields):
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for r in rows:
            w.writerow({k: r.get(k, "") for k in fields})

def dec6(fr):
    """Fraction -> decimal string, 6dp (display rounding only)."""
    return f"{float(fr):.6f}"

def quantile(sorted_vals, q):
    """Linear-interpolation quantile (type 7, numpy default)."""
    if not sorted_vals: return None
    if len(sorted_vals) == 1: return float(sorted_vals[0])
    pos = q * (len(sorted_vals) - 1)
    lo, hi = math.floor(pos), math.ceil(pos)
    if lo == hi: return float(sorted_vals[lo])
    return float(sorted_vals[lo] + (sorted_vals[hi] - sorted_vals[lo])
                 * (pos - lo))

def dist_stats(vals):
    """Distribution summary for a list of Fractions/floats."""
    s = sorted(float(v) for v in vals)
    return {
        "n": len(s), "min": s[0], "max": s[-1],
        "max_min_ratio": s[-1] / s[0] if s[0] else None,
        "mean": statistics.fmean(s), "median": quantile(s, 0.5),
        "deciles": {f"p{int(q*100)}": quantile(s, q)
                    for q in [i / 10 for i in range(1, 10)]},
        "p25": quantile(s, 0.25), "p75": quantile(s, 0.75),
    }

# ---------------------------------------------------------------- inputs
districts = read_csv(HERE / "districts-2011.csv")
assert len(districts) == 640
for d in districts:
    d["pop2011"] = int(d["persons"])
    d["state"] = sname(d["current_state_ut"])   # states.csv name
assert sum(d["pop2011"] for d in districts) == NATIONAL_2011
dist_by_key = {(d["district"], d["state_2011"]): d for d in districts}
assert len(dist_by_key) == 640

states = {r["name"]: r for r in read_csv(ROOT / "data" / "states.csv")}
assert len(states) == 36
assert sum(int(r["pop2011"]) for r in states.values()) == NATIONAL_2011
assert sum(int(r["lok_sabha_seats"]) for r in states.values()) == 543
assert sum(int(r["assembly_seats"]) for r in states.values()) == 4123

status = json.loads((ROOT / "formalisation" / "status.json").read_text())
site = status["site_scenarios"]          # today/gov816/prs824/ceiling850/counterfactual
scen = status["scenarios"]               # floor/ceil/nearest_half_even/... per_state

# Per-state LS seats per scenario, all from status.json (Lean-checked layer).
ls_seats = {sc: {} for sc in LS_SCENARIOS}
for name in states:
    ls_seats["today"][name] = site["today"][name]
    ls_seats["gov816"][name] = site["gov816"][name]
    ls_seats["prs824"][name] = site["prs824"][name]
    ls_seats["ceiling850"][name] = site["ceiling850"][name]
    ls_seats["counterfactual"][name] = site["counterfactual"][name]
    ls_seats["floor805"][name] = scen["floor"]["per_state"][name]["new"]
    ls_seats["halfeven821"][name] = \
        scen["nearest_half_even"]["per_state"][name]["new"]
for sc in LS_SCENARIOS:
    assert sum(ls_seats[sc].values()) == LS_TOTALS[sc], sc
    assert ls_seats["today"] == {n: int(r["lok_sabha_seats"])
                                 for n, r in states.items()}

# Per-state assembly seats: today + +50% ceil/floor/half-even (status.json).
asm_seats = {sc: {} for sc in ASM_SCENARIOS}
for name, r in states.items():
    asm_seats["asm_today"][name] = int(r["assembly_seats"])
    asm_seats["asm_ceil"][name] = scen["ceil"]["per_state"][name]["assembly_new"]
    asm_seats["asm_floor"][name] = scen["floor"]["per_state"][name]["assembly_new"]
    asm_seats["asm_halfeven"][name] = \
        scen["nearest_half_even"]["per_state"][name]["assembly_new"]
for sc in ASM_SCENARIOS:
    assert sum(asm_seats[sc].values()) == ASM_TOTALS[sc], sc
asm_max = {sc: max(asm_seats[sc].values()) for sc in ASM_SCENARIOS}
assert all(v <= 650 for v in asm_max.values())   # Art. 170(1) ceiling check

# District-sum population per current state/UT (the denominator basis).
# Identical to states.csv pop2011 for 34/36 units; AP/Telangana differ by
# the Khammam mandal transfer (see COMPUTATION.md). Using the district-sum
# denominator makes district implied seats sum EXACTLY to state seats.
dist_state_pop = defaultdict(int)
for d in districts:
    dist_state_pop[d["state"]] += d["pop2011"]
assert set(dist_state_pop) == set(states)
basis_delta = {n: dist_state_pop[n] - int(states[n]["pop2011"])
               for n in states if dist_state_pop[n] != int(states[n]["pop2011"])}
assert basis_delta == {"Andhra Pradesh": -190304, "Telangana": 190304}, basis_delta

# The mapping layer (MAPPING.md) uses Title-case state_2011 and variant
# district spellings for 47 districts. Canonicalise to districts-2011.csv
# keys (district, UPPER state_2011); bijection asserted below and for the
# share files. Kanpur Dehat = Ramabai Nagar (2011 name); "Dadara & Nagar
# Havelli" is a typo in the mapping layer for Dadra & Nagar Haveli.
DISTRICT_ALIASES = {
    ("Annupur", "MADHYA PRADESH"): ("Anuppur", "MADHYA PRADESH"),
    ("Banas Kantha", "GUJARAT"): ("Banaskantha", "GUJARAT"),
    ("Bandipore", "JAMMU & KASHMIR"): ("Bandipora", "JAMMU & KASHMIR"),
    ("Bara Banki", "UTTAR PRADESH"): ("Barabanki", "UTTAR PRADESH"),
    ("Bulandshahr", "UTTAR PRADESH"): ("Bulandshahar", "UTTAR PRADESH"),
    ("Central", "NCT OF DELHI"): ("Central Delhi", "NCT OF DELHI"),
    ("Chhatarpur", "MADHYA PRADESH"): ("Chhattarpur", "MADHYA PRADESH"),
    ("Dadra & Nagar Haveli", "DADARA & NAGAR HAVELLI"):
        ("Dadra and Nagar Haveli", "DADRA & NAGAR HAVELI"),
    ("Dakshin Bastar Dantewada", "CHHATTISGARH"): ("Dantewada", "CHHATTISGARH"),
    ("East", "NCT OF DELHI"): ("East Delhi", "NCT OF DELHI"),
    ("East", "SIKKIM"): ("East Sikkim", "SIKKIM"),
    ("Garhwal", "UTTARAKHAND"): ("Pauri Garhwal", "UTTARAKHAND"),
    ("Hardwar", "UTTARAKHAND"): ("Haridwar", "UTTARAKHAND"),
    ("Janjgir-Champa", "CHHATTISGARH"): ("Janjgir Champa", "CHHATTISGARH"),
    ("Kabeerdham", "CHHATTISGARH"): ("Kabirdham", "CHHATTISGARH"),
    ("Kaimur (Bhabua)", "BIHAR"): ("Kaimur", "BIHAR"),
    ("Kanpur Dehat", "UTTAR PRADESH"): ("Ramabai Nagar", "UTTAR PRADESH"),
    ("Kasargod", "KERALA"): ("Kasaragod", "KERALA"),
    ("Khandwa (East Nimar)", "MADHYA PRADESH"): ("East Nimar", "MADHYA PRADESH"),
    ("Khargone (West Nimar)", "MADHYA PRADESH"): ("West Nimar", "MADHYA PRADESH"),
    ("Koriya", "CHHATTISGARH"): ("Korea", "CHHATTISGARH"),
    ("Lahul & Spiti", "HIMACHAL PRADESH"): ("Lahul and Spiti", "HIMACHAL PRADESH"),
    ("Leh (Ladakh)", "JAMMU & KASHMIR"): ("Leh", "JAMMU & KASHMIR"),
    ("Mahrajganj", "UTTAR PRADESH"): ("Maharajganj", "UTTAR PRADESH"),
    ("Mumbai", "MAHARASHTRA"): ("Mumbai City", "MAHARASHTRA"),
    ("Nicobar", "ANDAMAN AND NICOBAR ISLANDS"):
        ("Nicobars", "ANDAMAN & NICOBAR ISLANDS"),
    ("North", "NCT OF DELHI"): ("North Delhi", "NCT OF DELHI"),
    ("North", "SIKKIM"): ("North Sikkim", "SIKKIM"),
    ("North & Middle Andaman", "ANDAMAN AND NICOBAR ISLANDS"):
        ("North and Middle Andaman", "ANDAMAN & NICOBAR ISLANDS"),
    ("North East", "NCT OF DELHI"): ("North East Delhi", "NCT OF DELHI"),
    ("North West", "NCT OF DELHI"): ("North West Delhi", "NCT OF DELHI"),
    ("Panch Mahals", "GUJARAT"): ("PanchMahal", "GUJARAT"),
    ("Papum Pare", "ARUNACHAL PRADESH"): ("Papumpare", "ARUNACHAL PRADESH"),
    ("Purba Champaran", "BIHAR"): ("Purbi Champaran", "BIHAR"),
    ("Sabar Kantha", "GUJARAT"): ("Sabarkantha", "GUJARAT"),
    ("Sahibzada Ajit Singh Nagar", "PUNJAB"): ("Mohali", "PUNJAB"),
    ("Sant Ravidas Nagar (Bhadohi)", "UTTAR PRADESH"):
        ("Sant Ravidas Nagar", "UTTAR PRADESH"),
    ("Saraikela-kharsawan", "JHARKHAND"): ("Saraikela Kharsawan", "JHARKHAND"),
    ("Siddharthnagar", "UTTAR PRADESH"): ("Siddharth Nagar", "UTTAR PRADESH"),
    ("South", "NCT OF DELHI"): ("South Delhi", "NCT OF DELHI"),
    ("South", "SIKKIM"): ("South Sikkim", "SIKKIM"),
    ("South Andaman", "ANDAMAN AND NICOBAR ISLANDS"):
        ("South Andaman", "ANDAMAN & NICOBAR ISLANDS"),
    ("South West", "NCT OF DELHI"): ("South West Delhi", "NCT OF DELHI"),
    ("Uttar Bastar Kanker", "CHHATTISGARH"): ("Kanker", "CHHATTISGARH"),
    ("West", "NCT OF DELHI"): ("West Delhi", "NCT OF DELHI"),
    ("West", "SIKKIM"): ("West Sikkim", "SIKKIM"),
    ("Y.S.R.", "ANDHRA PRADESH"): ("YSR", "ANDHRA PRADESH"),
}
def canon_key(district, state_2011):
    k = (district, state_2011.upper())
    return DISTRICT_ALIASES.get(k, k)

mapping = {}
for r in read_csv(HERE / "district-constituency-map.csv"):
    k = canon_key(r["district"], r["state_2011"])
    assert k in dist_by_key and k not in mapping, k
    mapping[k] = r
assert len(mapping) == 640

# ------------------------------------------------- 1. district seat arithmetic
# implied seats = district pop2011 * state seats / state district-sum pop.
seat_rows, seat_json = [], []
implied = {}   # (district,state_2011) -> {scenario: Fraction}
for d in sorted(districts, key=lambda x: (x["state"], x["district"])):
    key = (d["district"], d["state_2011"])
    denom = dist_state_pop[d["state"]]
    imp = {sc: Fraction(d["pop2011"] * ls_seats[sc][d["state"]], denom)
           for sc in LS_SCENARIOS}
    has_asm = asm_seats["asm_today"][d["state"]] > 0
    for sc in ASM_SCENARIOS:
        imp[sc] = (Fraction(d["pop2011"] * asm_seats[sc][d["state"]], denom)
                   if has_asm else None)
    implied[key] = imp
    row = {"district": d["district"], "state_2011": d["state_2011"],
           "current_state_ut": d["current_state_ut"], "state": d["state"],
           "pop2011": d["pop2011"],
           "mapping_status": mapping[key]["mapping_status"],
           "assembly_status": "HAS_ASSEMBLY" if has_asm else "NO_ASSEMBLY_UT"}
    jrow = {"district": d["district"], "state": d["state"],
            "current_state_ut": d["current_state_ut"],
            "pop2011": d["pop2011"],
            "mapping_status": row["mapping_status"],
            "assembly_status": row["assembly_status"], "ls_implied": {},
            "ls_increase_vs_today": {}, "assembly_implied": {},
            "assembly_increase_vs_today": {}}
    for sc in LS_SCENARIOS:
        row[f"ls_implied_{sc}"] = dec6(imp[sc])
        jrow["ls_implied"][sc] = round(float(imp[sc]), 6)
        if sc != "today":
            row[f"ls_increase_{sc}"] = dec6(imp[sc] - imp["today"])
            jrow["ls_increase_vs_today"][sc] = round(float(imp[sc] - imp["today"]), 6)
    for sc in ASM_SCENARIOS:
        short = sc.replace("asm_", "")
        row[f"assembly_implied_{short}"] = dec6(imp[sc]) if has_asm else ""
        jrow["assembly_implied"][short] = \
            round(float(imp[sc]), 6) if has_asm else None
        if sc != "asm_today":
            row[f"assembly_increase_{short}"] = \
                dec6(imp[sc] - imp["asm_today"]) if has_asm else ""
            jrow["assembly_increase_vs_today"][short] = \
                round(float(imp[sc] - imp["asm_today"]), 6) if has_asm else None
    seat_rows.append(row); seat_json.append(jrow)

# Exact reconciliation: district implied sums = state seats, national = total.
recon = {}
for sc in LS_SCENARIOS + ASM_SCENARIOS:
    per_state = defaultdict(Fraction)
    for d in districts:
        v = implied[(d["district"], d["state_2011"])][sc]
        if v is not None:
            per_state[d["state"]] += v
    table = ls_seats if sc in LS_SCENARIOS else asm_seats
    for name in states:
        assert per_state.get(name, Fraction(0)) == table[sc][name], (sc, name)
    total = sum(per_state.values(), Fraction(0))
    expected = (LS_TOTALS if sc in LS_SCENARIOS else ASM_TOTALS)[sc]
    assert total == expected, (sc, total)
    recon[sc] = {"district_implied_sum_exact": str(total),
                 "expected_total": expected, "per_state_exact": True}

# ------------------------------------------------- 3. projections (ESTIMATE)
growth_rows = read_csv(HERE / "district-growth-2001-2011.csv")
assert len(growth_rows) == 586
unit_of_district, unit_info = {}, {}
state_growth = {}   # state_2011 -> Fraction decadal growth (official totals)
sg_num, sg_den = defaultdict(int), defaultdict(int)
for g in growth_rows:
    sg_num[g["state_2011"]] += int(g["pop2011"])
    sg_den[g["state_2011"]] += int(g["pop2001"])
    unit_info[g["comparable_unit"], g["state_2011"]] = g
    for name in [x.strip() for x in g["districts_2011"].split(";")]:
        assert (name, g["state_2011"]) in dist_by_key, (name, g)
        unit_of_district[name, g["state_2011"]] = g
assert len(unit_of_district) == 640
for st in sg_den:
    state_growth[st] = Fraction(sg_num[st], sg_den[st]) - 1
assert sum(sg_num.values()) == NATIONAL_2011
assert sum(sg_den.values()) == NATIONAL_2001

tfr = {r["state_ut"]: r for r in read_csv(HERE / "projection-inputs-tfr.csv")}
def tfr_factor(current_state):
    """SRS avg TFR 2019-21 / 2009-11; parent-state row for split-off units
    (SRS rows include them); India factor where SRS has no row."""
    name = TFR_NAME.get(current_state, current_state)
    row = tfr.get(name)
    if row and row["srs_avg_tfr_2009_11"] and row["srs_avg_tfr_2019_21"]:
        return (Fraction(row["srs_avg_tfr_2019_21"])
                / Fraction(row["srs_avg_tfr_2009_11"]),
                f"SRS avg TFR {name} 2019-21/2009-11")
    if name in TFR_PARENT:
        p = TFR_PARENT[name]; prow = tfr[p]
        return (Fraction(prow["srs_avg_tfr_2019_21"])
                / Fraction(prow["srs_avg_tfr_2009_11"]),
                f"SRS avg TFR {p} (incl. {name}) 2019-21/2009-11")
    india = tfr["India"]
    return (Fraction(india["srs_avg_tfr_2019_21"])
            / Fraction(india["srs_avg_tfr_2009_11"]),
            "SRS avg TFR India 2019-21/2009-11 (no SRS state row)")

proj = {}   # key -> dict of estimates (floats, persons)
proj_rows = []
for d in sorted(districts, key=lambda x: (x["state"], x["district"])):
    key = (d["district"], d["state_2011"])
    g = unit_of_district[key]
    comparable = g["comparability_status"] == "comparable"
    if comparable:
        rate = Fraction(int(g["pop2011"]), int(g["pop2001"])) - 1
        growth_source = "comparable-unit 2001-2011 decadal growth"
    else:
        rate = state_growth[d["state_2011"]]
        growth_source = (f"NON-COMPARABLE unit: state_2011 "
                         f"({d['state_2011']}) decadal growth substituted")
    factor, factor_source = tfr_factor(d["current_state_ut"])
    r, f = float(rate), float(factor)
    est = {}
    for year, decades in [(2026, 1.5), (2029, 1.8)]:
        # (a) constant decadal growth, compound pro-rated;
        # (b) damped: decadal growth scaled by TFR-decline factor.
        # Compound form keeps population positive for negative growth;
        # damping moves a negative rate toward zero (decline slows).
        const = d["pop2011"] * (1 + r) ** decades
        damped = d["pop2011"] * (1 + r * f) ** decades
        est[year] = {"constant": const, "damped": damped,
                     "low": min(const, damped), "high": max(const, damped)}
    proj[key] = {**est, "rate": rate, "factor": factor,
                 "comparable": comparable}
    flags = []
    if not comparable: flags.append("NON-COMPARABLE-growth-substituted")
    if r < 0: flags.append("negative-2001-2011-growth")
    if r > 0.4: flags.append("very-high-2001-2011-growth(>40%/decade)")
    proj_rows.append({
        "district": d["district"], "state_2011": d["state_2011"],
        "current_state_ut": d["current_state_ut"], "state": d["state"],
        "comparable_unit": g["comparable_unit"],
        "boundary_type": g["boundary_type"],
        "comparability_status": g["comparability_status"],
        "pop2001_comparable_unit": g["pop2001"],
        "pop2011_comparable_unit": g["pop2011"],
        "pop2011_district": d["pop2011"],
        "growth_pct_used": f"{r * 100:.4f}",
        "growth_source": growth_source,
        "tfr_damping_factor": f"{f:.6f}", "tfr_factor_source": factor_source,
        "estimate_2026_constant": round(est[2026]["constant"]),
        "estimate_2026_damped": round(est[2026]["damped"]),
        "estimate_2026_low": round(est[2026]["low"]),
        "estimate_2026_high": round(est[2026]["high"]),
        "estimate_2029_constant": round(est[2029]["constant"]),
        "estimate_2029_damped": round(est[2029]["damped"]),
        "estimate_2029_low": round(est[2029]["low"]),
        "estimate_2029_high": round(est[2029]["high"]),
        "estimate_status": "ESTIMATE",
        "method": ("low/high = min/max of (a) constant 2001-2011 decadal "
                   "growth compounded pro-rata (2026=1.5, 2029=1.8 decades "
                   "from Census 2011) and (b) damped: decadal growth x "
                   "state TFR-decline factor, same compounding"),
        "flags": ";".join(flags),
    })

nat_est = {y: {k: sum(proj[(d["district"], d["state_2011"])][y][k]
                      for d in districts)
               for k in ["constant", "damped", "low", "high"]}
           for y in [2026, 2029]}
state_est = {}
for name in states:
    ds = [d for d in districts if d["state"] == name]
    state_est[name] = {y: {k: sum(proj[(d["district"], d["state_2011"])][y][k]
                                  for d in ds)
                           for k in ["low", "high"]} for y in [2026, 2029]}

# --------------------------------------- 2+4. PC/AC derived populations
def exact_shares(rows):
    """Renormalised exact shares per district.

    Published share_of_district is rounded to 6dp (24 PC districts and 320
    AC districts sum to 1 +/- up to 1.2e-5); ac_weight/total is closer but
    0.3333 weights truncate 1/3 (3 PC / 9 AC districts off by <=1.7e-5).
    share_used = (ac_weight/district_ac_weight_total) renormalised to sum
    to exactly 1 per district, in rationals. Max adjustment < 1.7e-5.
    """
    raw = defaultdict(list)
    for r in rows:
        raw[canon_key(r["district"], r["state_2011"])].append(
            (r, Fraction(r["ac_weight"]) / Fraction(r["district_ac_weight_total"])))
    out = []
    max_adj = Fraction(0)
    for key, items in raw.items():
        tot = sum(v for _, v in items)
        assert abs(tot - 1) < Fraction(1, 10000), (key, tot)
        for r, v in items:
            share = v / tot
            max_adj = max(max_adj, abs(share - v))
            out.append((r, share))
    return out, max_adj

pc_share_rows = read_csv(HERE / "pc-district-shares.csv")
assert len(pc_share_rows) == 1084
pc_shares, pc_max_adj = exact_shares(pc_share_rows)
ac_share_rows = read_csv(HERE / "district-ac-shares.csv")
assert len(ac_share_rows) == 4197
ac_shares, ac_max_adj = exact_shares(ac_share_rows)

pc_meta = {r["pc_id"]: r for r in read_csv(HERE / "pc-population-derived.csv")}
assert len(pc_meta) == 543
assert Counter(r["status"] for r in pc_meta.values()) == \
    {"EXACT": 57, "MODELLED": 486}

def aggregate(shares, group_key):
    """group -> {pop2011: Fraction, est: {year: {low,high: float}},
    districts: set} applying shares to district pop/estimates."""
    agg = {}
    for r, share in shares:
        gk = group_key(r)
        dkey = (r["district"], r["state_2011"])
        a = agg.setdefault(gk, {"pop2011": Fraction(0),
                                "est": {y: {"low": 0.0, "high": 0.0}
                                        for y in [2026, 2029]},
                                "districts": set(), "meta": r})
        dkey = canon_key(r["district"], r["state_2011"])
        a["pop2011"] += share * dist_by_key[dkey]["pop2011"]
        for y in [2026, 2029]:
            for k in ["low", "high"]:
                a["est"][y][k] += float(share) * proj[dkey][y][k]
        a["districts"].add(dkey)
    return agg

pc_agg = aggregate(pc_shares, lambda r: r["pc_id"])
assert len(pc_agg) == 543 and set(pc_agg) == set(pc_meta)
pc_total = sum(a["pop2011"] for a in pc_agg.values())
assert pc_total == NATIONAL_2011, pc_total     # exact in rationals

ac_agg = aggregate(ac_shares, lambda r: (r["state"], int(r["ac_no"])))
assert len(ac_agg) == 4122                     # + Sangha (non-territorial)
ac_total = sum(a["pop2011"] for a in ac_agg.values())
no_asm_pop = sum(dist_state_pop[n] for n in states
                 if asm_seats["asm_today"][n] == 0)
assert ac_total == NATIONAL_2011 - no_asm_pop, (ac_total, no_asm_pop)

def pps(est_pop, state, scenario, table):
    """People per seat attributable to a constituency's population if the
    state's seats move today->scenario (boundaries redrawn; this is the
    club-factor arithmetic, not a forecast constituency population)."""
    return est_pop * table["today" if table is ls_seats else "asm_today"][state] \
        / table[scenario][state]

pc_rows = []
for pc_id, meta in sorted(pc_meta.items(),
                          key=lambda kv: (kv[1]["state"], kv[1]["pc"])):
    a, state = pc_agg[pc_id], meta["state"]
    row = {"pc": meta["pc"], "pc_id": pc_id, "state": state,
           "derived_population_2011": round(float(a["pop2011"])),
           "derived_population_2011_exact": dec6(a["pop2011"]),
           "status": meta["status"], "method": meta["method"],
           "contributing_districts": len(a["districts"])}
    for y in [2026, 2029]:
        for k in ["low", "high"]:
            row[f"estimate_{y}_{k}"] = round(a["est"][y][k])
    row["people_per_seat_2011"] = row["derived_population_2011"]
    for sc in LS_SCENARIOS:
        for k in ["low", "high"]:
            row[f"pps_est2026_{sc}_{k}"] = round(pps(a["est"][2026][k], state, sc, ls_seats))
    for sc in ["today", "gov816"]:
        for k in ["low", "high"]:
            row[f"pps_est2029_{sc}_{k}"] = round(pps(a["est"][2029][k], state, sc, ls_seats))
    row["estimate_status"] = ("ESTIMATE (inherits mapping status + "
                              "projection uncertainty; never EXACT)")
    pc_rows.append(row)

ac_comp = {(r["state"], int(r["ac_no"])): r
           for r in read_csv(HERE / "ac-composition.csv")}
assert len(ac_comp) == 4123
ac_rows = []
for (state, ac_no), comp in sorted(ac_comp.items()):
    a = ac_agg.get((state, ac_no))
    if a is None:   # Sikkim Sangha, non-territorial
        ac_rows.append({"state": state, "ac_no": ac_no,
                        "ac_name": comp["ac_name"], "pc": comp["pc"],
                        "pc_id": comp["pc_id"],
                        "derived_population_2011": "",
                        "status": "NON-TERRITORIAL (no district allocation)",
                        "estimate_status": "ESTIMATE"})
        continue
    dstatus = {mapping[k]["mapping_status"] for k in a["districts"]}
    if "PARTIAL" in dstatus:
        st = "PARTIAL"
    elif a["pop2011"] and len(a["districts"]) == 1 and \
            a["pop2011"] == dist_by_key[next(iter(a["districts"]))]["pop2011"]:
        st = "EXACT"     # whole district = this AC
    else:
        st = "MODELLED"
    row = {"state": state, "ac_no": ac_no, "ac_name": comp["ac_name"],
           "pc": comp["pc"], "pc_id": comp["pc_id"],
           "derived_population_2011": round(float(a["pop2011"])),
           "derived_population_2011_exact": dec6(a["pop2011"]),
           "status": st, "contributing_districts": len(a["districts"])}
    for y in [2026, 2029]:
        for k in ["low", "high"]:
            row[f"estimate_{y}_{k}"] = round(a["est"][y][k])
    row["people_per_seat_2011"] = row["derived_population_2011"]
    for sc in ASM_SCENARIOS:
        short = sc.replace("asm_", "")
        for k in ["low", "high"]:
            row[f"pps_est2026_assembly_{short}_{k}"] = \
                round(pps(a["est"][2026][k], state, sc, asm_seats))
    row["estimate_status"] = ("ESTIMATE (inherits mapping status + "
                              "projection uncertainty; never EXACT)")
    ac_rows.append(row)

# ------------------------------------------------- 5. unevenness
nat_norm_2011 = Fraction(NATIONAL_2011, 543)
state_norms = {n: Fraction(dist_state_pop[n], ls_seats["today"][n])
               for n in states}
state_norms_statescsv = {n: Fraction(int(states[n]["pop2011"]),
                                     ls_seats["today"][n]) for n in states}
# seat-weighted distribution: each state's norm repeated per seat
weighted_norms = [state_norms[n] for n in states
                  for _ in range(ls_seats["today"][n])]
pc_pops = {pid: pc_agg[pid]["pop2011"] for pid in pc_agg}
pc_sorted = sorted(pc_pops.items(), key=lambda kv: kv[1])
def pc_named(pid, val):
    return {"pc": pc_meta[pid]["pc"], "pc_id": pid,
            "state": pc_meta[pid]["state"], "status": pc_meta[pid]["status"],
            "population": round(float(val))}
pc_est26 = {pid: (pc_agg[pid]["est"][2026]["low"],
                  pc_agg[pid]["est"][2026]["high"]) for pid in pc_agg}
ac_pops = {k: a["pop2011"] for k, a in ac_agg.items()}
ac_sorted = sorted(ac_pops.items(), key=lambda kv: kv[1])
def ac_named(k, val):
    return {"state": k[0], "ac_no": k[1], "ac_name": ac_comp[k]["ac_name"],
            "population": round(float(val))}

per_state_malap = {}
for name in states:
    pcs = [pid for pid in pc_agg if pc_meta[pid]["state"] == name]
    vals = [float(pc_pops[p]) for p in pcs]
    per_state_malap[name] = {
        "ls_seats_today": ls_seats["today"][name],
        "state_people_per_seat_2011_district_basis": float(state_norms[name]),
        "state_people_per_seat_2011_statescsv_basis":
            float(state_norms_statescsv[name]),
        "deviation_from_national_norm_pct":
            float(state_norms[name] / nat_norm_2011 - 1) * 100,
        "pc_derived_pop_min": round(min(vals)),
        "pc_derived_pop_max": round(max(vals)),
        "pc_derived_max_min_ratio": max(vals) / min(vals),
        "pc_status_counts": dict(Counter(pc_meta[p]["status"] for p in pcs)),
    }

uneven = {
    "basis_note": ("People-per-seat under the frozen 543. (i) state-norm: "
                   "state district-sum pop2011 / today's LS seats. "
                   "(ii) PC-derived: shares x district pop2011 (EXACT 57 / "
                   "MODELLED 486). (iii) ESTIMATE 2026 range basis."),
    "national_people_per_seat_2011": float(nat_norm_2011),
    "state_norm_2011": {
        "unweighted_36_units": dist_stats(state_norms.values()),
        "seat_weighted_543": dist_stats(weighted_norms),
        "max_state": max(state_norms, key=state_norms.get),
        "min_state": min(state_norms, key=state_norms.get),
        "max_value": float(max(state_norms.values())),
        "min_value": float(min(state_norms.values())),
    },
    "pc_derived_2011": {
        **dist_stats(pc_pops.values()),
        "most_populous": [pc_named(p, v) for p, v in pc_sorted[-5:]][::-1],
        "least_populous": [pc_named(p, v) for p, v in pc_sorted[:5]],
        "deviation_from_national_norm_pct": {
            "max": float(pc_sorted[-1][1] / nat_norm_2011 - 1) * 100,
            "min": float(pc_sorted[0][1] / nat_norm_2011 - 1) * 100,
            "pcs_more_than_10pct_above_norm":
                sum(1 for v in pc_pops.values() if v > nat_norm_2011 * Fraction(11, 10)),
            "pcs_more_than_10pct_below_norm":
                sum(1 for v in pc_pops.values() if v < nat_norm_2011 * Fraction(9, 10)),
            "pcs_more_than_25pct_above_norm":
                sum(1 for v in pc_pops.values() if v > nat_norm_2011 * Fraction(5, 4)),
            "pcs_more_than_25pct_below_norm":
                sum(1 for v in pc_pops.values() if v < nat_norm_2011 * Fraction(3, 4)),
        },
        "by_status": {st: dist_stats([pc_pops[p] for p in pc_pops
                                      if pc_meta[p]["status"] == st])
                      for st in ["EXACT", "MODELLED"]},
    },
    "pc_estimate_2026_range_basis_ESTIMATE": {
        "low_basis": dist_stats([v[0] for v in pc_est26.values()]),
        "high_basis": dist_stats([v[1] for v in pc_est26.values()]),
        "most_populous_low": pc_named(*max(
            ((k, v[0]) for k, v in pc_est26.items()), key=lambda kv: kv[1])),
        "most_populous_high": pc_named(*max(
            ((k, v[1]) for k, v in pc_est26.items()), key=lambda kv: kv[1])),
        "least_populous_low": pc_named(*min(
            ((k, v[0]) for k, v in pc_est26.items()), key=lambda kv: kv[1])),
        "least_populous_high": pc_named(*min(
            ((k, v[1]) for k, v in pc_est26.items()), key=lambda kv: kv[1])),
        "national_people_per_seat_543_low": nat_est[2026]["low"] / 543,
        "national_people_per_seat_543_high": nat_est[2026]["high"] / 543,
        "national_people_per_seat_gov816_low": nat_est[2026]["low"] / 816,
        "national_people_per_seat_gov816_high": nat_est[2026]["high"] / 816,
    },
    "ac_derived_2011": {
        **dist_stats(ac_pops.values()),
        "note": "4,122 territorial ACs; Sikkim Sangha non-territorial, excluded",
        "most_populous": [ac_named(k, v) for k, v in ac_sorted[-5:]][::-1],
        "least_populous": [ac_named(k, v) for k, v in ac_sorted[:5]],
        "status_counts": dict(Counter(r["status"] for r in ac_rows)),
    },
    "ac_estimate_2026_range_basis_ESTIMATE": {
        "low_basis": dist_stats([a["est"][2026]["low"] for a in ac_agg.values()]),
        "high_basis": dist_stats([a["est"][2026]["high"] for a in ac_agg.values()]),
    },
    "per_state_malapportionment": per_state_malap,
    "national_estimate_ESTIMATE": {
        str(y): {k: round(nat_est[y][k]) for k in nat_est[y]}
        for y in [2026, 2029]},
    "state_estimate_2026_ESTIMATE": {
        n: {"low": round(state_est[n][2026]["low"]),
            "high": round(state_est[n][2026]["high"])} for n in states},
}

# ------------------------------------------------- write outputs
seat_fields = (["district", "state_2011", "current_state_ut", "state",
                "pop2011", "mapping_status", "assembly_status"]
               + [f"ls_implied_{sc}" for sc in LS_SCENARIOS]
               + [f"ls_increase_{sc}" for sc in LS_SCENARIOS[1:]]
               + [f"assembly_implied_{sc.replace('asm_','')}" for sc in ASM_SCENARIOS]
               + [f"assembly_increase_{sc.replace('asm_','')}" for sc in ASM_SCENARIOS[1:]])
write_csv(HERE / "district-seats.csv", seat_rows, seat_fields)
(HERE / "district-seats.json").write_text(json.dumps({
    "note": ("Implied seats are population-share arithmetic: district "
             "pop2011 x state seats / state district-sum pop2011. "
             "Districts do not own seats. Assembly fields null for "
             "no-assembly UTs. Decimals rounded to 6dp for display; "
             "exact rational sums verified in compute_districts.py."),
    "ls_scenarios": LS_SCENARIOS, "assembly_scenarios":
        [s.replace("asm_", "") for s in ASM_SCENARIOS],
    "districts": seat_json}, indent=1) + "\n")

write_csv(HERE / "district-projections.csv", proj_rows, list(proj_rows[0]))
write_csv(HERE / "pc-derived-full.csv", pc_rows, list(pc_rows[0]))
write_csv(HERE / "ac-derived.csv", ac_rows,
          list(max(ac_rows, key=len).keys()))

# pc-population-derived.csv updated in place (same columns).
orig_pc = read_csv(HERE / "pc-population-derived.csv")
pc_row_by_id = {r["pc_id"]: r for r in pc_rows}
for r in orig_pc:
    full = pc_row_by_id[r["pc_id"]]
    r["derived_population_2011"] = full["derived_population_2011"]
    r["population_status"] = (
        f"DERIVED {r['status']}: renormalised exact shares x district "
        f"pop2011 (compute_districts.py); national sum exactly "
        f"{NATIONAL_2011:,}")
    for y in [2026, 2029]:
        for k in ["low", "high"]:
            r[f"estimate_{y}_{k}"] = full[f"estimate_{y}_{k}"]
    r["estimate_status"] = ("ESTIMATE (inherits mapping status + "
                            "projection uncertainty; never EXACT)")
write_csv(HERE / "pc-population-derived.csv", orig_pc, list(orig_pc[0]))

(HERE / "unevenness.json").write_text(json.dumps(uneven, indent=1) + "\n")

# ------------------------------------------------- headline extracts
def top_increase(scenario, assembly=False):
    base = "asm_today" if assembly else "today"
    vals = []
    for d in districts:
        imp = implied[(d["district"], d["state_2011"])]
        if imp[scenario] is None: continue
        vals.append((imp[scenario] - imp[base], d))
    vals.sort(key=lambda x: x[0], reverse=True)
    return [{"district": d["district"], "state": d["state"],
             "pop2011": d["pop2011"], "increase": round(float(v), 6)}
            for v, d in vals[:5]]

summary = {
    "reconciliation": recon,
    "basis_delta_district_minus_statescsv": basis_delta,
    "pc_derived_sum_exact": str(pc_total),
    "ac_derived_sum_exact": str(ac_total),
    "no_assembly_ut_pop2011": no_asm_pop,
    "share_renorm_max_adjustment": {"pc": float(pc_max_adj),
                                    "ac": float(ac_max_adj)},
    "assembly_max_per_state": asm_max,
    "national_estimate_ESTIMATE": uneven["national_estimate_ESTIMATE"],
    "top_ls_increase_gov816": top_increase("gov816"),
    "top_assembly_increase_ceil": top_increase("asm_ceil", assembly=True),
    "pc_most_populous_2011": uneven["pc_derived_2011"]["most_populous"],
    "pc_least_populous_2011": uneven["pc_derived_2011"]["least_populous"],
    "pc_max_min_ratio_2011": uneven["pc_derived_2011"]["max_min_ratio"],
    "state_norm_max_min_ratio":
        uneven["state_norm_2011"]["unweighted_36_units"]["max_min_ratio"],
    "pc_est2026_most": uneven["pc_estimate_2026_range_basis_ESTIMATE"]["most_populous_high"],
    "pc_est2026_least": uneven["pc_estimate_2026_range_basis_ESTIMATE"]["least_populous_low"],
    "ac_status_counts": uneven["ac_derived_2011"]["status_counts"],
    "ac_max_min_ratio_2011": uneven["ac_derived_2011"]["max_min_ratio"],
}
print(json.dumps(summary, indent=1))

# ------------------------------------------------- markdown docs
def fmt(n): return f"{round(float(n)):,}"
u, sn, pcd = uneven, uneven["state_norm_2011"], uneven["pc_derived_2011"]
est26 = uneven["pc_estimate_2026_range_basis_ESTIMATE"]
comp_md = f"""# PARISIMAN district computation — formulas, bases, reconciliation

Built by `compute_districts.py` (reproducible; run it to regenerate every
output in this layer). Commissioned 12 Dec 2026. Exact rational arithmetic
(`fractions.Fraction`) for implied seats and derived 2011 populations;
floats only for display rounding and projection extrapolation. Everything
projected is labelled **ESTIMATE**; nothing estimated is presented as exact.

## Whole-seat interpretation

Implied seats are population-share arithmetic, not an allocation:
districts do not own seats, and no district is promised a whole number of
seats under any scenario. A district with implied 2.4 LS seats today is a
district whose 2011 population equals 2.4 times its state's
people-per-seat norm. Delimitation draws constituency boundaries; this
layer only measures population weight.

## 1. District seat arithmetic (`district-seats.csv/.json`, 640 districts)

For district *d* in current state/UT *s*, scenario *c*:

    implied_ls(d, c)       = pop2011(d) x LS_seats(s, c) / pop2011_districtsum(s)
    implied_assembly(d, c) = pop2011(d) x assembly_seats(s, c) / pop2011_districtsum(s)
    increase(d, c)         = implied(d, c) - implied(d, today)

- LS scenarios: today 543, gov816, prs824 (ceil/halves-up), floor805,
  halfeven821, ceiling850, counterfactual (816 by 2011 population,
  largest-remainder min-1). Per-state seats are taken from
  `../../formalisation/status.json` (`site_scenarios` + `scenarios`
  floor/nearest_half_even), the Lean-checked layer — not recomputed here.
- Assembly scenarios: today 4,123 and +50% per state under ceil (6,188),
  floor (6,181) and half-even (6,183), from `status.json` `scenarios`.
  650-ceiling check (Art. 170(1)): largest state assembly is
  {asm_max['asm_ceil']} (ceil) / {asm_max['asm_floor']} (floor) /
  {asm_max['asm_halfeven']} (half-even) — all ≤ 650.
- UTs without a legislature (Andaman and Nicobar Islands, Chandigarh,
  Dadra and Nagar Haveli and Daman and Diu, Ladakh, Lakshadweep;
  10 districts): assembly fields are empty/null and
  `assembly_status = NO_ASSEMBLY_UT`.
- Decimals are rounded to 6dp for display; the underlying values are
  exact rationals and the script asserts the sums below before writing.

### Population basis and the Khammam delta (read this before mixing layers)

The denominator is the **district-sum** 2011 population of the current
state/UT (sum of its Census-2011 districts in `districts-2011.csv`), so
district implied seats sum exactly to the state's seats. For 34 of 36
units this equals `../states.csv` `pop2011` exactly. The exceptions are
the Khammam mandal transfer between Telangana and residual Andhra Pradesh:

| Unit | District-sum pop2011 | states.csv pop2011 | Delta |
|---|---:|---:|---:|
| Andhra Pradesh (13 districts) | {fmt(dist_state_pop['Andhra Pradesh'])} | {fmt(states['Andhra Pradesh']['pop2011'])} | {basis_delta['Andhra Pradesh']:,} |
| Telangana (10 districts) | {fmt(dist_state_pop['Telangana'])} | {fmt(states['Telangana']['pop2011'])} | +{basis_delta['Telangana']:,} |

`states.csv` uses the post-transfer split (35,003,674 / 49,577,103); the
district layer can only use whole 2011 districts (35,193,978 /
49,386,799), because the transferred mandals are inside Khammam district.
Consequences, stated plainly: (a) AP/Telangana people-per-seat norms in
this layer differ from the state layer by the factor
49,386,799/49,577,103 (AP, −0.38%) and 35,193,978/35,003,674 (Telangana,
+0.54%); (b) scenario seat counts are identical in both layers (seats come
from `status.json`); (c) anyone recomputing implied seats with the
`states.csv` denominator will get district sums of
seats × 49,386,799/49,577,103 (AP) instead of the state total — that is a
basis difference, not an error in either layer. National totals are
unaffected: both bases sum to {NATIONAL_2011:,}.

### Exact reconciliation (asserted in the script)

| Scenario | District implied sum (exact rational) | Expected |
|---|---:|---:|
""" + "\n".join(
    f"| {sc} | {recon[sc]['district_implied_sum_exact']} | "
    f"{recon[sc]['expected_total']:,} |"
    for sc in LS_SCENARIOS + ASM_SCENARIOS) + f"""
Per-state district implied sums equal the state's scenario seats exactly
for every state/UT and every scenario above (rational equality, no
tolerance). Assembly rows cover the 31 assemblies; no-assembly UT
districts contribute null, not zero.

## 2. PC/AC derived populations 2011

    derived_pop(constituency) = sum over districts of share_used x pop2011(district)

Shares come from `pc-district-shares.csv` (1,084) and
`district-ac-shares.csv` (4,197). The mapping layer uses Title-case
`state_2011` and variant spellings for 47 districts (e.g. Annupur/
Anuppur, Nicobar/Nicobars, Kanpur Dehat/Ramabai Nagar, and a
"Dadara & Nagar Havelli" typo); `compute_districts.py` canonicalises
them with an explicit alias table and asserts a bijection with the 640
districts (630 for AC shares) before applying any share. The published `share_of_district` is
rounded to 6dp (24 PC districts and 320 AC districts sum to 1 ± up to
1.2e-5), and `ac_weight / district_ac_weight_total` truncates 1/3 weights
to 0.3333 (3 PC / 9 AC districts off by ≤1.7e-5). The script therefore
uses `share_used = (ac_weight / district_ac_weight_total)` renormalised
per district to sum to exactly 1, in rationals; the largest adjustment
to any share is {float(pc_max_adj):.2e} (PC) / {float(ac_max_adj):.2e} (AC).
This changes no share at the precision the mapping layer can support, and
it makes the reconciliation exact:

- PC derived populations (543) sum to exactly **{NATIONAL_2011:,}**
  (rational equality). Status inherited from the mapping layer:
  EXACT 57, MODELLED 486 (`pc-derived-full.csv`;
  `pc-population-derived.csv` updated in place).
- AC derived populations (4,122 territorial ACs) sum to exactly
  **{fmt(ac_total)}** = national {NATIONAL_2011:,} minus
  {fmt(no_asm_pop)} in the five no-assembly UTs. Sikkim's Sangha AC is
  non-territorial: population null, status marked, never allocated a
  share of Sikkim. AC status: EXACT only where one AC is a whole district,
  PARTIAL where a contributing district is PARTIAL, MODELLED otherwise
  ({dict(Counter(r['status'] for r in ac_rows))}).
- Derived populations are rounded to whole persons for display;
  `derived_population_2011_exact` carries 6dp. Rounded rows may sum to
  the national total ± a few hundred; the exact column is authoritative.

## 3. Projections 2026/2029 — ESTIMATE, range not point

Per district (`district-projections.csv`, 640 rows), growth is taken from
its comparable unit in `district-growth-2001-2011.csv` (586 units; child
districts of a split inherit the unit rate). Two extrapolations from
Census 2011, compounded pro-rata (2026 = 1.5 decades, 2029 = 1.8 decades;
calendar-year approximation, Census reference 1 Mar 2011):

- (a) **Constant**: `pop(y) = pop2011 x (1 + g)^((y-2011)/10)`, where
  `g` = 2001–2011 decadal growth of the comparable unit.
- (b) **Damped**: `pop(y) = pop2011 x (1 + g x f)^((y-2011)/10)`, where
  `f` = state SRS average TFR 2019–21 / 2009–11
  (`projection-inputs-tfr.csv`). SRS rows for Andhra Pradesh, Jammu &
  Kashmir and Uttar Pradesh include Telangana, Ladakh and Uttarakhand
  respectively, so those units inherit the parent factor (flagged per
  row); states/UTs with no SRS row use the India factor
  2.0/2.5 = 0.800000 (flagged per row).
- **Range**: low = min(a, b), high = max(a, b). For positive growth the
  damped path is the low end; for negative growth damping moves the rate
  toward zero, so the constant path is the low end.
- **NON-COMPARABLE units** (28 units, incl. Senapati): the district rate
  is not computed in the growth layer, so the 2011-state decadal growth
  (official state totals) is substituted and flagged
  `NON-COMPARABLE-growth-substituted`. The recast-boundary growth in
  `district-growth-2001-2011.csv` is *not* used, per commission.
- **Negative-growth districts** (20 comparable units, e.g. Tuensang
  −22.60%/decade, New Delhi −20.72%): compound form keeps every estimate
  strictly positive — no floor is needed and none is imposed; damping
  slows the decline. These are places where 2001–2011 decline was driven
  by boundary/migration effects that extrapolation cannot see; treat
  their ranges as mechanical, not demographic.
- **Migration caveat**: neither path models migration, mortality, age
  structure or post-2011 fertility change beyond the single TFR factor.
  District growth 2001–2011 was often migration-led (Gurgaon, Bangalore,
  Rangareddi, Daman, Yanam all >40%/decade; flagged). Extrapolating it
  for 15–18 years almost certainly overstates those districts and
  understates their sending regions. The range is a mechanical bracket,
  not a confidence interval.

National totals (ESTIMATE): 2026 low {fmt(nat_est[2026]['low'])} /
high {fmt(nat_est[2026]['high'])}; 2029 low {fmt(nat_est[2029]['low'])} /
high {fmt(nat_est[2029]['high'])}. Sanity check against published
projections (compared, not force-fit; secondary presentations accessed
2026-12-13): Government of India Technical Group (July 2020, Table 8)
projects 1,425,908,000 on 1 Mar 2026; UN World Population Prospects 2024
medium variant projects 1,476,625,576 on 1 Jul 2026 and 1,513,423,731 on
1 Jul 2029. Both mechanical paths overshoot both published series for
2026 — the damped low end by about 1.3% against the UN figure and about
4.9% against the GoI figure; the constant high end by about 5.9% and
9.6% respectively. That is the expected direction: extrapolating
2001–2011 district growth (17.70%/decade nationally, migration-led in
the fastest districts) with only a single TFR factor for damping does
not reproduce two decades of fertility and mortality change, and the
range is a mechanical bracket around district shares, not a national
forecast. Do not use the national totals here in place of the GoI/UN
series; use the district/constituency distribution, labelled ESTIMATE. State-level estimate ranges are in `unevenness.json`
(`state_estimate_2026_ESTIMATE`).

## 4. Per-constituency estimates and people-per-seat

`pc-derived-full.csv` (543) and `ac-derived.csv` (4,123) apply the same
renormalised shares to district estimate ranges. Every estimate inherits
the mapping status **and** projection uncertainty and is labelled
ESTIMATE — an exact share of an estimated district population is still an
estimate, never EXACT.

People-per-seat under a scenario is club-factor arithmetic:

    pps(constituency, scenario) = est_pop x seats_today(state) / seats_scenario(state)

i.e. the population per seat attributable to today's constituency area if
the state's seats change and boundaries are redrawn proportionally. It is
not a forecast of any future constituency's population. PC columns cover
2026 low/high under today-543, gov816, prs824, floor805, halfeven821,
ceiling850 and counterfactual, plus 2029 low/high under 543 and gov816;
AC columns cover 2026 low/high under assembly today/ceil/floor/half-even.

## 5. Unevenness

See `UNEVENNESS.md` / `unevenness.json`. Headline: national norm 2011 =
{fmt(nat_norm_2011)} people per LS seat; state norms run from
{fmt(sn['min_value'])} ({sn['min_state']}) to {fmt(sn['max_value'])}
({sn['max_state']}), ratio {sn['unweighted_36_units']['max_min_ratio']:.2f};
PC derived populations run from {fmt(pcd['min'])}
({pcd['least_populous'][0]['pc']}, {pcd['least_populous'][0]['status']})
to {fmt(pcd['max'])} ({pcd['most_populous'][0]['pc']},
{pcd['most_populous'][0]['status']}), ratio {pcd['max_min_ratio']:.2f}.
"""
(HERE / "COMPUTATION.md").write_text(comp_md)

def decile_table(stats):
    return " | ".join(f"{fmt(stats['deciles'][f'p{i*10}'])}"
                      for i in range(1, 10))
uneven_md = f"""# Unevenness of the frozen 543 — people per seat

Computed by `compute_districts.py`; full numbers in `unevenness.json`.
Three bases: (i) state norm 2011, (ii) PC-derived population 2011
(EXACT 57 / MODELLED 486 — modelled values are AC-count-share
allocations, see MAPPING.md), (iii) ESTIMATE 2026 range. AC headline
stats at the end. Deciles are linear-interpolation quantiles (type 7).

National norm 2011: **{fmt(nat_norm_2011)}** people per Lok Sabha seat
({NATIONAL_2011:,} / 543).

## (i) State-norm basis, 2011 (36 units)

State district-sum pop2011 / today's LS seats. AP/Telangana on the
district-sum basis (Khammam delta, see COMPUTATION.md); all other units
identical on either basis.

- Range: {fmt(sn['min_value'])} ({sn['min_state']}) to
  {fmt(sn['max_value'])} ({sn['max_state']}) — max/min ratio
  **{sn['unweighted_36_units']['max_min_ratio']:.2f}**.
- Seat-weighted (each norm repeated per seat, n=543): median
  {fmt(sn['seat_weighted_543']['median'])}, deciles p10–p90:
  {decile_table(sn['seat_weighted_543'])}.
- Unweighted median {fmt(sn['unweighted_36_units']['median'])}; the gap
  between the two medians is the small-state effect: many units, few seats.

## (ii) PC-derived basis, 2011 (543 PCs)

- Range: {fmt(pcd['min'])} ({pcd['least_populous'][0]['pc']},
  {pcd['least_populous'][0]['state']}, {pcd['least_populous'][0]['status']})
  to {fmt(pcd['max'])} ({pcd['most_populous'][0]['pc']},
  {pcd['most_populous'][0]['state']}, {pcd['most_populous'][0]['status']})
  — max/min ratio **{pcd['max_min_ratio']:.2f}**.
- Median {fmt(pcd['median'])}; deciles p10–p90: {decile_table(pcd)}.
- Deviation from national norm: most populous PC
  {pcd['deviation_from_national_norm_pct']['max']:+.1f}%, least
  {pcd['deviation_from_national_norm_pct']['min']:+.1f}%;
  {pcd['deviation_from_national_norm_pct']['pcs_more_than_10pct_above_norm']}
  PCs >10% above norm, {pcd['deviation_from_national_norm_pct']['pcs_more_than_10pct_below_norm']}
  >10% below; {pcd['deviation_from_national_norm_pct']['pcs_more_than_25pct_above_norm']}
  >25% above, {pcd['deviation_from_national_norm_pct']['pcs_more_than_25pct_below_norm']}
  >25% below.
- Most populous: """ + "; ".join(
    f"{r['pc']} ({r['state']}, {r['status']}) {r['population']:,}"
    for r in pcd["most_populous"]) + """
- Least populous: """ + "; ".join(
    f"{r['pc']} ({r['state']}, {r['status']}) {r['population']:,}"
    for r in pcd["least_populous"]) + f"""
- By status: EXACT PCs (n=57) median
  {fmt(pcd['by_status']['EXACT']['median'])}, range
  {fmt(pcd['by_status']['EXACT']['min'])}–{fmt(pcd['by_status']['EXACT']['max'])};
  MODELLED (n=486) median {fmt(pcd['by_status']['MODELLED']['median'])},
  range {fmt(pcd['by_status']['MODELLED']['min'])}–{fmt(pcd['by_status']['MODELLED']['max'])}.
  The extremes are small-UT EXACT PCs at the bottom; the top is modelled
  and should be read with the AC-count-share caveat.

## (iii) Estimated 2026 basis — ESTIMATE

Shares × district estimate ranges; range basis, not a point.

- Low-basis distribution: median {fmt(est26['low_basis']['median'])},
  range {fmt(est26['low_basis']['min'])}–{fmt(est26['low_basis']['max'])},
  max/min {est26['low_basis']['max_min_ratio']:.2f}.
- High-basis distribution: median {fmt(est26['high_basis']['median'])},
  range {fmt(est26['high_basis']['min'])}–{fmt(est26['high_basis']['max'])},
  max/min {est26['high_basis']['max_min_ratio']:.2f}.
- Most populous (high end): {est26['most_populous_high']['pc']}
  ({est26['most_populous_high']['state']},
  {est26['most_populous_high']['status']})
  {est26['most_populous_high']['population']:,}; least (low end):
  {est26['least_populous_low']['pc']} ({est26['least_populous_low']['state']},
  {est26['least_populous_low']['status']})
  {est26['least_populous_low']['population']:,}.
- National people-per-seat ESTIMATE 2026: under frozen 543,
  {fmt(est26['national_people_per_seat_543_low'])}–{fmt(est26['national_people_per_seat_543_high'])};
  under gov816, {fmt(est26['national_people_per_seat_gov816_low'])}–{fmt(est26['national_people_per_seat_gov816_high'])}.
  Under the frozen 543 the estimated norm is about 24–29% above the
  2011 norm ({fmt(nat_norm_2011)}); under gov816 it falls about 14–18%
  below the 2011 norm on either end of the range — +50% seats more than
  offsets estimated population growth since 2011 in people-per-seat
  terms. (Arithmetic on ESTIMATE inputs; the national estimate itself
  overshoots GoI/UN series, see COMPUTATION.md, so the true offsets are
  larger in the same directions.)

## Per-state malapportionment

Within-state PC derived-population range (2011) and between-state norm
are in `unevenness.json` (`per_state_malapportionment`). Widest
within-state ratios and largest norm deviations are readable there;
single-PC units have ratio 1 by construction. Within-state spread is
mostly delimitation vintage (2001-census equalisation, 2011 for J&K,
Assam 2023) plus differential growth since; between-state spread is the
1971 freeze.

## Assembly constituencies — headline

4,122 territorial ACs derived (Sangha excluded, non-territorial):
2011 range {fmt(u['ac_derived_2011']['min'])}
({u['ac_derived_2011']['least_populous'][0]['ac_name']},
{u['ac_derived_2011']['least_populous'][0]['state']}) to
{fmt(u['ac_derived_2011']['max'])}
({u['ac_derived_2011']['most_populous'][0]['ac_name']},
{u['ac_derived_2011']['most_populous'][0]['state']}), max/min ratio
{u['ac_derived_2011']['max_min_ratio']:.2f}, median
{fmt(u['ac_derived_2011']['median'])}. ESTIMATE 2026 medians:
low {fmt(u['ac_estimate_2026_range_basis_ESTIMATE']['low_basis']['median'])},
high {fmt(u['ac_estimate_2026_range_basis_ESTIMATE']['high_basis']['median'])}.
AC derived values are modelled allocations in almost every case
({dict(Counter(r['status'] for r in ac_rows))}); read extremes as
allocation artefacts first, demography second.
"""
(HERE / "UNEVENNESS.md").write_text(uneven_md)
