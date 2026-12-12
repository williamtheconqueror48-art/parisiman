# PARISIMAN district computation — formulas, bases, reconciliation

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
  605 (ceil) / 604 (floor) /
  604 (half-even) — all ≤ 650.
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
| Andhra Pradesh (13 districts) | 49,386,799 | 49,577,103 | -190,304 |
| Telangana (10 districts) | 35,193,978 | 35,003,674 | +190,304 |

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
unaffected: both bases sum to 1,210,854,977.

### Exact reconciliation (asserted in the script)

| Scenario | District implied sum (exact rational) | Expected |
|---|---:|---:|
| today | 543 | 543 |
| gov816 | 816 | 816 |
| prs824 | 824 | 824 |
| floor805 | 805 | 805 |
| halfeven821 | 821 | 821 |
| ceiling850 | 850 | 850 |
| counterfactual | 816 | 816 |
| asm_today | 4123 | 4,123 |
| asm_ceil | 6188 | 6,188 |
| asm_floor | 6181 | 6,181 |
| asm_halfeven | 6183 | 6,183 |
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
to any share is 6.15e-06 (PC) / 2.78e-06 (AC).
This changes no share at the precision the mapping layer can support, and
it makes the reconciliation exact:

- PC derived populations (543) sum to exactly **1,210,854,977**
  (rational equality). Status inherited from the mapping layer:
  EXACT 57, MODELLED 486 (`pc-derived-full.csv`;
  `pc-population-derived.csv` updated in place).
- AC derived populations (4,122 territorial ACs) sum to exactly
  **1,208,493,228** = national 1,210,854,977 minus
  2,361,749 in the five no-assembly UTs. Sikkim's Sangha AC is
  non-territorial: population null, status marked, never allocated a
  share of Sikkim. AC status: EXACT only where one AC is a whole district,
  PARTIAL where a contributing district is PARTIAL, MODELLED otherwise
  ({'MODELLED': 3961, 'PARTIAL': 149, 'EXACT': 12, 'NON-TERRITORIAL (no district allocation)': 1}).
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

National totals (ESTIMATE): 2026 low 1,496,225,350 /
high 1,563,407,206; 2029 low 1,562,670,786 /
high 1,647,935,540. Sanity check against published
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
2,229,936 people per LS seat; state norms run from
64,473 (Lakshadweep) to 2,741,937
(Rajasthan), ratio 42.53;
PC derived populations run from 64,473
(Lakshadweep, EXACT)
to 3,721,985 (Rae Bareli,
MODELLED), ratio 57.73.
