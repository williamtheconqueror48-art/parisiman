# PARISIMAN — Lean formalisation

Lean 4.36 formalisation of the seat arithmetic under the Constitution
(107th Amendment) Act, 2026, the Delimitation Act, 2026 and the Union
Territories Laws (Amendment) Act, 2026 (enacted titles drop
"(Second)"). Commissioned 12 Dec 2026. Internal instrument; nothing
here is a legal opinion — legal premises are taken from
`../law/LAW.md` / `../law/law.json` and flagged as premises below.
Data from `../data/states.json` and `../data/constituencies.json`.

**What is proved vs read.** Proved: every number in `status.json`'s
scenarios/counterfactual, given the premises and the data snapshot,
by kernel-checked Lean theorems (`decide`; no `native_decide`, no
Mathlib, no `sorry`/`admit`). Read (not proved): the legal premises
themselves, the government 816 list and PRS 824 as reported data, and
the data contracts' provenance. If a premise or a data row is wrong,
the theorems still hold of the stated inputs — that separation is the
point.

## How to check

```sh
export PATH="$HOME/.elan/bin:$PATH"
cd formalisation
lake build                      # must pass clean; prints axiom audit
python3 scripts/generate.py --check   # regenerate from ../data + ../law, rebuild, bake audit into status.json
```

Toolchain pinned in `lean-toolchain` (`leanprover/lean4:v4.36.0`).
Axiom audit (`Parisiman/Audit.lean`, printed at build): the
`decide`-checked data theorems depend on **no axioms**; the general
lemmas depend only on Lean's standard `propext`, `Classical.choice`,
`Quot.sound`. No `sorryAx`, no conclusion-smuggling axioms.

## Layout

| File | Contents |
|---|---|
| `Parisiman/Basic.lean` | Hand-written: rounding rules, one-third, Art. 330(2) proportion, ceilings, share-deviation bound, integral-multiple witness, general bounds |
| `Parisiman/Apportionment.lean` | Hand-written checkers: largest-remainder (Hamilton), LR with 1-seat minimum, D'Hondt/Jefferson characterisations |
| `Parisiman/Data.lean` | Generated: 36 state/UT records, government list, PRS list, ceiling-850 list |
| `Parisiman/Checks.lean` | Generated: scenario totals/splits/ceilings, women, SC/ST, assemblies, share deviation, integral-multiple incompatibility lists, 36 per-state record theorems |
| `Parisiman/Counterfactual.lean` | Generated: counterfactual allocations + verification, Alabama witness |
| `Parisiman/Constituencies.lean` | Generated: 543 per-constituency record theorems + aggregate counts |
| `Parisiman/Districts.lean` | Generated: 640 per-district record theorems, per-state district reconciliation, 2001/growth accounting, district implied-seat milli totals per scenario, PC-derived unevenness, ESTIMATE range arithmetic |
| `Parisiman/Audit.lean` | Generated `#print axioms` list |
| `scripts/generate.py` | Re-runnable generator (contracts → Lean + `status.json`); embedded fallback schedule if contracts absent, flagged in `status.json` |
| `status.json` | Machine-readable results: theorems with premises, scenarios per rule with per-state values, counterfactual, coverage, record counts, axiom audit |

## Premises (legal; from `../law/LAW.md`, labels there)

- **P1** Uniform +50% in each State/UT, Lok Sabha and assemblies
  (Art. 334A(1) proviso; Delimitation Act s.10). CONFIRMED primary.
- **P2** **Rounding is silent** in all three Acts (full-text search).
  19 of 36 units have odd Lok Sabha seats → half-seats; exact +50% of
  543 is **814.5**. Rounding is an explicit parameter here; the
  Commission decides. Neither 816 nor 824 is statutory.
- **P3** Women: "as nearly as may be, one-third", including SC/ST
  women within SC/ST seats (Arts. 330A/332A, 239AA). 15 years runs
  from commencement of the 106th Amendment Act (reported 16 Apr 2026
  → expiry c. Apr 2041), rotation by the Commission. Timing/rotation
  are not arithmetic and are not formalised. Primary reading here is
  nearest integer; floor/ceil variants alongside (the site convention
  is ceil, "never below one-third" — both are in `status.json`).
- **P4** SC/ST: **no literal +50%**. Counts are refixed by the
  Art. 330(2)/332(3) proportion — reserved seats bear, as nearly as
  may be, the same proportion to the unit's total as the group's
  2011 population bears to the unit's population — applied to the
  enlarged totals. Formalised as `proportionNearest` with a proved
  half-seat bound.
- **P6 (data limit)** SC/ST group populations are not in the data
  contract, so per-state SC/ST numbers use the current reserved
  share as the proportion proxy (`scaledReserved` = nearest integer
  to `reservedNow × seatsNew / seatsNow`). `sc_direct50` columns
  (rounding rule applied to the reserved count itself) are shown
  only for comparison; they are not the statutory formula.
- **P7** Lok Sabha ceiling Art. 81(1): **815 States + 35 UTs = 850**
  — a ceiling, not a count.
