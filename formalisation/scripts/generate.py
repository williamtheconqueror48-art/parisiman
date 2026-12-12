#!/usr/bin/env python3
"""PARISIMAN formalisation generator.

Reads the data contracts (../data/states.json, ../data/constituencies.json)
and the law contract (../law/law.json), and regenerates:
  Parisiman/Data.lean, Parisiman/Checks.lean,
  Parisiman/Counterfactual.lean, Parisiman/Constituencies.lean,
  Parisiman/Audit.lean, status.json

If the contracts are absent it falls back to an embedded schedule
(current Lok Sabha seats / SC / ST / assembly seats sourced from
ECI/Wikipedia schedules and Census 2011 state populations, split to
current boundaries) and flags that in status.json.  Re-run after the
contracts land:

    python3 scripts/generate.py [--check]

--check additionally runs `lake build`, records the result and the
#print axioms audit in status.json, and fails if sorry/admit or
sorryAx appears.
"""
import json
import os
import re
import subprocess
import sys
from datetime import date
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent          # formalisation/
PARISIMAN = ROOT.parent                                 # parisiman/

# ---------------------------------------------------------------- fallback
# name, type, pop2011, ls, sc, st, assembly(elected)
# Populations: Census 2011 (data/census2011-state-population.csv),
# split to current boundaries: AP 49,577,103 / Telangana 35,003,674
# (sum = undivided AP 84,580,777); J&K UT 12,267,013 / Ladakh 274,289
# (sum = undivided J&K 12,541,302); DNHDD 343,709+243,247=586,956.
# Seats/SC/ST: ECI/Wikipedia schedule (543 = 412 GEN + 84 SC + 47 ST).
# Assembly: elected seats (J&K 90 excl. 24 PoK vacant + nominated;
# Puducherry 30 excl. nominated); total 4,123.
FALLBACK_STATES = [
    ("Andhra Pradesh", "state", 49577103, 25, 4, 1, 175),
    ("Arunachal Pradesh", "state", 1383727, 2, 0, 0, 60),
    ("Assam", "state", 31205576, 14, 1, 2, 126),
    ("Bihar", "state", 104099452, 40, 6, 0, 243),
    ("Chhattisgarh", "state", 25545198, 11, 1, 4, 90),
    ("Goa", "state", 1458545, 2, 0, 0, 40),
    ("Gujarat", "state", 60439692, 26, 2, 4, 182),
    ("Haryana", "state", 25351462, 10, 2, 0, 90),
    ("Himachal Pradesh", "state", 6864602, 4, 1, 0, 68),
    ("Jharkhand", "state", 32988134, 14, 1, 5, 81),
    ("Karnataka", "state", 61095297, 28, 5, 2, 224),
    ("Kerala", "state", 33406061, 20, 2, 0, 140),
    ("Madhya Pradesh", "state", 72626809, 29, 4, 6, 230),
    ("Maharashtra", "state", 112374333, 48, 5, 4, 288),
    ("Manipur", "state", 2855794, 2, 0, 1, 60),
    ("Meghalaya", "state", 2966889, 2, 0, 2, 60),
    ("Mizoram", "state", 1097206, 1, 0, 1, 40),
    ("Nagaland", "state", 1978502, 1, 0, 0, 60),
    ("Odisha", "state", 41974218, 21, 3, 5, 147),
    ("Punjab", "state", 27743338, 13, 4, 0, 117),
    ("Rajasthan", "state", 68548437, 25, 4, 3, 200),
    ("Sikkim", "state", 610577, 1, 0, 0, 32),
    ("Tamil Nadu", "state", 72147030, 39, 7, 0, 234),
    ("Telangana", "state", 35003674, 17, 3, 2, 119),
    ("Tripura", "state", 3673917, 2, 0, 1, 60),
    ("Uttar Pradesh", "state", 199812341, 80, 17, 0, 403),
    ("Uttarakhand", "state", 10086292, 5, 1, 0, 70),
    ("West Bengal", "state", 91276115, 42, 10, 2, 294),
    ("Andaman and Nicobar Islands", "UT", 380581, 1, 0, 0, 0),
    ("Chandigarh", "UT", 1055450, 1, 0, 0, 0),
    ("Dadra and Nagar Haveli and Daman and Diu", "UT", 586956, 2, 0, 1, 0),
    ("Delhi", "UT", 16787941, 7, 1, 0, 70),
    ("Jammu and Kashmir", "UT", 12267013, 5, 0, 0, 90),
    ("Ladakh", "UT", 274289, 1, 0, 0, 0),
    ("Lakshadweep", "UT", 64473, 1, 0, 1, 0),
    ("Puducherry", "UT", 1247953, 1, 0, 0, 30),
]
# Government 816 list as reported (law.json seat_scenarios.government,
# REPORTED, Law Minister's 28 Nov 2026 list).  Embedded only as a
# fallback if law/law.json is absent.
FALLBACK_GOV = {
    "Andhra Pradesh": 38, "Arunachal Pradesh": 3, "Assam": 21, "Bihar": 60,
    "Chhattisgarh": 16, "Goa": 3, "Gujarat": 39, "Haryana": 15,
    "Himachal Pradesh": 6, "Jharkhand": 21, "Karnataka": 42, "Kerala": 30,
    "Madhya Pradesh": 43, "Maharashtra": 72, "Manipur": 3, "Meghalaya": 3,
    "Mizoram": 2, "Nagaland": 2, "Odisha": 31, "Punjab": 20,
    "Rajasthan": 38, "Sikkim": 2, "Tamil Nadu": 59, "Telangana": 26,
    "Tripura": 3, "Uttar Pradesh": 120, "Uttarakhand": 8,
    "West Bengal": 63, "Andaman and Nicobar Islands": 1, "Chandigarh": 2,
    "Dadra and Nagar Haveli and Daman and Diu": 2, "Jammu and Kashmir": 7,
    "Ladakh": 1, "Lakshadweep": 1, "Delhi": 11, "Puducherry": 2,
}
ALIASES = {
    "NCT of Delhi": "Delhi", "Delhi (NCT)": "Delhi",
    "National Capital Territory of Delhi": "Delhi",
    "Jammu & Kashmir": "Jammu and Kashmir",
    "Andaman & Nicobar Islands": "Andaman and Nicobar Islands",
    "Dadra & Nagar Haveli and Daman & Diu":
        "Dadra and Nagar Haveli and Daman and Diu",
}

# ---------------------------------------------------------------- arithmetic
# Mirrors Parisiman/Basic.lean definitions exactly.
def inc_floor(n): return (3 * n) // 2
def inc_ceil(n): return (3 * n + 1) // 2
def inc_half_up(n): return (3 * n + 1) // 2
def inc_half_even(n):
    q, r = divmod(3 * n, 2)
    if r == 0:
        return q
    return q if q % 2 == 0 else q + 1

RULES = {"floor": inc_floor, "ceil": inc_ceil,
         "nearest_half_up": inc_half_up, "nearest_half_even": inc_half_even}

def third_floor(n): return n // 3
def third_ceil(n): return (n + 2) // 3
def third_nearest(n): return (n + 1) // 3

def round_half_up_div(num, den):
    return (2 * num + den) // (2 * den) if den else 0

def scaled_reserved(reserved_now, seats_now, seats_new):
    return round_half_up_div(reserved_now * seats_new, seats_now)

