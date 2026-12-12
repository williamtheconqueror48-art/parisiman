# PARISIMAN — data layer

Retrieved/built: **2026-12-12**. Public lawful sources only; no paywall, login or
CAPTCHA bypass. No invented figures: every number below is either copied from a
cited source or is exact arithmetic on cited numbers (shown).

## Files

| File | Contents | SHA-256 |
|---|---|---|
| `census2011-state-population.csv` | Census 2011 final PCA, 35 rows (2011 boundaries), copied from `~/workspace/delimitation-lean/data/` | `9b0d4bda69d76d9f32833ed6f327fe349652a00310868d29f175b2710a5e886f` |
| `states.json` / `states.csv` | 36 current states/UTs (28 + 8): pop2011, Lok Sabha seats, SC/ST LS seats, assembly seats | json `8af64ef38d8e8b076861fc6f56b032107fbad6e9cdf37baff69eb406674d92e2` · csv `56d91af2b63b773660591eaa573dd9468075d5e4c3c3bb8c2bdb1a7cd8a72a96` |
| `constituencies.json` / `constituencies.csv` | All 543 current parliamentary constituencies: stable slug `id` (`<state>--<pc>`), name, state, PC no. in state, reserved GEN/SC/ST, pop2011 + `pop_status` | json `3aa2e36a7f540c44b6053da97cdb7cf325174d9719f05d574d85688c0b35f83c` · csv `ec34517ff062336aee7865d1f9a2ef6ff6005341c2d414b16d7e06e4124a8de9` |
| `pc.geojson` | 543 PC polygons (simplified for web, 1,292,343 bytes), properties `id`/`name`/`state`/`reserved` | `fe51dcb058dbdf794e2558d1092bbe70168ee3eb9eceacb408814dc93b9b2ced` |
| `states.geojson` | 36 state/UT polygons dissolved from `pc.geojson` (513,706 bytes) | `af793856892cb11234997f6d51d58bf9db2ea28118054df29682b8ee2847c956` |

(Other files in this directory belong to other PARISIMAN workers.)

## Sources

1. **Census 2011 state populations** — Lok Sabha Unstarred Question 653
   annexure (15.07.2014), final PCA:
   https://sansad.in/getFile/Annexture_New/lsq16/2/au653.htm?source=loksabhadocs
   35 rows sum exactly to **1,210,854,977**.
2. **Lok Sabha seats + SC/ST by state** — ECI, *Atlas: Lok Sabha Elections
   2024*, p.33 "Category wise Constituencies (PC WISE)":
   https://www.eci.gov.in/EBooks/atlas-2024/files/basic-html/page33.html
   Cross-checked against the per-state constituency roster (source 4):
   per-state totals and SC/ST counts agree for all 36 units.
3. **Assembly seats** — ECI, "Terms of the Houses":
   https://www.eci.gov.in/term-of-the-houses (total 4,123 elected seats;
   the page's "543+2 / 545" Lok Sabha line is stale re the abolished
   Anglo-Indian nomination and was not used).
4. **Constituency roster (names, reservation, order)** — "List of
   constituencies of the Lok Sabha" (CC BY-SA 4.0), retrieved via the
   Wikipedia API 2026-12-12:
   https://en.wikipedia.org/wiki/List_of_constituencies_of_the_Lok_Sabha
   Reflects Assam 2023 delimitation (Silchar SC, Karimganj GEN; Diphu,
   Kaziranga, Darrang-Udalguri, Sonitpur, Guwahati, Nagaon) and J&K 2022
   (Anantnag-Rajouri). Assam final order: ECI/CEO Assam,
   https://ceoassam.nic.in/Final_Order_and_Notification.pdf