- **P8** Delimitation Act s.8 integral-multiple proviso: Assembly
  seats must be an integral multiple of the State's Lok Sabha seats.
  No priority rule vs +50% (s.10's non-obstante clause is inference).
- **P9** Assembly ceiling **650 is Art. 170(1) only**; no
  constitutional ceiling for UT assemblies.
- **P10** Government **816** list (789 + 27) is REPORTED (Law
  Minister's 28 Nov 2026 list, via `law.json`), not statutory.
- **P11** PRS **824** = every half-seat rounded up; a modelling
  convention. Proved here to equal the ceil rule per unit.
- **P12** UT assembly floors: Delhi ≥ 70, Puducherry ≥ 30 elected
  (+5 nominated after readjustment), J&K ≥ 114 incl. 24 PoK vacant
  (90 elected now). Whether nominated members count in the +50% /
  one-third denominators is unspecified; assembly figures here are
  elected seats.
- **P13** Census basis is "latest published census figures available
  on the date of commencement" → 2011 (never named in the text);
  inter-state shares frozen "until the year 2051" (year trigger, not
  a census). Counterfactual population apportionment is therefore
  labelled counterfactual throughout.
- **P14 (coverage)** PC-level Census 2011 population is **FOUND for
  10 of 543** constituencies (single-PC territories, exact identity)
  and **NOT_FOUND for 533**; no published PC-level Census 2011 table
  exists in public ECI/Census sources and nothing is modelled.
  Per-constituency verification covers reserved status and state
  norm arithmetic for all 543; PC-population-to-norm ratios only for
  the 10 FOUND.
- **P15 (district model)** District implied seats and PC/AC derived
  populations rest on the district–constituency allocation model
  (EXACT/MODELLED/PARTIAL status per record) and district-sum
  denominators (Khammam basis); MODELLED rows are not exact
  identities. See the district section below.
- **P16 (ESTIMATE)** 2026/2029 district ranges are mechanical
  constant-vs-TFR-damped extrapolations; theorems verify endpoint
  arithmetic conditional on those inputs only.

## Headline results (all kernel-checked; per-state values in `status.json`)

Lok Sabha +50% by rounding rule (States + UTs; ceilings 815/35/850):

| Rule | Total | States | UTs | Ceilings |
|---|---|---|---|---|
| floor (halves down) | 805 | 780 | 25 | respected |
| ceil = nearest-half-up (PRS) | 824 | 792 | 32 | respected |
| nearest-half-even | 821 | 790 | 31 | respected |
| government list (REPORTED) | 816 | 789 | 27 | respected |
| ceiling filled in today's proportions (LR) | 850 | **819** | 31 | **States sub-ceiling 815 breached** |

- **Government list follows no consistent rule** — proved:
  Mizoram 1→2 but Andaman & Nicobar Islands 1→1, so no function of
  current seats alone produces it (`gov816_not_uniform_rule`);
  stronger, DNHDD 2→2 against an exact 3 under every rounding while
  Arunachal Pradesh 2→3 (`gov816_not_any_rounding`). It also rounds
  down MP/Odisha/Chhattisgarh/J&K half-seats and freezes
  ANI/Ladakh/Lakshadweep at 1 while raising other 1-seat units to 2.
  Note: the site's `lib/compute.js` `gov816` rule (halves up,
  single-seat units stay at 1) reproduces the 816 total but **not**
  the reported per-state list; `status.json:site_scenarios.gov816`
  carries the reported list.
- **Filling 850 breaches the States sub-ceiling** under proportional
  scaling (819 > 815, UTs 31 ≤ 35). Generally, any 850 house within
  both sub-ceilings must be exactly 815 + 35
  (`ceiling_full_forces_split`).
- **Share preservation:** max per-unit seat-share deviation vs today
  is 0.174 pp (floor), 0.170 pp (ceil), 0.118 pp (half-even),
  0.123 pp (government list, max at DNHDD). General bound proved in
  `share_deviation_bound`.
- **Women (one-third):** national totals — floor scenario
  262 nearest / 281 ceil; ceil scenario 281 / 281; half-even
  278 / 281; government 274 / 281. SC-women (nearest/ceil):
  42/48, 48/48, 45/48, 46/48 respectively; ST-women: 23/28, 28/28,
  28/28, 25/28. Per-state and assembly equivalents in `status.json`
  (assembly women: 2,058–2,065 nearest, 2,065 ceil, by rule).
- **SC/ST (proportion-scaled, P6 proxy):** floor SC 126 / ST 70;
  ceil 132 / 75; half-even 129 / 75; government 130 / 72
  (today 84 / 47). Direct-+50% comparison columns differ by up to
  6 seats nationally — the two formulas are not interchangeable.
- **Assemblies +50%:** total 6,181 (floor) / 6,188 (ceil) / 6,183
  (half-even) from 4,123 elected; largest assembly (UP) 604–605,
  within the Art. 170(1) ceiling of 650 under every rule. UT floors
  cleared (Delhi 105 ≥ 70, Puducherry 45 ≥ 30, J&K 135 elected,
  159 incl. PoK vacant ≥ 114).
- **Integral-multiple conflict (s.8 vs +50%):** Rajasthan witness
  proved (300 is not a multiple of 38). Enumerated: 13 units
  incompatible under floor, 15 under ceil, 15 under half-even —
  i.e. no assembly total within rounding of +50% is a multiple of
  the new Lok Sabha seats (`integral_multiple_incompatible_*`).
- **Population per seat (2011):** national 2,229,936 today →
  1,504,168 (floor) / 1,469,484 (ceil) / 1,474,854 (half-even) /
  1,483,891 (government). Per-state now/new, club/split factor
  (`new/now`), and norm population per new seat in `status.json`;
  per-state floor-division values kernel-checked in the record
  theorems.
- **Counterfactual (labelled; not the Acts):** pure 2011-population
  apportionment at 543 and 816 by largest remainder, LR with 1-seat
  minimum, and D'Hondt/Jefferson, each allocation verified against
  its method's characterising conditions. E.g. LR-816: UP 135
  (today 80), Kerala 23 (20), Tamil Nadu 49 (39); D'Hondt-816 gives
  0 seats to 8 small units (no minimum). **Alabama paradox witness
  proved:** under LR on 2011 populations, enlarging the house
  544 → 545 costs Mizoram its seat (1 → 0). No population-paradox
  claim is made (not proved).
- **Per-record verification:** 36/36 state records, 543/543
  constituency records (reserved status, per-state PC/SC/ST counts
  reconciled to `states.json`), 10/543 PC populations with
  ratio-to-norm verified. Record counts in `status.json`.

## District + growth layer (12 Dec 2026 extension)

`Parisiman/Districts.lean` (generated from `../data/districts/*.csv`
inside `scripts/generate.py`; district detail stays in those CSVs,
`status.json` carries only headline theorems, counts and
`district_coverage`):

- **640 Census-2011 districts**, one record theorem each (`dist_NNN`):
  stored record, state-index/status bounds, implied LS seats today +
  gov816 and assembly today + ceil as **milli-floors**
  `⌊pop·seats·1000 / district-sum state pop⌋`. Exact implied seats
  are rationals summing to each scenario total (today 543, gov816,
  prs824, floor805, halfeven821, ceiling850, counterfactual 816;
  assembly 4,123 / 6,188 ceil / 6,181 floor / 6,183 half-even);
  milli sums are proved within 640 milli-seats under the exact
  totals. Districts do not own seats — this is population-share
  arithmetic.
- **Reconciliation:** per-state district counts/population sums
  (36 units) to 1,210,854,977; 593 Census-2001 districts by
  2001 state (35 units) to 1,028,737,436; growth units 558
  comparable + 28 NON-COMPARABLE = 586, unit sums recovering both
  census totals. **Khammam basis (P15):** denominators are
  district-sum populations — AP 49,386,799 / Telangana 35,193,978,
  ±190,304 vs the state layer, proved as `khammam_basis`.
- **Status accounting (P15):** district mapping EXACT 335 /
  MODELLED 283 / PARTIAL 22; PC derived populations EXACT 57 /
  MODELLED 486 (superseding the P14 coverage limit for derived
  populations). Unevenness (PC max 3,721,985 MODELLED / min 64,473
  EXACT, ratio milli-floor 57,729; national norm floor 2,229,935
  people/seat; state-norm ratio milli-floor 42,528) is conditional
  on the MODELLED derived inputs, encoded rounded to whole persons.
- **Projections (P16, ESTIMATE):** national range endpoints are sums
  of district endpoints — 2026: 1,496,225,349–1,563,407,214;
  2029: 1,562,670,782–1,647,935,530 — with growth-factor
  milli-floors vs 2011 and a conditional low ≤ high theorem.
  Endpoint arithmetic only; no estimate is census fact.
- Encoding: single 640-record list of a `DistrictRecord` structure
  (Lean core has no `DecidableEq` for 8-tuples). Chunked lists
  (8×80) were measured and gave no build gain; the cost is
  per-theorem `decide` elaboration, so the simple encoding stands.
  `pop2001Unit` is the comparable unit's 2001 population, shared by
  split children — never summed over districts.

## Limits

- Legal premises are read, not proved; commencement dates, the 816
  list and PRS figures are REPORTED (see `../law/LAW.md` labels).
- SC/ST per-state numbers rest on the P6 share proxy until group
  populations enter the data contract; the statutory formula itself
  (`proportionNearest`) is formalised and bounded.
- PC-level population ratios exist only for the 10 FOUND records
  (P14). Clubbing arithmetic for other PCs is state-norm arithmetic,
  not PC-population arithmetic.
- Women's reservation timing (15 years from 106th commencement),
  rotation, Presidential-election vote values (Arts. 54–55), and
  boundary-drawing are not formalised.
- Tie-breaking in counterfactuals: remainder desc, population desc,
  name asc; allocations are verified against the methods'
  characterising conditions, which admit ties in principle.