def lr_alloc(weights, names, H, min1=False):
    """Largest remainder; tie-break remainder desc, weight desc, name asc."""
    W = sum(weights)
    quotas = [Fraction(w * H, W) for w in weights]
    base = [max(1, int(q)) if min1 else int(q) for q in quotas]
    alloc = base[:]
    rem = H - sum(base)
    order = sorted(range(len(weights)),
                   key=lambda i: (-(quotas[i] - int(quotas[i])),
                                  -weights[i], names[i]))
    if rem >= 0:
        for i in order[:rem]:
            alloc[i] += 1
    else:  # remove from smallest remainders, never below the minimum
        floor_min = 1 if min1 else 0
        for i in reversed(order):
            if rem == 0:
                break
            if alloc[i] > floor_min:
                alloc[i] -= 1
                rem += 1
    assert sum(alloc) == H, (H, sum(alloc))
    return alloc

def dhondt_alloc(pops, names, H):
    alloc = [0] * len(pops)
    for _ in range(H):
        i = max(range(len(pops)),
                key=lambda i: (Fraction(pops[i], alloc[i] + 1), pops[i]))
        alloc[i] += 1
    return alloc

# ---------------------------------------------------------------- loading
def load_json(path):
    if path.exists():
        try:
            return json.loads(path.read_text())
        except Exception as e:
            print(f"warn: {path} unparseable: {e}", file=sys.stderr)
    return None

def norm_name(n):
    return ALIASES.get(n, n)

def load_states():
    raw = load_json(PARISIMAN / "data" / "states.json")
    retrieved = None
    rows = None
    if isinstance(raw, dict):
        rows = raw.get("states")
        retrieved = raw.get("retrieved")
    elif isinstance(raw, list):
        rows = raw
    if not rows:
        states = [dict(name=n, type=t, pop2011=p, ls=ls, sc=sc, st=st,
                       assembly=a)
                  for (n, t, p, ls, sc, st, a) in FALLBACK_STATES]
        return states, "fallback-embedded-schedule", retrieved
    states = []
    for r in rows:
        states.append(dict(
            name=r["name"],
            type=r.get("type", "state"),
            pop2011=r["pop2011"],
            ls=r.get("ls_seats_now", r.get("lok_sabha_seats")),
            sc=r.get("sc_reserved", r.get("ls_sc_seats", 0)),
            st=r.get("st_reserved", r.get("ls_st_seats", 0)),
            assembly=r.get("assembly_seats") or 0,
        ))
    return states, "data/states.json", retrieved

def load_constituencies():
    raw = load_json(PARISIMAN / "data" / "constituencies.json")
    if isinstance(raw, dict):
        return raw.get("constituencies") or []
    if isinstance(raw, list):
        return raw
    return []

def load_gov_prs(states):
    law = load_json(PARISIMAN / "law" / "law.json")
    gov = prs = None
    source = "fallback-embedded-government-list"
    if isinstance(law, dict):
        scen = law.get("seat_scenarios", {})
        if scen.get("government", {}).get("per_state"):
            gov = {norm_name(k): v
                   for k, v in scen["government"]["per_state"].items()}
            source = "law/law.json seat_scenarios.government (REPORTED)"
        if scen.get("prs", {}).get("per_state"):
            prs = {norm_name(k): v
                   for k, v in scen["prs"]["per_state"].items()}
    if gov is None:
        gov = dict(FALLBACK_GOV)
    gov_list = [gov[norm_name(s["name"])] for s in states]
    prs_list = ([prs[norm_name(s["name"])] for s in states]
                if prs else [inc_ceil(s["ls"]) for s in states])
    return gov_list, prs_list, source

def slug(name):
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")

def lean_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'

def lean_list_nat(xs):
    return "[" + ", ".join(str(x) for x in xs) + "]"

def lean_list_str(xs):
    return "[" + ", ".join(lean_str(x) for x in xs) + "]"

