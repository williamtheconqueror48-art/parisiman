# District growth 2001–2011 — comparable boundaries

## 2001 layer and reconciliation

Source (official): MOSPI *Statistical Abstract 2006*, Table 1.1 (states) and Table 1.2 (districts), Census 2001 **final** figures, source line "Office of Registrar General of India, Ministry of Home Affairs". Raw PDF + fetch log (URL, date, HTTP status, sha256) in `raw-2001/`. Provisional 2001 total was 1,027,015,247; final is **1,028,737,436** — the figure used here, verified in Table 1.1/1.2.

Cross-check (mirror): census2011.co.in district detail pages carry a 2001 column (2001 population recast to 2011 district boundaries). Summed over all 640 districts it equals 1,028,737,436 exactly, after correcting one mirror bug: for all 11 Nagaland districts the 2001 columns are rotated (Actual Population = males, Male = females, Female = persons; verified district-by-district against MOSPI). One further mirror typo: Gulbarga/Yadgir 2001 sex split off by ±100 (persons unaffected). No other M+F≠P in the recast layer.

| State/UT (2001) | Districts | District sum | Official total | Delta P | Delta M | Delta F |
|---|---:|---:|---:|---:|---:|---:|
| ANDHRA PRADESH | 23 | 76,210,007 | 76,210,007 | 0 | 0 | 0 |
| ARUNACHAL PRADESH | 13 | 1,097,968 | 1,097,968 | 0 | 0 | 0 |
| ASSAM | 23 | 26,655,528 | 26,655,528 | 0 | 0 | 0 |
| BIHAR | 37 | 82,998,509 | 82,998,509 | 0 | 0 | 0 |
| CHHATTISGARH | 16 | 20,833,803 | 20,833,803 | 0 | 0 | 0 |
| GOA | 2 | 1,347,668 | 1,347,668 | 0 | 0 | 0 |
| GUJARAT | 25 | 50,671,017 | 50,671,017 | 0 | 0 | 0 |
| HARYANA | 19 | 21,144,564 | 21,144,564 | 0 | 0 | 0 |
| HIMACHAL PRADESH | 12 | 6,077,900 | 6,077,900 | 0 | 0 | 0 |
| JAMMU & KASHMIR | 14 | 10,143,700 | 10,143,700 | 0 | 0 | 0 |
| JHARKHAND | 18 | 26,945,829 | 26,945,829 | 0 | 0 | 0 |
| KARNATAKA | 27 | 52,850,562 | 52,850,562 | 0 | 0 | 0 |
| KERALA | 14 | 31,841,374 | 31,841,374 | 0 | 0 | 0 |
| MADHYA PRADESH | 45 | 60,348,023 | 60,348,023 | 0 | 0 | 0 |
| MAHARASHTRA | 35 | 96,878,627 | 96,878,627 | 0 | 0 | 0 |
| MANIPUR | 9 | 2,293,896 | 2,293,896 | 0 | 0 | 0 |
| MEGHALAYA | 7 | 2,318,822 | 2,318,822 | 0 | 0 | 0 |
| MIZORAM | 8 | 888,573 | 888,573 | 0 | 0 | 0 |
| NAGALAND | 8 | 1,990,036 | 1,990,036 | 0 | 0 | 0 |
| ORISSA | 30 | 36,804,660 | 36,804,660 | 0 | 0 | 0 |
| PUNJAB | 17 | 24,358,999 | 24,358,999 | 0 | 0 | 0 |
| RAJASTHAN | 32 | 56,507,188 | 56,507,188 | 0 | 0 | 0 |
| SIKKIM | 4 | 540,851 | 540,851 | 0 | 0 | 0 |
| TAMIL NADU | 30 | 62,405,679 | 62,405,679 | 0 | 0 | 0 |
| TRIPURA | 4 | 3,199,203 | 3,199,203 | 0 | 0 | 0 |
| UTTAR PRADESH | 70 | 166,197,921 | 166,197,921 | 0 | 0 | 0 |
| UTTARANCHAL | 13 | 8,489,349 | 8,489,349 | 0 | 0 | 0 |
| WEST BENGAL | 18 | 80,176,197 | 80,176,197 | 0 | 0 | 0 |
| A and N ISLANDS | 2 | 356,152 | 356,152 | 0 | 0 | 0 |
| CHANDIGARH | 1 | 900,635 | 900,635 | 0 | 0 | 0 |
| DADRA and NAGAR HAVELI | 1 | 220,490 | 220,490 | 0 | 0 | 0 |
| DAMAN and DIU | 2 | 158,204 | 158,204 | 0 | 0 | 0 |
| DELHI | 9 | 13,850,507 | 13,850,507 | 0 | 0 | 0 |
| LAKSHADWEEP | 1 | 60,650 | 60,650 | 0 | 0 | 0 |
| PONDICHERRY | 4 | 974,345 | 974,345 | 0 | 0 | 0 |
| **INDIA** | **593** | **1,028,737,436** | **1,028,737,436** | **0** | **0** | **0** |