5. **Geometry** — "india-pc-2024" community 2024-reference edition from
   yashveeeeeeer/india-geodata (release `electoral-boundaries-2026-11`):
   https://github.com/yashveeeeeeer/india-geodata/releases/download/electoral-boundaries-2026-11/india-pc-2024.geojson
   Upstream SHA-256 `489ecc1c5cc38521da4f872675a240ffbca164f219345a3f3c1ad20854035831`
   (7,803,519 bytes), matching the publisher's edition index:
   https://raw.githubusercontent.com/yashveeeeeeer/india-geodata/main/docs/electoral/editions.json
   **Licence: DataMeet CC BY-SA 2.5 India base + Unlicense supplements**
   (Assam 2023 / J&K 2022 / Ladakh updates by Shijith P. K.) — i.e.
   **share-alike applies to `pc.geojson` and the dissolved
   `states.geojson`**; attribute DataMeet community / Arun Ganesh /
   Shijith P. K. and license derivatives alike. Base dataset:
   https://github.com/datameet/maps/tree/master/parliamentary-constituencies
   Community geometry, **not a certified boundary survey**; the upstream
   author warns of image-georeferencing error in the supplements. Two
   display-only features ("Rest of J&K", "Rest of Ladakh",
   `is_constituency=false`) were excluded, leaving exactly 543.

## Post-2011 splits applied to Census 2011 (exact arithmetic)

- **Andhra Pradesh / Telangana:** undivided AP 84,580,777 =
  residual AP **49,577,103** + Telangana **35,003,674** (the split as
  commonly published from Census 2011; Telangana figure:
  https://en.wikipedia.org/wiki/Demographics_of_Telangana , sourced there
  to the Telangana Socio-Economic Outlook).
  *Caveat:* this pair excludes the 327 Khammam villages transferred to AP
  by the AP Reorganisation (Amendment) Act 2014; on strict 2014
  boundaries the 10-district Telangana total is 35,193,978 and residual AP
  49,386,799. The 49,577,103 / 35,003,674 pair is used here because it is
  the published Census-2011 split and reconciles to the undivided total;
  flag it wherever the instrument displays state populations.