# ---------------------------------------------------------------- main
def main():
    check = "--check" in sys.argv
    states, states_source, retrieved = load_states()
    pcs = load_constituencies()
    gov_list, prs_list, gov_source = load_gov_prs(states)
    names = [s["name"] for s in states]
    idx = {norm_name(n): i for i, n in enumerate(names)}
    is_state = [str(s["type"]).lower() == "state" for s in states]
    pops = [s["pop2011"] for s in states]
    pop_total = sum(pops)
    ls_total = sum(s["ls"] for s in states)
    snapshot = retrieved or date.today().isoformat()

    # scenario seat lists
    scen_seats = {rule: [f(s["ls"]) for s in states]
                  for rule, f in RULES.items()}
    scen_seats["gov816"] = gov_list
    scen_seats["ceiling850"] = lr_alloc([s["ls"] for s in states], names, 850)
    scen_assembly_rule = {rule: RULES[rule] for rule in RULES}
    scen_assembly_rule["gov816"] = inc_ceil   # gov list is LS-only
    scen_assembly_rule["ceiling850"] = inc_ceil

    def subtotal(seats, want_state):
        return sum(v for v, st in zip(seats, is_state) if st == want_state)

    # ---------------- status scenarios ----------------
    scenarios = {}
    for scen, seats in scen_seats.items():
        total = sum(seats)
        asm_f = scen_assembly_rule[scen]
        direct_f = RULES.get(scen, inc_ceil)
        per_state = {}
        for s, new in zip(states, seats):
            sc_new = scaled_reserved(s["sc"], s["ls"], new)
            st_new = scaled_reserved(s["st"], s["ls"], new)
            asm_new = asm_f(s["assembly"]) if s["assembly"] else 0
            per_state[s["name"]] = {
                "now": s["ls"], "new": new, "seats": new,
                "women": third_nearest(new),
                "women_ceil": third_ceil(new),
                "women_floor": third_floor(new),
                "sc": sc_new, "st": st_new,
                "sc_direct50": direct_f(s["sc"]),
                "st_direct50": direct_f(s["st"]),
                "sc_women": third_nearest(sc_new),
                "sc_women_ceil": third_ceil(sc_new),
                "st_women": third_nearest(st_new),
                "st_women_ceil": third_ceil(st_new),
                "assembly_now": s["assembly"],
                "assembly_new": asm_new,
                "assembly_women": third_nearest(asm_new) if asm_new else 0,
                "assembly_women_ceil": third_ceil(asm_new) if asm_new else 0,
                "pop2011": s["pop2011"],
                "pop_per_seat_now": round(s["pop2011"] / s["ls"], 2),
                "pop_per_seat_new": round(s["pop2011"] / new, 2) if new else None,
                "norm_pop_per_new_seat": round(s["pop2011"] / new, 2) if new else None,
                "club_factor": round(new / s["ls"], 6),
                "share_now_pct": round(100 * s["ls"] / ls_total, 6),
                "share_new_pct": round(100 * new / total, 6),
                "share_deviation_pp": round(
                    100 * (new / total - s["ls"] / ls_total), 6),
            }
        devs = [(abs(new * ls_total - s["ls"] * total), s["name"])
                for s, new in zip(states, seats)]
        max_dev_cross, max_dev_state = max(devs)
        scenarios[scen] = {
            "total": total,
            "states_total": subtotal(seats, True),
            "uts_total": subtotal(seats, False),
            "ceiling_850_ok": total <= 850,
            "states_ceiling_815_ok": subtotal(seats, True) <= 815,
            "uts_ceiling_35_ok": subtotal(seats, False) <= 35,
            "women_total_nearest": sum(third_nearest(x) for x in seats),
            "women_total_ceil": sum(third_ceil(x) for x in seats),
            "women_total_floor": sum(third_floor(x) for x in seats),
            "sc_total_scaled": sum(
                scaled_reserved(s["sc"], s["ls"], new)
                for s, new in zip(states, seats)),
            "st_total_scaled": sum(
                scaled_reserved(s["st"], s["ls"], new)
                for s, new in zip(states, seats)),
            "sc_women_total_nearest": sum(
                third_nearest(scaled_reserved(s["sc"], s["ls"], new))
                for s, new in zip(states, seats)),
            "sc_women_total_ceil": sum(
                third_ceil(scaled_reserved(s["sc"], s["ls"], new))
                for s, new in zip(states, seats)),
            "st_women_total_nearest": sum(
                third_nearest(scaled_reserved(s["st"], s["ls"], new))
                for s, new in zip(states, seats)),
            "st_women_total_ceil": sum(
                third_ceil(scaled_reserved(s["st"], s["ls"], new))
                for s, new in zip(states, seats)),
            "sc_total_direct50": sum(direct_f(s["sc"]) for s in states),
            "st_total_direct50": sum(direct_f(s["st"]) for s in states),
            "assembly_total_new": sum(
                asm_f(s["assembly"]) if s["assembly"] else 0 for s in states),
            "assembly_max_new": max(
                asm_f(s["assembly"]) if s["assembly"] else 0 for s in states),
            "assembly_ceiling_650_ok": max(
                asm_f(s["assembly"]) if s["assembly"] else 0
                for s in states) <= 650,
            "assembly_women_total_nearest": sum(
                third_nearest(asm_f(s["assembly"]))
                for s in states if s["assembly"]),
            "assembly_women_total_ceil": sum(
                third_ceil(asm_f(s["assembly"]))
                for s in states if s["assembly"]),
            "pop_per_seat_national": round(pop_total / total, 2),
            "share_deviation_max_cross": max_dev_cross,
            "share_deviation_max_pp": round(
                100 * max_dev_cross / (ls_total * total), 6),
            "share_deviation_max_state": max_dev_state,
            "per_state": per_state,
        }

    # ---------------- counterfactual ----------------
    counterfactual = {
        "label": "COUNTERFACTUAL — pure 2011-population apportionment; "
                 "not the 2026 Acts (shares frozen until 2051)",
        "tie_break": "remainder desc, population desc, name asc",
    }
    cf_allocs = {}
    for H in (543, 816):
        for method, alloc in [
            ("largest_remainder", lr_alloc(pops, names, H)),
            ("largest_remainder_min1", lr_alloc(pops, names, H, min1=True)),
            ("dhondt_jefferson", dhondt_alloc(pops, names, H)),
        ]:
            cf_allocs[(method, H)] = alloc
            counterfactual[f"{method}_{H}"] = {
                "house_size": H, "total": sum(alloc),
                "per_state": {s["name"]: {"seats": a, "now": s["ls"],
                                          "delta_vs_now": a - s["ls"]}
                              for s, a in zip(states, alloc)},
            }
    # Alabama witness: first house-size increase >= 544 where a unit loses
    alabama = None
    prev = lr_alloc(pops, names, 543)
    for H in range(544, 900):
        alloc = lr_alloc(pops, names, H)
        losers = [(names[i], prev[i], alloc[i])
                  for i in range(len(states)) if alloc[i] < prev[i]]
        if losers:
            alabama = {"method": "largest_remainder",
                       "house_from": H - 1, "house_to": H,
                       "losers": [{"state": n, "seats_from": a, "seats_to": b}
                                  for n, a, b in losers],
                       "alloc_from": prev, "alloc_to": alloc}
            break
        prev = alloc
    if alabama:
        counterfactual["alabama_paradox_witness"] = {
            k: v for k, v in alabama.items()
            if k not in ("alloc_from", "alloc_to")}

    # ---------------- Lean: Data.lean ----------------
    data_lean = f"""/-!
# PARISIMAN — generated data (scripts/generate.py; do not edit by hand)

Source: {states_source}; government list: {gov_source}.
Snapshot: {snapshot}.  Assembly seats are elected seats (J&K 90 excl.
24 PoK vacant and nominated members; Puducherry 30 excl. nominated).
-/

namespace Parisiman

structure StateRecord where
  name : String
  isState : Bool
  pop : Nat
  ls : Nat
  sc : Nat
  st : Nat
  assembly : Nat
deriving DecidableEq, Repr

def states : List StateRecord :=
"""
    rows = []
    for s, st_ in zip(states, is_state):
        rows.append(
            f"  ⟨{lean_str(s['name'])}, {str(st_).lower()}, {s['pop2011']}, "
            f"{s['ls']}, {s['sc']}, {s['st']}, {s['assembly']}⟩")
    data_lean += "  [\n" + ",\n".join(rows) + "\n  ]\n\n"
    data_lean += f"""/-- Government 816 list, aligned with `states` (REPORTED; see
law/LAW.md §7).  Follows no consistent rounding rule. -/
def govSeats : List Nat := {lean_list_nat(gov_list)}

/-- PRS 824 list, aligned with `states` (halves rounded up). -/
def prsSeats : List Nat := {lean_list_nat(prs_list)}

/-- Ceiling-850 allocation: today's shares scaled to 850 by largest
remainder (a bound-filling exercise, not a proposal). -/
def ceiling850Seats : List Nat := {lean_list_nat(scen_seats['ceiling850'])}

end Parisiman
"""
    (ROOT / "Parisiman" / "Data.lean").write_text(data_lean)

    # ---------------- Lean: Checks.lean ----------------
    ceil_total = scenarios["ceil"]["total"]
    odd_names = [s["name"] for s in states if s["ls"] % 2 == 1]
    odd_asm = [s["name"] for s in states if s["assembly"] % 2 == 1]
    single_seat = [s["name"] for s in states if s["ls"] == 1]
    L = []
    L.append(f"""import Parisiman.Basic
import Parisiman.Data

/-!
# PARISIMAN — generated checks (scripts/generate.py; do not edit)

Every theorem here is kernel-checked by `decide` against the data in
`Data.lean`.  Legal premises are listed in README.md / status.json;
what is proved is arithmetic given those premises and that data.
-/

namespace Parisiman

theorem states_count : states.length = {len(states)} := by decide
theorem pop_total : (states.map StateRecord.pop).foldl (· + ·) 0
    = {pop_total} := by decide
theorem ls_total : (states.map StateRecord.ls).foldl (· + ·) 0
    = {ls_total} := by decide
theorem ls_states_total :
    ((states.filter (fun s => s.isState)).map StateRecord.ls).foldl (· + ·) 0
    = {subtotal([s['ls'] for s in states], True)} := by decide
theorem ls_uts_total :
    ((states.filter (fun s => !s.isState)).map StateRecord.ls).foldl (· + ·) 0
    = {subtotal([s['ls'] for s in states], False)} := by decide
theorem sc_total_now : (states.map StateRecord.sc).foldl (· + ·) 0
    = {sum(s['sc'] for s in states)} := by decide
theorem st_total_now : (states.map StateRecord.st).foldl (· + ·) 0
    = {sum(s['st'] for s in states)} := by decide
theorem assembly_total_now :
    (states.map StateRecord.assembly).foldl (· + ·) 0
    = {sum(s['assembly'] for s in states)} := by decide

/-- Exact 50% of {ls_total} is {ls_total * 3 // 2}.5: `3·{ls_total} =
{3 * ls_total} = 2·{3 * ls_total // 2} + 1`.  No integer house size is
exactly +50%; half-seat rounding is unavoidable and the Acts are
silent on it. -/
theorem exact_fifty_percent :
    3 * {ls_total} = {3 * ls_total} ∧ {3 * ls_total} = 2 * {3 * ls_total // 2} + 1 := by
  decide

/-- The half-seat cases: units with odd current Lok Sabha seats. -/
theorem odd_ls_units :
    (states.filter (fun s => s.ls % 2 == 1)).map StateRecord.name
    = {lean_list_str(odd_names)} := by decide

theorem odd_assembly_units :
    (states.filter (fun s => s.assembly % 2 == 1)).map StateRecord.name
    = {lean_list_str(odd_asm)} := by decide

theorem single_seat_units :
    (states.filter (fun s => s.ls == 1)).map StateRecord.name
    = {lean_list_str(single_seat)} := by decide
""")
    rule_lean = {"floor": "incFloor", "ceil": "incCeil",
                 "nearest_half_up": "incHalfUp",
                 "nearest_half_even": "incHalfEven"}
    for rule, fn in rule_lean.items():
        sc = scenarios[rule]
        L.append(f"""
theorem scenario_{rule}_total :
    (states.map (fun s => {fn} s.ls)).foldl (· + ·) 0 = {sc['total']} := by decide
theorem scenario_{rule}_split :
    ((states.filter (fun s => s.isState)).map (fun s => {fn} s.ls)).foldl (· + ·) 0
      = {sc['states_total']} ∧
    ((states.filter (fun s => !s.isState)).map (fun s => {fn} s.ls)).foldl (· + ·) 0
      = {sc['uts_total']} := by decide
theorem scenario_{rule}_ceilings :
    {sc['total']} ≤ 850 ∧ {sc['states_total']} ≤ 815 ∧ {sc['uts_total']} ≤ 35 := by
  decide
theorem scenario_{rule}_women :
    (states.map (fun s => thirdNearest ({fn} s.ls))).foldl (· + ·) 0
      = {sc['women_total_nearest']} ∧
    (states.map (fun s => thirdCeil ({fn} s.ls))).foldl (· + ·) 0
      = {sc['women_total_ceil']} ∧
    (states.map (fun s => thirdFloor ({fn} s.ls))).foldl (· + ·) 0
      = {sc['women_total_floor']} := by decide
theorem scenario_{rule}_sc_st_scaled :
    (states.map (fun s => scaledReserved s.sc s.ls ({fn} s.ls))).foldl (· + ·) 0
      = {sc['sc_total_scaled']} ∧
    (states.map (fun s => scaledReserved s.st s.ls ({fn} s.ls))).foldl (· + ·) 0
      = {sc['st_total_scaled']} := by decide
theorem scenario_{rule}_sc_st_women :
    (states.map (fun s =>
      thirdNearest (scaledReserved s.sc s.ls ({fn} s.ls)))).foldl (· + ·) 0
      = {sc['sc_women_total_nearest']} ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.sc s.ls ({fn} s.ls)))).foldl (· + ·) 0
      = {sc['sc_women_total_ceil']} ∧
    (states.map (fun s =>
      thirdNearest (scaledReserved s.st s.ls ({fn} s.ls)))).foldl (· + ·) 0
      = {sc['st_women_total_nearest']} ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.st s.ls ({fn} s.ls)))).foldl (· + ·) 0
      = {sc['st_women_total_ceil']} := by decide
theorem scenario_{rule}_sc_st_direct50 :
    (states.map (fun s => {fn} s.sc)).foldl (· + ·) 0
      = {sc['sc_total_direct50']} ∧
    (states.map (fun s => {fn} s.st)).foldl (· + ·) 0
      = {sc['st_total_direct50']} := by decide
theorem scenario_{rule}_assembly :
    (states.map (fun s => {fn} s.assembly)).foldl (· + ·) 0
      = {sc['assembly_total_new']} ∧
    (states.map (fun s => {fn} s.assembly)).foldl (fun a b => max a b) 0
      = {sc['assembly_max_new']} ∧ {sc['assembly_max_new']} ≤ 650 := by decide
theorem scenario_{rule}_assembly_women :
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdNearest ({fn} s.assembly))).foldl (· + ·) 0
      = {sc['assembly_women_total_nearest']} ∧
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdCeil ({fn} s.assembly))).foldl (· + ·) 0
      = {sc['assembly_women_total_ceil']} := by decide
theorem scenario_{rule}_share_deviation_max :
    (states.map (fun s =>
      Int.natAbs (({fn} s.ls * {ls_total} : Int) - s.ls * {sc['total']}))).foldl
      (fun a b => max a b) 0 = {sc['share_deviation_max_cross']} := by decide
theorem scenario_{rule}_pop_per_seat :
    {pop_total} / {sc['total']} = {pop_total // sc['total']} ∧
    {pop_total // sc['total']} * {sc['total']} ≤ {pop_total} ∧
    {pop_total} < ({pop_total // sc['total']} + 1) * {sc['total']} := by decide
""")
    g = scenarios["gov816"]
    miz, ani = idx["Mizoram"], idx["Andaman and Nicobar Islands"]
    dnhdd, aru = idx["Dadra and Nagar Haveli and Daman and Diu"], \
        idx["Arunachal Pradesh"]
    L.append(f"""
/-! ## Government 816 list (REPORTED data, not a rule) -/

theorem gov816_total : govSeats.foldl (· + ·) 0 = {g['total']} := by decide
theorem gov816_split :
    (((govSeats.zip states).filter (fun p => p.2.isState)).map Prod.fst).foldl
      (· + ·) 0 = {g['states_total']} ∧
    (((govSeats.zip states).filter (fun p => !p.2.isState)).map Prod.fst).foldl
      (· + ·) 0 = {g['uts_total']} := by decide
theorem gov816_ceilings :
    {g['total']} ≤ 850 ∧ {g['states_total']} ≤ 815 ∧ {g['uts_total']} ≤ 35 := by
  decide
theorem gov816_women :
    (govSeats.map thirdNearest).foldl (· + ·) 0 = {g['women_total_nearest']} ∧
    (govSeats.map thirdCeil).foldl (· + ·) 0 = {g['women_total_ceil']} ∧
    (govSeats.map thirdFloor).foldl (· + ·) 0 = {g['women_total_floor']} := by
  decide
theorem gov816_sc_st_scaled :
    ((states.zip govSeats).map
      (fun p => scaledReserved p.1.sc p.1.ls p.2)).foldl (· + ·) 0
      = {g['sc_total_scaled']} ∧
    ((states.zip govSeats).map
      (fun p => scaledReserved p.1.st p.1.ls p.2)).foldl (· + ·) 0
      = {g['st_total_scaled']} := by decide
theorem gov816_share_deviation_max :
    ((states.zip govSeats).map (fun p =>
      Int.natAbs ((p.2 * {ls_total} : Int) - p.1.ls * {g['total']}))).foldl
      (fun a b => max a b) 0 = {g['share_deviation_max_cross']} := by decide
theorem gov816_pop_per_seat :
    {pop_total} / {g['total']} = {pop_total // g['total']} := by decide

/-- Witness values: Mizoram 1 → 2 but Andaman & Nicobar Islands
1 → 1 in the government list. -/
theorem gov816_witness_values :
    govSeats[{miz}]? = some {gov_list[miz]} ∧
    govSeats[{ani}]? = some {gov_list[ani]} ∧
    (states[{miz}]?).map StateRecord.ls = some {states[miz]['ls']} ∧
    (states[{ani}]?).map StateRecord.ls = some {states[ani]['ls']} := by decide

/-- Hence no rule that is a function of current seats alone produces
the government list: it would need `f 1 = 2` and `f 1 = 1`. -/
theorem gov816_not_uniform_rule :
    ¬ ∃ f : Nat → Nat, f 1 = {gov_list[miz]} ∧ f 1 = {gov_list[ani]} := by
  rintro ⟨f, h1, h2⟩
  omega

/-- Stronger: DNHDD has 2 seats (exact +50% is 3 under every
rounding) but the government list keeps it at {gov_list[dnhdd]}, while
Arunachal Pradesh, also 2 seats, goes to {gov_list[aru]}. -/
theorem gov816_not_any_rounding :
    (∀ rule : RoundingRule, inc rule 2 = 3) ∧
    govSeats[{dnhdd}]? = some {gov_list[dnhdd]} ∧
    govSeats[{aru}]? = some {gov_list[aru]} := by
  refine ⟨fun rule => ?_, by decide, by decide⟩
  cases rule <;> decide

theorem prs824_total : prsSeats.foldl (· + ·) 0
    = {sum(prs_list)} := by decide
theorem prs824_is_halves_up :
    prsSeats = states.map (fun s => incCeil s.ls) := by decide

/-! ## Ceiling-850 filling breaches the States sub-ceiling -/

theorem ceiling850_total : ceiling850Seats.foldl (· + ·) 0 = 850 := by decide
theorem ceiling850_split :
    (((ceiling850Seats.zip states).filter (fun p => p.2.isState)).map
      Prod.fst).foldl (· + ·) 0
      = {scenarios['ceiling850']['states_total']} ∧
    (((ceiling850Seats.zip states).filter (fun p => !p.2.isState)).map
      Prod.fst).foldl (· + ·) 0
      = {scenarios['ceiling850']['uts_total']} := by decide
/-- Filling 850 in today's proportions gives States
{scenarios['ceiling850']['states_total']} > 815: the Art. 81(1) States
sub-ceiling is breached even though the total is exactly 850. -/
theorem ceiling850_breaches_states_ceiling :
    {scenarios['ceiling850']['states_total']} > 815 ∧
    {scenarios['ceiling850']['uts_total']} ≤ 35 := by decide

/-! ## Integral-multiple proviso (Delimitation Act s.8) vs +50%

Units where no assembly total within rounding of +50%
(`⌊3a/2⌋` or `⌈3a/2⌉`) is an integral multiple of the unit's new
Lok Sabha seats under the stated rule. -/
""")
    for rule, fn in rule_lean.items():
        bad = [s["name"] for s in states if s["assembly"]
               and not any(a % RULES[rule](s["ls"]) == 0
                           for a in {inc_floor(s["assembly"]),
                                     inc_ceil(s["assembly"])})]
        L.append(f"""
theorem integral_multiple_incompatible_{rule} :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % {fn} s.ls != 0 &&
      incCeil s.assembly % {fn} s.ls != 0)).map StateRecord.name
    = {lean_list_str(bad)} := by decide
theorem integral_multiple_incompatible_{rule}_count :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % {fn} s.ls != 0 &&
      incCeil s.assembly % {fn} s.ls != 0)).length = {len(bad)} := by decide
""")
    # UT assembly floors
    delhi, pudu, jk = idx["Delhi"], idx["Puducherry"], idx["Jammu and Kashmir"]
    L.append(f"""
/-! ## UT assembly floors (UT Laws (Amendment) Act, 2026)

Delhi ≥ 70, Puducherry ≥ 30 (elected; +5 nominated after
readjustment), J&K ≥ 114 total incl. 24 PoK vacant (elected 90 now).
+50% on elected seats clears every floor; the J&K/Puducherry
nominated-member denominator is unspecified in the Acts (premise). -/
theorem ut_assembly_floors_ceil :
    incCeil {states[delhi]['assembly']} = {inc_ceil(states[delhi]['assembly'])} ∧
    {inc_ceil(states[delhi]['assembly'])} ≥ 70 ∧
    incCeil {states[pudu]['assembly']} = {inc_ceil(states[pudu]['assembly'])} ∧
    {inc_ceil(states[pudu]['assembly'])} ≥ 30 ∧
    incCeil {states[jk]['assembly']} = {inc_ceil(states[jk]['assembly'])} ∧
    {inc_ceil(states[jk]['assembly'])} + 24 ≥ 114 := by decide

/-! ## Per-state record verification

One theorem per unit: the record as stored, every scenario value,
women's seats (nearest and ceil readings), SC/ST scaled by the
Art. 330(2) proportion proxy, assembly +50%, population per seat
now and under halves-up, and the exact cross-multiplied
share deviation under halves-up. -/
""")
    for i, s in enumerate(states):
        new_ceil = inc_ceil(s["ls"])
        dev = abs(new_ceil * ls_total - s["ls"] * ceil_total)
        L.append(f"""
theorem record_{slug(s['name'])} :
    states[{i}]? = some ⟨{lean_str(s['name'])}, {str(is_state[i]).lower()}, {s['pop2011']}, {s['ls']}, {s['sc']}, {s['st']}, {s['assembly']}⟩ ∧
    incFloor {s['ls']} = {inc_floor(s['ls'])} ∧
    incCeil {s['ls']} = {new_ceil} ∧
    incHalfEven {s['ls']} = {inc_half_even(s['ls'])} ∧
    govSeats[{i}]? = some {gov_list[i]} ∧
    thirdNearest {new_ceil} = {third_nearest(new_ceil)} ∧
    thirdCeil {new_ceil} = {third_ceil(new_ceil)} ∧
    scaledReserved {s['sc']} {s['ls']} {new_ceil} = {scaled_reserved(s['sc'], s['ls'], new_ceil)} ∧
    scaledReserved {s['st']} {s['ls']} {new_ceil} = {scaled_reserved(s['st'], s['ls'], new_ceil)} ∧
    incCeil {s['assembly']} = {inc_ceil(s['assembly'])} ∧
    {s['pop2011']} / {s['ls']} = {s['pop2011'] // s['ls']} ∧
    {s['pop2011']} / {new_ceil} = {s['pop2011'] // new_ceil} ∧
    Int.natAbs (({new_ceil} * {ls_total} : Int) - {s['ls']} * {ceil_total}) = {dev} := by
  decide
""")
    L.append("\nend Parisiman\n")
    (ROOT / "Parisiman" / "Checks.lean").write_text("".join(L))

    # ---------------- Lean: Counterfactual.lean ----------------
    C = [f"""import Parisiman.Apportionment
import Parisiman.Data

/-!
# PARISIMAN — counterfactual apportionment (generated; do not edit)

COUNTERFACTUAL, labelled as such: pure 2011-population apportionment
is not what the 2026 Acts do.  Allocations computed by the generator
(exact fractions; tie-break remainder desc, population desc, name
asc) and verified here against each method's characterising
conditions (see Apportionment.lean).
-/

namespace Parisiman

def pops : List Nat := states.map StateRecord.pop
def lsWeights : List Nat := states.map StateRecord.ls
"""]
    cf_defs = {}
    for (method, H), alloc in sorted(cf_allocs.items()):
        dname = f"cf_{method}_{H}"
        cf_defs[(method, H)] = dname
        C.append(f"\ndef {dname} : List Nat := {lean_list_nat(alloc)}\n")
    C.append(f"""
def cf_ceiling850 : List Nat := ceiling850Seats
""")
    for (method, H), alloc in sorted(cf_allocs.items()):
        dname = cf_defs[(method, H)]
        if method == "largest_remainder":
            chk = f"lrCheck pops {dname} {H} {pop_total} = true"
        elif method == "largest_remainder_min1":
            chk = f"lrMin1Check pops {dname} {H} {pop_total} = true"
        else:
            chk = f"dhondtCheck pops {dname} {H} = true"
        C.append(f"""
theorem {dname}_verified : {chk} := by decide
theorem {dname}_total : {dname}.foldl (· + ·) 0 = {H} := by decide
""")
    C.append(f"""
/-- The ceiling-850 list is the largest-remainder scaling of today's
seat shares (weights = current seats, total weight {ls_total}). -/
theorem ceiling850_is_lr_scaling :
    lrCheck lsWeights cf_ceiling850 850 {ls_total} = true := by decide
""")
    if alabama:
        loser = alabama["losers"][0]
        li = idx[norm_name(loser["state"])]
        C.append(f"""
def cf_lr_{alabama['house_from']} : List Nat := {lean_list_nat(alabama['alloc_from'])}
def cf_lr_{alabama['house_to']} : List Nat := {lean_list_nat(alabama['alloc_to'])}

/-- Alabama paradox witness (largest remainder, 2011 populations):
enlarging the house {alabama['house_from']} → {alabama['house_to']} costs
{loser['state']} a seat ({loser['seats_from']} → {loser['seats_to']}).  Both
allocations are verified against the largest-remainder conditions;
the witness is under the stated tie-break. -/
theorem alabama_paradox_witness :
    lrCheck pops cf_lr_{alabama['house_from']} {alabama['house_from']} {pop_total} = true ∧
    lrCheck pops cf_lr_{alabama['house_to']} {alabama['house_to']} {pop_total} = true ∧
    cf_lr_{alabama['house_from']}[{li}]? = some {loser['seats_from']} ∧
    cf_lr_{alabama['house_to']}[{li}]? = some {loser['seats_to']} := by decide
""")
    C.append("\nend Parisiman\n")
    (ROOT / "Parisiman" / "Counterfactual.lean").write_text("".join(C))

    # ---------------- Lean: Constituencies.lean ----------------
    res_code = {"GEN": 0, "SC": 1, "ST": 2}
    pc_rows = []
    found = []
    for c in pcs:
        si = idx.get(norm_name(c["state"]))
        code = res_code.get(str(c.get("reserved", "GEN")).upper(), 0)
        pop = c.get("pop2011")
        pc_rows.append((si if si is not None else 999, code,
                        pop or 0, bool(pop)))
        if pop:
            s = states[si]
            new_ceil = inc_ceil(s["ls"])
            found.append({
                "id": c.get("id"), "name": c.get("name"),
                "state": c["state"], "reserved": c.get("reserved"),
                "pop2011": pop,
                "state_pop2011": s["pop2011"],
                "norm_pop_per_new_seat_ceil": round(
                    s["pop2011"] / new_ceil, 2),
                "ratio_pc_pop_to_norm_ceil": round(
                    pop * new_ceil / s["pop2011"], 6),
                "ratio_pc_pop_to_norm_gov816": round(
                    pop * gov_list[si] / s["pop2011"], 6),
            })
    P = [f"""import Parisiman.Basic
import Parisiman.Data

set_option maxRecDepth 16384

/-!
# PARISIMAN — per-constituency verification (generated; do not edit)

Coverage, stated plainly: PC-level Census 2011 population is FOUND
for {len(found)} of {len(pcs)} constituencies (single-PC territories,
exact identity) and NOT_FOUND for {len(pcs) - len(found)}; no published
PC-level Census 2011 table exists in public ECI/Census sources and
nothing is modelled.  Every record is verified for reserved status
and state norm arithmetic; the PC-population-to-norm ratio is
verified only for the {len(found)} FOUND records.

Encoding: (state index into `states`, reserved code 0=GEN 1=SC 2=ST,
pop2011 or 0, pop found).  Names/ids live in
data/constituencies.json, in the same order.
-/

namespace Parisiman

def constituencies : List (Nat × Nat × Nat × Bool) :=
  [
"""]
    P.append(",\n".join(f"    ({a}, {b}, {c}, {str(d).lower()})"
                         for a, b, c, d in pc_rows))
    P.append("\n  ]\n")
    if pcs:
        P.append(f"""
theorem constituencies_count : constituencies.length = {len(pcs)} := by decide
theorem constituencies_gen_count :
    (constituencies.filter (fun c => c.2.1 == 0)).length
    = {sum(1 for r in pc_rows if r[1] == 0)} := by decide
theorem constituencies_sc_count :
    (constituencies.filter (fun c => c.2.1 == 1)).length
    = {sum(1 for r in pc_rows if r[1] == 1)} := by decide
theorem constituencies_st_count :
    (constituencies.filter (fun c => c.2.1 == 2)).length
    = {sum(1 for r in pc_rows if r[1] == 2)} := by decide
theorem constituencies_pop_found_count :
    (constituencies.filter (fun c => c.2.2.2)).length = {len(found)} := by decide
""")
        for i, s in enumerate(states):
            P.append(f"""
theorem pc_counts_{slug(s['name'])} :
    (constituencies.filter (fun c => c.1 == {i})).length = {s['ls']} ∧
    (constituencies.filter (fun c => c.1 == {i} && c.2.1 == 1)).length
      = {s['sc']} ∧
    (constituencies.filter (fun c => c.1 == {i} && c.2.1 == 2)).length
      = {s['st']} := by decide
""")
        for j, (c, (si, code, pop, is_found)) in enumerate(zip(pcs, pc_rows)):
            s = states[si] if si < len(states) else None
            if is_found and s is not None:
                new_ceil = inc_ceil(s["ls"])
                ratio_milli = pop * new_ceil * 1000 // s["pop2011"]
                extra = (f" ∧\n    {pop} * {new_ceil} * 1000 / {s['pop2011']}"
                         f" = {ratio_milli}")
            else:
                extra = ""
            P.append(f"""
theorem pc_{j:03d} :
    constituencies[{j}]? = some ({si}, {code}, {pop}, {str(is_found).lower()}) ∧
    {si} < {len(states)} ∧ {code} ≤ 2{extra} := by decide
""")
    else:
        P.append("""
theorem constituencies_count : constituencies.length = 0 := by decide
""")
    P.append("\nend Parisiman\n")
    (ROOT / "Parisiman" / "Constituencies.lean").write_text("".join(P))

    # ---------------- Lean: Audit.lean + root ----------------
    audit_names = [
        "inc_bound", "inc_even", "thirdNearest_bound",
        "proportionNearest_bound", "scaledReserved_bound",
        "ceiling_full_forces_split", "share_deviation_bound",
        "rajasthan_integral_multiple_conflict",
        "scenario_ceil_total", "scenario_floor_total",
        "scenario_nearest_half_even_total", "gov816_total",
        "gov816_not_uniform_rule", "gov816_not_any_rounding",
        "ceiling850_breaches_states_ceiling",
        "integral_multiple_incompatible_ceil",
        "cf_largest_remainder_816_verified",
        "cf_dhondt_jefferson_816_verified",
        "constituencies_count",
    ]
    if alabama:
        audit_names.append("alabama_paradox_witness")
    audit = ("import Parisiman.Basic\nimport Parisiman.Checks\n"
             "import Parisiman.Counterfactual\n"
             "import Parisiman.Constituencies\n\n"
             "/-! Axiom audit: printed at build time.  Expected: only\n"
             "Lean's standard axioms (propext, Classical.choice,\n"
             "Quot.sound) or none; never sorryAx. -/\n\n"
             "namespace Parisiman\n\n"
             + "\n".join(f"#print axioms {n}" for n in audit_names)
             + "\n\nend Parisiman\n")
    (ROOT / "Parisiman" / "Audit.lean").write_text(audit)
    (ROOT / "Parisiman.lean").write_text(
        "import Parisiman.Basic\nimport Parisiman.Apportionment\n"
        "import Parisiman.Data\nimport Parisiman.Checks\n"
        "import Parisiman.Counterfactual\nimport Parisiman.Constituencies\n"
        "import Parisiman.Audit\n")

    # ---------------- status.json ----------------
    def thm(name, statement, premises):
        return {"name": f"Parisiman.{name}", "statement": statement,
                "premises": premises}

    P_LAW = ["P1 uniform +50% (Art.334A(1) proviso; Delimitation Act s.10)",
             "P2 rounding silent in Acts; rule is a parameter"]
    P_DATA = [f"P5 data snapshot {snapshot} ({states_source})"]
    theorems = [
        thm("inc_bound", "∀ rule n, |2·inc rule n − 3n| ≤ 1 (two-sided Nat form)",
            P_LAW),
        thm("inc_even", "∀ rule k, inc rule (2k) = 3k (even counts: no half-seat)",
            P_LAW),
        thm("inc_odd_floor_ceil",
            "odd counts are the half-seat cases: floor 3k+1, ceil 3k+2", P_LAW),
        thm("incHalfUp_eq_incCeil",
            "nearest-half-up = ceil for 3n/2 (only fraction is exactly 1/2)",
            P_LAW),
        thm("thirdNearest_bound",
            "∀ n, |3·thirdNearest n − n| ≤ 1 ('as nearly as may be' one-third)",
            ["P3 women one-third Arts.330A/332A"]),
        thm("thirdCeil_bound", "∀ n, n ≤ 3·thirdCeil n ≤ n+2",
            ["P3 women one-third Arts.330A/332A"]),
        thm("proportionNearest_bound",
            "Art.330(2)/332(3) proportion: |2·pop·reserved − 2·total·groupPop| ≤ pop",
            ["P4 SC/ST refixed by proportion on 2011 pop, no literal +50%"]),
        thm("scaledReserved_bound",
            "scaled reserved count within half a seat of share-preserving value",
            ["P4", "P6 current reserved share as proportion proxy"]),
        thm("ceiling_total", "states ≤ 815 ∧ uts ≤ 35 → total ≤ 850",
            ["P7 Art.81(1) ceiling 815+35"]),
        thm("ceiling_full_forces_split",
            "total = 850 within both sub-ceilings → exactly 815 + 35",
            ["P7 Art.81(1) ceiling 815+35"]),
        thm("share_deviation_bound",
            "per-unit share deviation ≤ (543 + now·|2T−1629|)/2 cross-multiplied",
            P_LAW),
        thm("rajasthan_integral_multiple_conflict",
            "Rajasthan: assembly 200→300, LS 25→38 (halves up), 300 not a multiple of 38",
            ["P8 Delimitation Act s.8 integral-multiple proviso", "P1", "P2"]),
        thm("exact_fifty_percent",
            f"3·{ls_total} = {3 * ls_total} = 2·{3 * ls_total // 2} + 1 (814.5)",
            P_DATA),
        thm("odd_ls_units", f"{len(odd_names)} half-seat units enumerated",
            P_DATA),
    ]
    for rule in rule_lean:
        sc = scenarios[rule]
        theorems.append(thm(
            f"scenario_{rule}_total",
            f"{rule}: total {sc['total']} = states {sc['states_total']} + "
            f"UTs {sc['uts_total']}; ceilings 850/815/35 respected",
            P_LAW + P_DATA))
        theorems.append(thm(
            f"scenario_{rule}_women",
            f"{rule}: women nearest {sc['women_total_nearest']}, ceil "
            f"{sc['women_total_ceil']}, floor {sc['women_total_floor']}",
            ["P3"] + P_DATA))
        theorems.append(thm(
            f"scenario_{rule}_assembly",
            f"{rule}: assembly total {sc['assembly_total_new']}, max "
            f"{sc['assembly_max_new']} ≤ 650 (Art.170(1))",
            ["P1", "P9 assembly ceiling Art.170(1) only"] + P_DATA))
        theorems.append(thm(
            f"integral_multiple_incompatible_{rule}",
            f"{rule}: units where s.8 integral-multiple proviso cannot "
            f"coexist with +50% rounding, enumerated",
            ["P8", "P1"] + P_DATA))
    theorems += [
        thm("gov816_total",
            f"government list total {g['total']} = {g['states_total']} + "
            f"{g['uts_total']}; ceilings respected",
            ["P10 government list REPORTED (law.json)"] + P_DATA),
        thm("gov816_not_uniform_rule",
            "no function of current seats alone yields the government list "
            "(Mizoram 1→2 vs ANI 1→1)",
            ["P10"] + P_DATA),
        thm("gov816_not_any_rounding",
            "DNHDD 2→2 in government list vs exact 3 under every rounding",
            ["P10"] + P_DATA),
        thm("prs824_is_halves_up", "PRS list = ceil rule applied per unit",
            ["P11 PRS 824 halves up (REPORTED analysis)"] + P_DATA),
        thm("ceiling850_breaches_states_ceiling",
            f"850 filled in today's proportions: states "
            f"{scenarios['ceiling850']['states_total']} > 815 (sub-ceiling breach)",
            ["P7"] + P_DATA),
        thm("ut_assembly_floors_ceil",
            "Delhi/Puducherry/J&K +50% elected assembly seats clear UT floors",
            ["P12 UT floors Delhi 70, Puducherry 30, J&K 114 incl. 24 PoK"]
            + P_DATA),
        thm("cf_largest_remainder_543_verified",
            "counterfactual LR 543 satisfies Hamilton conditions",
            ["COUNTERFACTUAL", "P13 2011 populations"] + P_DATA),
        thm("cf_largest_remainder_816_verified",
            "counterfactual LR 816 satisfies Hamilton conditions",
            ["COUNTERFACTUAL", "P13"] + P_DATA),
        thm("cf_largest_remainder_min1_816_verified",
            "counterfactual LR-min1 816 satisfies stated conditions",
            ["COUNTERFACTUAL", "P13"] + P_DATA),
        thm("cf_dhondt_jefferson_543_verified",
            "counterfactual D'Hondt/Jefferson 543 satisfies divisor conditions",
            ["COUNTERFACTUAL", "P13"] + P_DATA),
        thm("cf_dhondt_jefferson_816_verified",
            "counterfactual D'Hondt/Jefferson 816 satisfies divisor conditions",
            ["COUNTERFACTUAL", "P13"] + P_DATA),
        thm("constituencies_count",
            f"{len(pcs)} constituency records; reserved counts and per-state "
            f"counts verified; PC pop FOUND {len(found)}/{len(pcs)}",
            P_DATA + ["P14 PC pop coverage 10/543, rest NOT_FOUND, "
                      "nothing modelled"]),
    ]
    if alabama:
        theorems.append(thm(
            "alabama_paradox_witness",
            f"LR Alabama witness {alabama['house_from']}→"
            f"{alabama['house_to']}: "
            + ", ".join(f"{l['state']} {l['seats_from']}→{l['seats_to']}"
                        for l in alabama["losers"]),
            ["COUNTERFACTUAL", "P13"] + P_DATA))

    status = {
        "snapshot_date": snapshot,
        "toolchain": "leanprover/lean4:v4.36.0",
        "checked": False,
        "check_method": "lake build (kernel decide; no native_decide, "
                        "no Mathlib); run scripts/generate.py --check",
        "data_sources": {"states": states_source,
                         "government_list": gov_source,
                         "constituencies": "data/constituencies.json"
                         if pcs else "absent"},
        "premises": {
            "P1": "Uniform +50% each State/UT, LS and assemblies "
                  "(Art.334A(1) proviso; Delimitation Act s.10) — CONFIRMED primary",
            "P2": "Half-seat rounding silent in all three Acts; Commission "
                  "decides — rounding is a parameter, never derived",
            "P3": "Women one-third 'as nearly as may be' incl. SC/ST women "
                  "within SC/ST seats (Arts.330A/332A); 15 years from 106th "
                  "Amendment commencement (reported 16 Apr 2026 → c.2041); "
                  "rotation — timing not arithmetic, not formalised",
            "P4": "SC/ST refixed by Art.330(2)/332(3) proportion on 2011 "
                  "population applied to enlarged totals; NO literal +50%",
            "P5": f"Data snapshot {snapshot}: 36 units, LS {ls_total}, "
                  f"pop2011 {pop_total}",
            "P6": "Group (SC/ST) populations not in data contract: scaled "
                  "counts use current reserved share as the proportion "
                  "proxy; direct50 columns shown for comparison",
            "P7": "LS ceiling Art.81(1): 815 States + 35 UTs = 850",
            "P8": "Delimitation Act s.8 integral-multiple proviso; no "
                  "priority rule vs +50% (s.10 non-obstante is inference)",
            "P9": "Assembly ceiling 650 is Art.170(1) only; no UT-assembly "
                  "constitutional ceiling",
            "P10": "Government 816 list REPORTED (Law Minister 28 Nov 2026, "
                   "via law.json); not statutory, no consistent rule",
            "P11": "PRS 824 = halves up, modelling convention, not law",
            "P12": "UT assembly floors: Delhi 70, Puducherry 30 (+5 nominated "
                   "after readjustment), J&K 114 incl. 24 PoK vacant; "
                   "nominated-member denominator unspecified",
            "P13": "Census basis 'latest published at commencement' = 2011 "
                   "(never named in text); freeze 'until the year 2051'",
            "P14": f"PC-level pop2011 FOUND {len(found)}/{len(pcs)} "
                   "(single-PC territories); rest NOT_FOUND, nothing modelled",
        },
        "interpretation_flags": [
            "women = nearest integer ('as nearly as may be'); women_ceil / "
            "women_floor variants alongside (site convention is ceil)",
            "sc/st = proportion-scaled (Art.330(2) proxy, P6); "
            "sc_direct50/st_direct50 = rounding rule applied to reserved "
            "count directly, for comparison only",
            "gov816 assembly figures use ceil rule (government list is "
            "Lok Sabha only)",
            "ceiling850 is a bound-filling LR scaling, not a proposal; it "
            "breaches the 815 States sub-ceiling",
            "counterfactual apportionments are labelled counterfactual; "
            "pure population apportionment is not the Acts' scheme",
            "assembly seats are elected seats; nominated members excluded "
            "(denominator unspecified, P12)",
        ],
        "theorems": theorems,
        "scenarios": scenarios,
        "site_scenarios": {
            "today": {s["name"]: s["ls"] for s in states},
            "gov816": {s["name"]: v for s, v in zip(states, gov_list)},
            "prs824": {s["name"]: v for s, v in zip(states, prs_list)},
            "ceiling850": {s["name"]: v for s, v in
                           zip(states, scen_seats["ceiling850"])},
            "counterfactual": {
                s["name"]: a for s, a in
                zip(states, cf_allocs[("largest_remainder_min1", 816)])},
        },
        "counterfactual": counterfactual,
        "constituency_coverage": {
            "total": len(pcs),
            "pop_found": len(found),
            "pop_not_found": len(pcs) - len(found),
            "note": "PC-pop-to-norm ratio verified only for FOUND records; "
                    "reserved status + state norm arithmetic for all",
            "found_records": found,
        },
        "record_counts": {
            "states_verified": len(states),
            "constituencies_verified": len(pcs),
            "constituencies_pop_verified": len(found),
            "total": len(states) + len(pcs),
        },
        "odd_ls_units": odd_names,
        "odd_assembly_units": odd_asm,
        "exact_fifty_percent_total": ls_total * 3 / 2,
    }

    if check:
        env = dict(os.environ)
        env["PATH"] = str(Path.home() / ".elan" / "bin") + ":" + env["PATH"]
        proc = subprocess.run(["lake", "build"], cwd=ROOT, env=env,
                              capture_output=True, text=True)
        # lake is incremental and will not re-print #print axioms;
        # run the audit module directly against the built oleans.
        audit_proc = subprocess.run(
            ["lake", "env", "lean", "Parisiman/Audit.lean"],
            cwd=ROOT, env=env, capture_output=True, text=True)
        out = (proc.stdout + proc.stderr + audit_proc.stdout
               + audit_proc.stderr)
        axioms = {}
        for m in re.finditer(
                r"'(Parisiman\.[\w.]+)' (?:depends on axioms: \[([^\]]*)\]|"
                r"does not depend on any axioms)", out):
            axioms[m.group(1)] = ([a.strip() for a in m.group(2).split(",")]
                                  if m.group(2) else [])
        src = ""
        for f in list((ROOT / "Parisiman").glob("*.lean")) + [ROOT / "Parisiman.lean"]:
            src += f.read_text()
        sorry_free = not re.search(r"\b(sorry|admit)\b", src)
        status["checked"] = proc.returncode == 0 and sorry_free
        status["axiom_audit"] = {
            "build_exit_code": proc.returncode,
            "sorry_admit_free": sorry_free,
            "sorryAx_present": "sorryAx" in out,
            "theorems": axioms,
        }
        print(out[-4000:])
        if proc.returncode != 0:
            (ROOT / "status.json").write_text(json.dumps(status, indent=1))
            print("lake build FAILED", file=sys.stderr)
            sys.exit(1)

    (ROOT / "status.json").write_text(json.dumps(status, indent=1))
    print(f"generated: {len(states)} states, {len(pcs)} PCs "
          f"({len(found)} pop FOUND), scenarios "
          + ", ".join(f"{k}={v['total']}" for k, v in scenarios.items())
          + f"; checked={status['checked']}")

if __name__ == "__main__":
    main()
