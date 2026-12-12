# PARISIMAN — परिसीमन

**The delimitation, made checkable.** India's 2026 delimitation laws — the
Constitution (107th Amendment) Act, the Delimitation Act, 2026, and the Union
Territories Laws (Amendment) Act, 2026 — formalised in Lean 4, with all 543
present parliamentary constituencies mapped as real boundary polygons.

![PARISIMAN live — 543 constituencies, 543 → 816, every formula checked](docs/screenshot.png)

*Live: https://parisiman.vercel.app · Repository:
https://github.com/williamtheconqueror48-art/parisiman · Desktop and mobile
screenshots also live in `docs/`.*

## The point

Exact fifty per cent of 543 is **814.5**. The government reports **816**; PRS,
rounding every half-seat up, gets **824**; the constitutional ceiling is
**850** (815 + 35). The three Acts state **no rounding rule at all** — no
"round", no "fraction" — and the government's 816 list follows no consistent
rule (some halves down, four UTs frozen, other single-seat units doubled).
PARISIMAN computes every scenario, formalises every formula in Lean, and
shows the ambiguity prominently instead of smoothing it over. It also carries
the section 8 integral-multiple proviso, which is arithmetically incompatible
with a uniform +50% in both Houses for many States (Rajasthan: Assembly
200 → 300, Lok Sabha 25 → 38, and 300 is not a multiple of 38), with no
priority rule stated in the Acts.

## Run it

```sh
npm install
npm run ingest   # bake public/data/*.json from data/, law/, formalisation/
npm run dev      # local development
npm run build    # production build (fully static export into out/)
```

No database: the data changes only when ingestion is re-run against a new
snapshot. The map is SVG paths generated at ingestion from `data/pc.geojson`
with an equirectangular projection fitted in `scripts/ingest.mjs` — no map
tiles, no third-party map library; pan/zoom is implemented directly on the
SVG viewBox.

## Check the Lean

```sh
cd formalisation
lake build       # kernel-checks every proved theorem
```

`formalisation/status.json` records theorems, per-rule scenario numbers, the
counterfactual apportionment, and record counts; the site labels proved vs
pending from that file and never claims a proof the kernel has not checked.

## Data

- `data/states.json` — 36 States/UTs: 2011 population, Lok Sabha seats,
  SC/ST reserved seats, Assembly seats (reconciled: 543 seats, SC 84, ST 47,
  population 1,210,854,977).
- `data/constituencies.json` — all 543 constituencies. Constituency-level
  2011 population is established for only **10 of 543** (single-constituency
  territories); the other 533 are `NOT_FOUND` and shown as **NOT
  ESTABLISHED**. People-per-seat figures are exact state norms.
- `data/pc.geojson` — 543 constituency polygons. Geometry: DataMeet
  community / Arun Ganesh / Shijith P. K. via india-geodata, **CC BY-SA 2.5
  India** base with Unlicense supplements; share-alike applies to the
  geometry. Community geometry, not a certified boundary survey.
- `law/law.json`, `law/LAW.md` — provisions read from the three Gazette
  texts, with claim-strength labels (CONFIRMED primary vs REPORTED), the
  reported government 816 and PRS 824 per-state tables, and the ambiguity
  list. The government/PRS tables are ingested as reported, never derived
  by a rule invented here.
- Andhra Pradesh / Telangana populations use the published Census-2011
  split, excluding the 327 Khammam villages transferred in 2014 — footnoted
  on the site.

## Limits

Future constituency boundaries are the Delimitation Commission's to draw;
this instrument formalises arithmetic constraints, never invented lines.
SC/ST counts use today's reserved share as the proportion where SC/ST
population shares are absent from the ingested data; the Acts refix by 2011
population proportion ("as nearly as may be", Arts. 330(2)/332(3)). Women's
one-third is likewise "as nearly as may be" (Arts. 330A/332A), fifteen years
from the 106th Amendment's commencement (reported 16 April 2026, expiring
c. April 2041 unless extended); 2029 operation is envisaged, not statutory.
State shares are frozen until the year 2051. Snapshot 2026-12-12.

## Licence

Code and site text: MIT. Constituency geometry: CC BY-SA 2.5 India
(share-alike), as above.