- **Jammu and Kashmir / Ladakh:** 2011 J&K 12,541,302 − Ladakh **274,289**
  (Leh district 133,487 + Kargil district 140,802, Census 2011 district
  PCA via https://citypopulation.de/en/india/ladakh/admin/ , source ORGI)
  = J&K UT **12,267,013**. (Some secondary tables print 12,267,032 /
  Ladakh 274,000 rounded; the district-sum figures above are exact.)
- **Dadra and Nagar Haveli and Daman and Diu** (merged UT, 2020):
  343,709 + 243,247 = **586,956**. (Some secondary tables print 585,764;
  that does not match the Census annexure and was not used.)

## Reconciliation checks (all verified in the build)

- States: 36 rows (28 states + 8 UTs); Σ pop2011 = **1,210,854,977**;
  Σ Lok Sabha seats = **543** (GEN 412 + SC 84 + ST 47);
  Σ assembly seats = **4,123** (31 assemblies; 5 UTs have none).
- Constituencies: **543** records; GEN 412 / SC 84 / ST 47; per-state
  counts and SC/ST counts match `states.json` for every state/UT.
  Nagaland, Sikkim and both Arunachal seats are GEN (not ST-reserved);
  Dadra and Nagar Haveli and Lakshadweep are the two UT ST seats.
- Geometry: **543** features; `id` join to `constituencies.json` is
  complete and bijective (joined on state + PC number in state; 24
  upstream name spellings/renames differ, e.g. Gauhati→Guwahati,
  Pondicherry→Puducherry, "Diphu (ex Autonomous District)").
  All 543 polygons valid and non-empty after simplification
  (Shapely `simplify(0.01°, preserve_topology)`, coordinates rounded to
  5 dp). Bounding box 68.099–97.412°E, 6.763–35.747°N.
  `states.geojson`: 36 dissolved features, all valid.
- Assembly notes: J&K 90 elected (+5 nominated; 24 PoJK seats
  reserved/vacant); Delhi 70 (Art. 239AA); Puducherry 30 elected
  (+3 nominated = 33); Sikkim 32 including the Sangha seat.

## Constituency population coverage — honest limit

**pop2011 FOUND for 10/543; NOT_FOUND for 533/543.**

No published PC-level Census 2011 population table was located in the
public ECI/Census sources searched (ECI statistical reports publish
electors, not Census population; the 2008 delimitation orders publish
Census **2001** populations; Census PCA is published at
state/district/sub-district/village level, not PC level). Rather than
model or apportion figures, `pop2011` is filled only where it is exact
by identity — the 10 single-PC territories where the constituency is the
whole state/UT (or former UT): Andaman and Nicobar Islands 380,581;
Chandigarh 1,055,450; Dadra and Nagar Haveli 343,709; Daman and Diu
243,247; Ladakh 274,289; Lakshadweep 64,473; Mizoram 1,097,206;
Nagaland 1,978,502; Puducherry 1,247,953; Sikkim 610,577. Every other
record carries `pop_status: NOT_FOUND` with `pop2011: null`. A future
pass could derive PC populations by aggregating village/town PCA over
PC boundaries, but that would be a modelled derivation requiring its own
provenance label — it is **not** in this dataset.

## Other limits

- Manipur pop2011 (2,855,794) is the full Census total; delimitation-era
  tables sometimes use 2,570,390 excluding certain subdivisions. The
  Census total is used so the national sum reconciles.
- Geometry is a community display map (2024 reference), simplified to
  ~0.01°; adequate for zoom/click choropleths, not for area measurement
  or legal boundary claims. Official political maps remain the Survey
  of India / ECI orders.
- Constituency names follow current (2024-election) usage; spelling
  variants in other sources are noted in the join log above.

## District + growth layer (`districts/`, built 2026-12-12)

640 Census-2011 districts (2011 boundaries; districts created after 2011
are not separate rows), their 2001–2011 growth on comparable boundaries,
implied seat weight under every scenario, derived constituency
populations, and ESTIMATE 2026/2029 population brackets. Full method,
reconciliation and limits: `districts/RECONCILIATION.md`,
`districts/GROWTH.md`, `districts/MAPPING.md`,
`districts/COMPUTATION.md`, `districts/UNEVENNESS.md`; reproducible via
`districts/compute_districts.py` (exact rational arithmetic; floats only
for display rounding and projection extrapolation). The site ingests this
layer inside `scripts/ingest.mjs`, emitting lean
`public/data/districts.json` (640) and `public/data/pc-derived.json`
(543), fetched client-side; only headline counts enter
`data/summary.json`, and district bulk never enters the build-imported
formalisation status. Source URLs are stripped at ingest; provenance is
here and in the layer docs.

| File | Contents | SHA-256 |
|---|---|---|
| `districts/district-seats.csv` / `.json` | 640 districts: pop2011, implied Lok Sabha seats today + 6 scenarios, implied Assembly today + 3 (+50% ceil/floor/half-even; null `NO_ASSEMBLY_UT` for 10 districts), increases | csv `4722255fac1f57380d5dd0899c5b1b97c0f514c46c9fed44465fa23784b2321e` · json `520c841f5b359484660e30fcf9d99e391350682b762d9c63959d2302d77a2b5a` |
| `districts/district-projections.csv` | 640 districts: 2001/2011 comparable-unit populations, decadal growth %, ESTIMATE 2026/2029 low/high, method/flags | `c1126dba844dc8c05462a4e17f3a0aa34ed5521b8af033e5aff6d0bf50e3330b` |
| `districts/district-constituency-map.csv` | 640 districts: PCs fed, ACs fed count, mapping status EXACT 335 / MODELLED 283 / PARTIAL 22, allocation method | `6c0c546eca5c6c7879ea5c76958407e264fe063f34d889b87c2818ed94147209` |
| `districts/pc-derived-full.csv` | 543 PCs: derived pop2011 (EXACT 57 / MODELLED 486), ESTIMATE 2026/2029 ranges, people-per-seat per scenario | `6060db609ea73e864add9a7436558ed26ee455a6f0d9f3db0f2ed89fcb91625c` |
| `districts/ac-derived.csv` | 4,123 ACs (4,122 territorial + Sangha non-territorial): derived pop2011, ESTIMATE ranges, people-per-seat | `848df5d3d31375abe7389afe500845a6fa345a50b325e589cfcb91431514a529` |
| `districts/unevenness.json` | Frozen-543 people-per-seat distributions (state-norm, PC-derived, ESTIMATE 2026), national ESTIMATE totals | `4d796b9d5452008f311ca82ae25aac525481d716e856606c8f63ed363bf9a558` |
| `districts/districts-2011.csv` | 640 district persons/males/females, 2011 boundaries, current state/UT assignment | `f5a5c0d0a86872248aac5b3067c678afb2b46dd7c707ae63417d007cef3967fe` |
| `districts/district-growth-2001-2011.csv` | 586 comparable units: 2001→2011 growth on recast boundaries | `fc3a61b34b1fd3881442073423de701daab5cb30c27a8c0064e8b6650819a0b9` |

Sources (detail and raw copies with fetch logs in `districts/raw/`,
`raw-2001/`, `raw-projection/`):

1. **District populations 2011** — census2011.co.in district pages
   (unofficial mirror, not censusindia.gov.in), cross-checked
   list-vs-detail for every district and reconciled exactly to the
   official final PCA state totals above: every state delta zero,
   national 1,210,854,977. No figure adjusted.
2. **District populations 2001** — MOSPI *Statistical Abstract 2006*,
   Tables 1.1–1.2, Census 2001 final figures (source line: Registrar
   General of India); national final total 1,028,737,436. Mirror recast
   column cross-checked (Nagaland rotation and one sex-split typo
   itemised in `GROWTH.md`).
3. **Constituency mapping** — assembly-constituency composition tables
   (which ACs sit in which PC/district) allocated by AC-count share,
   cross-checked by polygon overlay of DataMeet Census-2011 district
   polygons (640 + 1 PoJK "Data Not Available", excluded;
   https://github.com/datameet/maps/tree/master/Districts/Census_2011,
   CC BY 2.5 India) against `pc.geojson`. The district polygons were
   used for the cross-check and are not retained in this repository, so
   the site shows no district choropleth rather than an unprovenanced
   one.
4. **Fertility damping** — SRS total fertility rates, average 2009–11 vs
   2019–21, per state (parent-state factor for Telangana/Ladakh/
   Uttarakhand; India factor 0.800000 where no SRS row), in
   `districts/projection-inputs-tfr.csv`.
5. **Estimate comparators** — Government of India Technical Group
   projection (July 2020): 1,425,908,000 on 1 Mar 2026; UN World
   Population Prospects 2024 medium variant: 1,476,625,576 on 1 Jul
   2026, 1,513,423,731 on 1 Jul 2029. The mechanical ESTIMATE bracket
   (2026: 1,496,225,350–1,563,407,206; 2029:
   1,562,670,786–1,647,935,540) overshoots both; that is stated on the
   site wherever the bracket appears. It is a bracket around district
   shares, not a national forecast, and models no migration.

Basis notes that must travel with the numbers: implied seats use the
district-sum population denominator, so district implied seats sum
exactly to state seats in every scenario (asserted in
`compute_districts.py`); for Andhra Pradesh/Telangana that basis differs
from `states.csv` by ±190,304 (the 327 Khammam villages transferred in
2014 sit inside whole-district Khammam). Derived PC populations sum
exactly to 1,210,854,977 (rational equality; rounded rows may differ by
a few hundred). This layer supersedes the "pop2011 NOT_FOUND for
533/543" display limit above with labelled derivation — 57 EXACT, 486
MODELLED — never as published counts; every projected figure is
labelled ESTIMATE and inherits mapping status plus projection
uncertainty.
