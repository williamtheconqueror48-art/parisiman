# Unevenness of the frozen 543 — people per seat

Computed by `compute_districts.py`; full numbers in `unevenness.json`.
Three bases: (i) state norm 2011, (ii) PC-derived population 2011
(EXACT 57 / MODELLED 486 — modelled values are AC-count-share
allocations, see MAPPING.md), (iii) ESTIMATE 2026 range. AC headline
stats at the end. Deciles are linear-interpolation quantiles (type 7).

National norm 2011: **2,229,936** people per Lok Sabha seat
(1,210,854,977 / 543).

## (i) State-norm basis, 2011 (36 units)

State district-sum pop2011 / today's LS seats. AP/Telangana on the
district-sum basis (Khammam delta, see COMPUTATION.md); all other units
identical on either basis.

- Range: 64,473 (Lakshadweep) to
  2,741,937 (Rajasthan) — max/min ratio
  **42.53**.
- Seat-weighted (each norm repeated per seat, n=543): median
  2,324,604, deciles p10–p90:
  1,849,924 | 1,998,772 | 2,134,103 | 2,181,975 | 2,324,604 | 2,341,132 | 2,497,654 | 2,497,654 | 2,602,486.
- Unweighted median 1,988,637; the gap
  between the two medians is the small-state effect: many units, few seats.

## (ii) PC-derived basis, 2011 (543 PCs)

- Range: 64,473 (Lakshadweep,
  Lakshadweep, EXACT)
  to 3,721,985 (Rae Bareli,
  Uttar Pradesh, MODELLED)
  — max/min ratio **57.73**.
- Median 2,261,637; deciles p10–p90: 1,746,379 | 1,899,681 | 2,065,715 | 2,160,918 | 2,261,637 | 2,361,975 | 2,471,503 | 2,569,650 | 2,722,356.
- Deviation from national norm: most populous PC
  +66.9%, least
  -97.1%;
  178
  PCs >10% above norm, 143
  >10% below; 32
  >25% above, 42
  >25% below.
- Most populous: Rae Bareli (Uttar Pradesh, MODELLED) 3,721,985; Thiruvallur (Tamil Nadu, MODELLED) 3,317,968; North West Delhi (Delhi, MODELLED) 3,284,910; Dhubri (Assam, MODELLED) 3,264,158; West Delhi (Delhi, MODELLED) 3,227,354
- Least populous: Lakshadweep (Lakshadweep, EXACT) 64,473; Daman and Diu (Dadra and Nagar Haveli and Daman and Diu, EXACT) 243,247; Ladakh (Ladakh, EXACT) 274,289; Dadra and Nagar Haveli (Dadra and Nagar Haveli and Daman and Diu, EXACT) 343,709; Andaman and Nicobar Islands (Andaman and Nicobar Islands, EXACT) 380,581
- By status: EXACT PCs (n=57) median
  2,243,306, range
  64,473–3,108,367;
  MODELLED (n=486) median 2,265,842,
  range 613,927–3,721,985.
  The extremes are small-UT EXACT PCs at the bottom; the top is modelled
  and should be read with the AC-count-share caveat.

## (iii) Estimated 2026 basis — ESTIMATE

Shares × district estimate ranges; range basis, not a point.

- Low-basis distribution: median 2,726,086,
  range 69,411–4,898,588,
  max/min 70.57.
- High-basis distribution: median 2,833,861,
  range 70,664–5,150,138,
  max/min 72.88.
- Most populous (high end): Gurgaon
  (Haryana,
  MODELLED)
  5,150,138; least (low end):
  Lakshadweep (Lakshadweep,
  EXACT)
  69,411.
- National people-per-seat ESTIMATE 2026: under frozen 543,
  2,755,479–2,879,203;
  under gov816, 1,833,609–1,915,940.
  Under the frozen 543 the estimated norm is about 24–29% above the
  2011 norm (2,229,936); under gov816 it falls about 14–18%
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
2011 range 8,004
(Anini,
Arunachal Pradesh) to
1,135,186
(Rae Bareli,
Uttar Pradesh), max/min ratio
141.83, median
302,795. ESTIMATE 2026 medians:
low 354,310,
high 366,544.
AC derived values are modelled allocations in almost every case
({'MODELLED': 3961, 'PARTIAL': 149, 'EXACT': 12, 'NON-TERRITORIAL (no district allocation)': 1}); read extremes as
allocation artefacts first, demography second.
