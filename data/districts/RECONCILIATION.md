# District reconciliation — Census 2011 (640 districts, 2011 boundaries)

Lead/mirror source: https://www.census2011.co.in/district.php (unofficial mirror, NOT censusindia.gov.in). Raw HTML + fetch log (URL, date, HTTP status, sha256) in `raw/` (`raw/fetch-log.csv`).

Official comparator: final PCA state totals in `../census2011-state-population.csv` (identical copy at `~/workspace/delimitation-lean/data/census2011-state-population.csv`).

Method: paginated national district list (22 pages) + 35 per-state district-list pages + one detail page per district (persons/males/females). Persons cross-checked list-vs-detail for every district. No figure adjusted; every delta itemised below. Persons also cross-checked against the 35 per-state district-list pages (640 rows, 0 mismatches). 2001 layer, boundary mapping and growth: see GROWTH.md.

District rows: **640**

| State/UT (2011) | Districts | District sum (persons) | Official PCA total | Delta | Males delta | Females delta |
|---|---:|---:|---:|---:|---:|---:|
| JAMMU & KASHMIR | 22 | 12,541,302 | 12,541,302 | 0 | 0 | 0 |
| HIMACHAL PRADESH | 12 | 6,864,602 | 6,864,602 | 0 | 0 | 0 |
| PUNJAB | 20 | 27,743,338 | 27,743,338 | 0 | 0 | 0 |
| CHANDIGARH | 1 | 1,055,450 | 1,055,450 | 0 | 0 | 0 |
| UTTARAKHAND | 13 | 10,086,292 | 10,086,292 | 0 | 0 | 0 |
| HARYANA | 21 | 25,351,462 | 25,351,462 | 0 | 0 | 0 |
| NCT OF DELHI | 9 | 16,787,941 | 16,787,941 | 0 | 0 | 0 |
| RAJASTHAN | 33 | 68,548,437 | 68,548,437 | 0 | 0 | 0 |
| UTTAR PRADESH | 71 | 199,812,341 | 199,812,341 | 0 | 0 | 0 |
| BIHAR | 38 | 104,099,452 | 104,099,452 | 0 | 0 | 0 |
| SIKKIM | 4 | 610,577 | 610,577 | 0 | 0 | 0 |
| ARUNACHAL PRADESH | 16 | 1,383,727 | 1,383,727 | 0 | 0 | 0 |
| NAGALAND | 11 | 1,978,502 | 1,978,502 | 0 | 0 | 0 |
| MANIPUR | 9 | 2,855,794 | 2,855,794 | 0 | 0 | 0 |
| MIZORAM | 8 | 1,097,206 | 1,097,206 | 0 | 0 | 0 |
| TRIPURA | 4 | 3,673,917 | 3,673,917 | 0 | 0 | 0 |
| MEGHALAYA | 7 | 2,966,889 | 2,966,889 | 0 | 0 | 0 |
| ASSAM | 27 | 31,205,576 | 31,205,576 | 0 | 0 | 0 |
| WEST BENGAL | 19 | 91,276,115 | 91,276,115 | 0 | 0 | 0 |
| JHARKHAND | 24 | 32,988,134 | 32,988,134 | 0 | 0 | 0 |
| ODISHA | 30 | 41,974,218 | 41,974,218 | 0 | 0 | 0 |
| CHHATTISGARH | 18 | 25,545,198 | 25,545,198 | 0 | 0 | 0 |
| MADHYA PRADESH | 50 | 72,626,809 | 72,626,809 | 0 | 0 | 0 |
| GUJARAT | 26 | 60,439,692 | 60,439,692 | 0 | 0 | 0 |
| DAMAN & DIU | 2 | 243,247 | 243,247 | 0 | 0 | 0 |
| DADRA & NAGAR HAVELI | 1 | 343,709 | 343,709 | 0 | 0 | 0 |
| MAHARASHTRA | 35 | 112,374,333 | 112,374,333 | 0 | 0 | 0 |
| ANDHRA PRADESH | 23 | 84,580,777 | 84,580,777 | 0 | 0 | 0 |
| KARNATAKA | 30 | 61,095,297 | 61,095,297 | 0 | 0 | 0 |
| GOA | 2 | 1,458,545 | 1,458,545 | 0 | 0 | 0 |
| LAKSHADWEEP | 1 | 64,473 | 64,473 | 0 | 0 | 0 |
| KERALA | 14 | 33,406,061 | 33,406,061 | 0 | 0 | 0 |
| TAMIL NADU | 32 | 72,147,030 | 72,147,030 | 0 | 0 | 0 |
| PUDUCHERRY | 4 | 1,247,953 | 1,247,953 | 0 | 0 | 0 |
| ANDAMAN & NICOBAR ISLANDS | 3 | 380,581 | 380,581 | 0 | 0 | 0 |
| **INDIA** | **640** | **1,210,854,977** | **1,210,854,977** | **0** | | |

National district sum: **1,210,854,977** vs official **1,210,854,977** (delta 0).

## Mismatches

None. Every state's district sum (persons, males, females) equals its official final PCA total exactly; list-page and detail-page persons agree for all districts; males+females=persons for all districts.


## Current assignment layer

- Telangana: 10 of 23 undivided Andhra Pradesh (2011) districts — Adilabad, Hyderabad, Karimnagar, Khammam, Mahbubnagar, Medak, Nalgonda, Nizamabad, Rangareddy, Warangal.
- Ladakh: Leh and Kargil (2011 Jammu & Kashmir); remaining 20 districts stay Jammu and Kashmir.
- Dadra and Nagar Haveli and Daman and Diu: Daman, Diu and Dadra & Nagar Haveli districts merged-UT assignment.
- All other districts: current state/UT = 2011 state/UT (Odisha spelling; Delhi shown as Delhi (NCT)).
- Districts created after 2011 are NOT separate rows; the 2011 district is the unit throughout.

## Sources

- Mirror (lead, unofficial): https://www.census2011.co.in/district.php and per-state / per-district pages under it; raw copies + sha256 in `raw/`.
- Official final PCA state totals: `../census2011-state-population.csv` (state persons/males/females; national 1,210,854,977).