Every 2001 state reconciles exactly (persons, males, females). Manipur/Senapati footnote (MOSPI Table 1.1): 2001 figures include estimated population and exclude households of Mao-Maram, Paomata and Purul sub-divisions of Senapati, whose 2001 results were cancelled; 2011 includes them — Senapati growth is therefore flagged NON-COMPARABLE and not computed.

## Boundary mapping 2001 → 2011

593 districts (2001) → 640 districts (2011), mapped into **586 comparable units** (`district-growth-2001-2011.csv`, `boundary-changes.csv`): 485 unchanged, 44 renamed/spelling, 38 split (single-parent), 5 split-multi-parent, and 27 units additionally boundary-adjusted (inter-district transfers, detected because the mirror 2001-recast sum for the unit differs from its official 2001 population; deltas cancel within each state). 2011 child districts are aggregated back to 2001 parent boundaries; multi-parent creations (Baksa, Mewat, Mohali/SAS Nagar, Pratapgarh, Tiruppur) aggregate all parents into one unit.

### Splits (2011 districts ← 2001 district)

| State (2011) | 2001 district(s) | 2011 district(s) | Type | Note |
|---|---|---|---|---|
| WEST BENGAL | Medinipur | Paschim Medinipur; Purba Medinipur | split | Medinipur split 2002 |
| KARNATAKA | Bangalore Rural | Bangalore Rural; Ramanagara | split | Ramanagara created 2007 |
| KARNATAKA | Gulbarga | Gulbarga; Yadgir | split | Yadgir created 2009 |
| KARNATAKA | Kolar | Kolar; Chikkaballapura | split | Chikkaballapura created 2007 |
| GUJARAT | Surat | Surat; Tapi | split | Tapi created 2007 |
| RAJASTHAN | Chittaurgarh; Banswara; Udaipur | Chittaurgarh; Banswara; Udaipur; Pratapgarh | split-multi-parent | Pratapgarh 2008 from Chittorgarh/Banswara/Udaipur (multi-parent) |
| UTTAR PRADESH | Etah | Etah; Kanshiram Nagar | split | Kanshiram Nagar (now Kasganj) created 2008 |
| BIHAR | Jehanabad | Jehanabad; Arwal | split | Arwal created 2001 (after Census) |
| TAMIL NADU | Coimbatore; Erode | Coimbatore; Erode; Tiruppur | split-multi-parent | Tiruppur 2009 from Coimbatore/Erode (multi-parent) |
| TAMIL NADU | Dharmapuri | Dharmapuri; Krishnagiri | split | Krishnagiri created 2004 |
| CHHATTISGARH | Bastar | Bastar; Narayanpur | split+boundary-adjusted | Narayanpur created 2007 |
| CHHATTISGARH | Dantewada | Dantewada; Bijapur | split+boundary-adjusted | Bijapur created 2007 |
| PUNJAB | Amritsar | Amritsar; Tarn Taran | split | Tarn Taran created 2006 |
| PUNJAB | Rupnagar; Patiala | Rupnagar; Patiala; Mohali | split-multi-parent+boundary-adjusted | Mohali (SAS Nagar) 2006 from Rupnagar/Patiala (multi-parent) |
| PUNJAB | Sangrur | Sangrur; Barnala | split | Barnala created 2006 |
| MADHYA PRADESH | East Nimar | East Nimar; Burhanpur | split | Burhanpur created 2003 |
| MADHYA PRADESH | Guna | Guna; Ashoknagar | split | Ashoknagar created 2003 |
| MADHYA PRADESH | Jhabua | Jhabua; Alirajpur | split | Alirajpur created 2008 |
| MADHYA PRADESH | Shahdol | Shahdol; Anuppur | split | Anuppur created 2003 |
| MADHYA PRADESH | Sidhi | Sidhi; Singrauli | split | Singrauli created 2008 |
| JHARKHAND | Dumka | Dumka; Jamtara | split | Jamtara created 2001 (after Census) |
| JHARKHAND | Gumla | Gumla; Simdega | split | Simdega created 2001 (after Census) |
| JHARKHAND | Hazaribag | Hazaribagh; Ramgarh | split+boundary-adjusted | Ramgarh created 2007; Hazaribag spelling |
| JHARKHAND | Palamu | Palamu; Latehar | split | Latehar created 2001 (after Census) |
| JHARKHAND | Pashchimi Singhbhum | Pashchimi Singhbhum; Saraikela Kharsawan | split | Saraikela Kharsawan created 2001 (after Census) |
| JHARKHAND | Ranchi | Ranchi; Khunti | split+boundary-adjusted | Khunti created 2007 |
| ASSAM | Bongaigaon | Bongaigaon; Chirang | split+boundary-adjusted | Chirang created 2004 |
| ASSAM | Darrang | Darrang; Udalguri | split+boundary-adjusted | Udalguri created 2004 |
| ASSAM | Kamrup; Barpeta; Nalbari | Kamrup; Kamrup Metropolitan; Baksa; Barpeta; Nalbari | split-multi-parent+boundary-adjusted | Kamrup Metropolitan 2003; Baksa 2004 from Barpeta/Nalbari/Kamrup (multi-parent) |
| HARYANA | Gurgaon; Faridabad | Gurgaon; Faridabad; Mewat; Palwal | split-multi-parent | Mewat 2005 from Gurgaon/Faridabad (multi-parent); Palwal 2008 from Faridabad |
| JAMMU & KASHMIR | Anantnag | Anantnag; Kulgam | split | Kulgam created 2007 |
| JAMMU & KASHMIR | Baramula | Baramula; Bandipora | split+boundary-adjusted | Bandipora created 2007 |
| JAMMU & KASHMIR | Doda | Doda; Ramban; Kishtwar | split+boundary-adjusted | Ramban and Kishtwar created 2007 |
| JAMMU & KASHMIR | Jammu | Jammu; Samba | split+boundary-adjusted | Samba created 2007 |
| JAMMU & KASHMIR | Pulwama | Pulwama; Shupiyan | split | Shupiyan (Shopian) created 2007 |
| JAMMU & KASHMIR | Srinagar | Srinagar; Ganderbal | split+boundary-adjusted | Ganderbal created 2007 |
| JAMMU & KASHMIR | Udhampur | Udhampur; Reasi | split+boundary-adjusted | Reasi created 2007 |
| NAGALAND | Kohima | Kohima; Peren | split | Peren created 2004 |
| NAGALAND | Tuensang | Tuensang; Kiphire; Longleng | split | Longleng 2004; Kiphire 2004 |
| ANDAMAN & NICOBAR ISLANDS | Andamans | South Andaman; North and Middle Andaman | split | Andamans split 2006 |
| ARUNACHAL PRADESH | Dibang Valley | Dibang Valley; Lower Dibang Valley | split | Lower Dibang Valley created 2001 (after Census) |
| ARUNACHAL PRADESH | Lohit | Lohit; Anjaw | split | Anjaw created 2004 |
| ARUNACHAL PRADESH | Lower Subansiri | Lower Subansiri; Kurung Kumey | split | Kurung Kumey created 2001 (after Census) |

### Non-comparable units (growth NOT computed on official-2001 basis)

558 of 586 units are comparable (recast delta = 0); decadal growth is computed for those. The 28 below are flagged `NON-COMPARABLE-flagged`, `decadal_growth_pct` left blank. A separately labelled `growth_pct_2011_boundaries_recast` (2001 recast to 2011 boundaries, mirror) is given for 27 of them; blank for Senapati. National growth 2001–2011: 17.7030% (1,028,737,436 → 1,210,854,977).

| State | Unit (2001) | Pop 2001 | Pop 2011 | Recast delta | Type |
|---|---|---:|---:|---:|---|
| CHHATTISGARH | Bastar | 1,306,673 | 1,553,019 | +8,731 | split+boundary-adjusted |
| CHHATTISGARH | Dantewada | 719,487 | 788,868 | -8,731 | split+boundary-adjusted |
| PUNJAB | Fatehgarh Sahib | 538,041 | 600,163 | +429 | unchanged+boundary-adjusted |
| PUNJAB | Gurdaspur | 2,104,011 | 2,298,323 | -556 | unchanged+boundary-adjusted |
| PUNJAB | Hoshiarpur | 1,480,736 | 1,586,625 | +556 | unchanged+boundary-adjusted |
| PUNJAB | Jalandhar | 1,962,700 | 2,193,590 | +61 | unchanged+boundary-adjusted |
| PUNJAB | Moga | 894,854 | 995,746 | -61 | unchanged+boundary-adjusted |
| PUNJAB | Rupnagar + Patiala | 2,961,042 | 3,574,941 | -429 | split-multi-parent+boundary-adjusted |
| MADHYA PRADESH | Barwani | 1,081,441 | 1,385,881 | +4,925 | unchanged+boundary-adjusted |
| MADHYA PRADESH | Datia | 628,240 | 786,754 | +35,919 | unchanged+boundary-adjusted |
| MADHYA PRADESH | Shivpuri | 1,441,950 | 1,726,050 | -35,919 | unchanged+boundary-adjusted |
| MADHYA PRADESH | West Nimar | 1,529,562 | 1,873,046 | -4,925 | unchanged+boundary-adjusted |
| JHARKHAND | Hazaribag | 2,277,475 | 2,683,938 | -367 | split+boundary-adjusted |
| JHARKHAND | Ranchi | 2,785,064 | 3,446,138 | +367 | split+boundary-adjusted |
| ASSAM | Bongaigaon | 904,835 | 1,220,966 | +140,891 | split+boundary-adjusted |
| ASSAM | Darrang | 1,504,320 | 1,760,168 | +14,284 | split+boundary-adjusted |
| ASSAM | Dhubri | 1,637,344 | 1,949,258 | -70,948 | unchanged+boundary-adjusted |
| ASSAM | Kamrup + Barpeta + Nalbari | 5,318,349 | 6,186,816 | -5,318 | split-multi-parent+boundary-adjusted |
| ASSAM | Kokrajhar | 905,764 | 887,142 | -62,521 | unchanged+boundary-adjusted |
| ASSAM | Sonitpur | 1,681,513 | 1,924,110 | -16,388 | unchanged+boundary-adjusted |
| JAMMU & KASHMIR | Badgam | 629,309 | 753,745 | -22,128 | unchanged+boundary-adjusted |
| JAMMU & KASHMIR | Baramula | 1,169,780 | 1,400,271 | -21,002 | split+boundary-adjusted |
| JAMMU & KASHMIR | Doda | 691,929 | 924,345 | +34,114 | split+boundary-adjusted |
| JAMMU & KASHMIR | Jammu | 1,588,772 | 1,848,856 | +40,844 | split+boundary-adjusted |
| JAMMU & KASHMIR | Kathua | 550,084 | 616,435 | -38,629 | unchanged+boundary-adjusted |
| JAMMU & KASHMIR | Srinagar | 1,202,447 | 1,534,275 | +43,130 | split+boundary-adjusted |
| JAMMU & KASHMIR | Udhampur | 743,509 | 869,652 | -36,329 | split+boundary-adjusted |
| MANIPUR | Senapati | 283,621 | 479,148 | +0 | unchanged |

Transfer pairs/groups (deltas cancel within state): Chhattisgarh Bastar/Dantewada ±8,731; Punjab ±429/±556/±61; Madhya Pradesh Barwani/West Nimar ±4,925, Datia/Shivpuri ±35,919; Jharkhand Hazaribag/Ranchi ±367; Assam six units (BTC-era adjustments among Bongaigaon/Chirang, Dhubri, Kokrajhar, Darrang/Udalguri, Sonitpur, Kamrup group); Jammu & Kashmir seven units (2007 reorganisation moved tehsils across old district lines). Creation years in split notes are from general administrative history, not separately sourced per district; the mapping itself is validated arithmetically by the recast deltas.

## Projection inputs (damped-growth scenario)

`projection-inputs-tfr.csv` (India + 36 states/UTs): NFHS-5 (2019–21) TFR by state/UT from MoHFW Rajya Sabha Unstarred Question 248 answer, 5 Dec 2023, Annexure A (sansad.in; India 2.0, Bihar 3.0, Meghalaya 2.9, Uttar Pradesh 2.4, Sikkim 1.1); and SRS Statistical Report 2021 (Registrar General, censusindia.gov.in) Statement 24 TFR 2021 total/rural/urban and Statement 25 average TFR 2009–11 vs 2019–21 with % change, for bigger states/UTs only (population ≥10 million; India 2.5 → 2.0, −20.0%). SRS Statement 25 note: Andhra Pradesh, Jammu & Kashmir and Uttar Pradesh include Telangana, Ladakh and Uttarakhand respectively (those rows blank for Statement 25; Statement 24 gives Telangana and Uttarakhand separately). Raw PDFs + fetch log in `raw-projection/`. No district-level fertility series was readily available from official sources; state TFR is the finest official layer fetched.

## Files

- `districts-2001.csv` — 593 districts, official final 2001 (MOSPI/RGI).
- `district-growth-2001-2011.csv` — 586 comparable units with growth + flags.
- `boundary-changes.csv` — full 2001→2011 mapping with type per unit.
- `projection-inputs-tfr.csv` — NFHS-5 + SRS 2021 TFR by state.
- `raw-2001/`, `raw-projection/` — raw PDFs + fetch logs with sha256.
