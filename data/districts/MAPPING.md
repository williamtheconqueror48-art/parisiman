# PARISIMAN district–constituency mapping

Built 2026-12-12. Public lawful sources only, accessed 2026-12-12. No invented
composition: every AC→PC and AC→district link below comes from a cited table;
every modelled number is labelled modelled.

## Outputs

| File | Contents |
|---|---|
| `district-constituency-map.csv` | 640 rows, one per Census-2011 district: `district, state_2011, current_state_ut, pcs_fed, acs_fed_count, mapping_status, allocation_method, notes` |
| `pc-district-shares.csv` | 1,084 district→PC allocation shares: `pc, pc_id, pc_state, district, state_2011, current_state_ut, share_of_district, ac_weight, district_ac_weight_total, share_area_overlay, district_status, method, share_basis`. Shares sum to 1 per district. |
| `district-ac-shares.csv` | 4,197 district→AC allocation shares (same share basis; 630 districts — the 10 no-assembly UT districts have no ACs). |
| `ac-composition.csv` | 4,123 ACs: state, AC no./name, district as listed, PC (+`pc_id` joining `../constituencies.csv`), 2011 parent district(s), resolve method, source page + revision id. |
| `pc-population-derived.csv` | 543 PCs with derived-population **status and method**, population column blank (see below), plus empty `estimate_2026_low/high`, `estimate_2029_low/high` columns labelled ESTIMATE for the downstream growth layer. |

**District populations were not yet present** (`districts-2011.csv`, sibling
worker) when this layer was built, so per the commission the allocation is
delivered as explicit shares instead of derived populations. Applying them is
mechanical: `allocated = share_of_district × district population`, summed by
PC/AC. The shares are **vintage-agnostic** — the same shares apply to 2001,
2011, or projected (2026/2029) district populations. Projected allocations
inherit both the mapping status below **and** projection uncertainty; they
must be labelled ESTIMATE, never EXACT, even where the mapping status is
EXACT (an exact share of an estimated district population is still an
estimate).

## Coverage accounting (all verified in the build)

- **ACs: 4,123 / 4,123.** Per-state counts match `../states.csv`
  `assembly_seats` exactly for all 31 assemblies (28 states + Delhi 70 +
  J&K 90 + Puducherry 30). 4,122 territorial ACs are attributed to a 2011
  district; 1 (Sikkim's Sangha, non-territorial) is not, by design.
- **PCs: 543 / 543** receive at least one district share. 537 PCs appear in
  the AC tables; the other 6 are the no-assembly UT PCs (Andaman and Nicobar
  Islands, Chandigarh, Dadra and Nagar Haveli, Daman and Diu, Ladakh,
  Lakshadweep), mapped by territory identity.
- **Districts: 640 / 640** Census-2011 districts mapped. 630 via AC
  attribution, 10 by territory identity (Andaman & Nicobar 3, Chandigarh 1,
  Dadra & Nagar Haveli 1, Daman 1, Diu 1, Lakshadweep 1, Leh 1, Kargil 1).
  Shares sum to 1.000 per district (rounding ≤1e-5).

## Status tally

Districts: **EXACT 335 · MODELLED 283 · PARTIAL 22** (= 640).

PCs (derived-population status, once populations are applied):
**EXACT 57 · MODELLED 486** (= 543). A PC is EXACT only if every contributing
district is EXACT *and* no district shows an overlay-only feed into it
(≥5% of that district's area) that the AC table does not allocate. This
upgrades the previous limit (PC 2011 population NOT ESTABLISHED for 533/543):
57 PCs become exactly derivable from district populations, 486 become
modelled derivations with a stated method — none is presented as exact.

## Method

1. **AC composition backbone.** For each of the 31 assemblies, the current
   constituency table (AC no., name, district, Lok Sabha constituency) was
   taken from the Wikipedia list page (revision ids in the table below;
   CC BY-SA 4.0). These tables reflect the 2008 delimitation as amended:
   Assam 2023 (126 ACs, 14 PCs), J&K 2022 (90 ACs, 5 PCs × 18 ACs), AP/
   Telangana split (175 + 119). PC names were canonicalised to
   `../constituencies.csv` (20 spelling/rename aliases, e.g. Surguja→Sarguja,
   Ayodhya→Faizabad, Narmadapuram→Hoshangabad; one source error corrected:
   Delhi Okhla AC's PC cell repeats its district, corrected to East Delhi).
   Cross-check: every PC name resolved; per-state AC counts exact (above).
2. **District genealogy.** The district column's vintage varies by state page
   (some 2011-era, most current). Each listed district was resolved to its
   Census-2011 parent district(s): identity where the name is a 2011
   district; otherwise the 2011→2024 district genealogy in
   `District_Timeseries_1951-2024.csv` (640 distinct 2011 districts, 762 in
   2024); otherwise a hand-checked alias/parent table (122 tokens: Census
   spellings such as Ahmadabad/Panch Mahals/Punch, renames such as
   Karimganj→Sribhumi, and post-2024 districts such as AP's Markapuram/
   Polavaram, Arunachal's Bichom/Keyi Panyor, Gujarat's Vav-Tharad,
   Rajasthan's 2023 districts). 65 ACs resolve to more than one 2011 parent
   (multi-parent current districts, e.g. Morbi, Telangana's multi-district
   ACs); their weight is split equally among parents — a stated model, and
   the main source of small spurious shares.
3. **Allocation.** A district's population is allocated to PCs (and ACs) in
   proportion to attributed AC weight ("AC-count share"). Rationale: ACs
   within a state were population-equalised at delimitation (2001 census;
   2011 for J&K), so AC count is a far better population proxy than area.
   `share_area_overlay` is carried alongside as an uncertainty bound, not
   used for allocation.
4. **Polygon-overlay cross-check.** Census-2011 district polygons (DataMeet)
   were intersected with `../pc.geojson` (543 PCs); area share per PC per
   district was compared with the AC-derived set. 470 of 629 AC-attributed
   districts agree exactly at a 2% area threshold. Disagreements drive the
   EXACT/PARTIAL rules below and are flagged in `notes`.

### Status definitions (honesty rules actually applied)

- **EXACT** — district lies wholly within one PC, established by one of:
  (i) territory identity (single-PC state/UT: Mizoram, Nagaland, Sikkim,
  Puducherry, Andaman & Nicobar, Chandigarh, Ladakh, Lakshadweep; plus
  Dadra & Nagar Haveli and Daman/Diu feeding their own PCs);
  (ii) J&K: all the district's ACs in one PC, the 2022 order having kept
  every AC within its district boundary;
  (iii) AC table single-PC **and** overlay confirms (≥85% of district area
  in that PC, no other PC ≥6%).
- **MODELLED** — district splits across PCs (or single-PC without overlay
  confirmation); allocation by AC-count share as above.
- **PARTIAL** — composition data incomplete, reason in `notes`:
  13 districts where the overlay shows a PC feed ≥10% of district area that
  the AC table's principal-district attribution misses (Krishna→Eluru,
  West Godavari→Rajahmundry, Narayanpur→Kanker, Godda→Rajmahal,
  Gumla→Khunti, Kodarma→Hazaribagh, Gwalior→Bhind, Jabalpur→Khajuraho,
  Sangrur→Patiala, Pratapgarh (Rajasthan)→Banswara, Hyderabad→Chevella,
  Rae Bareli→Amethi, Shrawasti→Kaiserganj — shares do **not** allocate
  population to the overlay-only PC), and all 9 Delhi districts (source
  district column approximate; overlay geometry defective for Delhi; ACs
  31–37 corrected to South West Delhi district per the District Election
  Officer, South West). PARTIAL districts' shares are still delivered, as
  modelled shares with the gap named — never as exact.

Known geometry defects excluded from the PARTIAL rule (AC composition
retained, conflict noted where material): J&K and Assam supplement
georeferencing spill, Puducherry enclaves, Delhi district polygons, Manipur
Inner/Outer polygons (Imphal West), North 24 Parganas/Jaynagar overlap.

## J&K, Ladakh, Delhi, Puducherry, UTs without legislatures

- **Basis used: current delimitation** — J&K 90 elected ACs / 5 PCs (2022
  order, 2011-census based; 43 Jammu + 47 Kashmir; 24 PoJK seats vacant and
  excluded; nominated seats excluded), because PARISIMAN's PC/AC frame is
  the current 543 / 4,123. The frozen pre-2019 basis (87 ACs incl. 4 Ladakh,
  6 PCs) is **not** used; mixing it with current PCs would break the
  543/4,123 accounting.
- **Ladakh:** Leh + Kargil (2011 districts of erstwhile J&K) → Ladakh PC,
  EXACT, 0 ACs, no legislature.
- **Delhi** 70 ACs and **Puducherry** 30 elected ACs (+3 nominated, excluded)
  included. Puducherry's 4 districts (incl. Mahe, Yanam, Karaikal enclaves)
  are EXACT by single-PC identity.
- **UTs without legislatures** (marked in `notes`): Andaman and Nicobar
  Islands, Chandigarh, Dadra and Nagar Haveli and Daman and Diu, Ladakh,
  Lakshadweep — 10 districts, 6 PCs, all EXACT, `acs_fed_count = 0`.

## Sources (accessed 2026-12-12)

1. AC composition tables — Wikipedia, "List of constituencies of the …
   Legislative Assembly", 31 pages, CC BY-SA 4.0, via the MediaWiki API
   (`https://en.wikipedia.org/w/api.php?action=parse&prop=text|revid`).
   Page titles and revision ids are recorded per AC in `ac-composition.csv`;
   summary table below. Lead source, cross-checked on counts (above) and
   against the overlay; the underlying law is the Delimitation of
   Parliamentary and Assembly Constituencies Order, 2008 (ECI,
   https://old.eci.gov.in/files/file/3931-delimitation-of-parliamentary-assembly-constituencies-order-2008/),
   as amended for Assam (ECI Order No. 2, 11 Aug 2023, O.N. 33(E)) and
   J&K (Delimitation Commission final order, 5 May 2022; ECI press note
   ECI/PN/41/2022, https://old.eci.gov.in/files/file/14156-delimitation-commission-finalises-the-delimitation-order-today/
   — source of the AC-within-district rule and 18 ACs per PC).
2. District genealogy — `District_Timeseries_1951-2024.csv`,
   https://raw.githubusercontent.com/yashveeeeeeer/india-geodata/main/data/census/historical/District_Timeseries_1951-2024.csv
   (india-geodata; underlying India State and District Evolution Database,
   Jolad, Singh & Kalra, CC BY 4.0, https://doi.org/10.7910/DVN/D1AGUR).
3. 2011 district frame + polygons — DataMeet Census-2011 districts
   (640 districts + 1 "Data Not Available" PoJK polygon, excluded),
   https://github.com/datameet/maps/tree/master/Districts/Census_2011
   (CC BY 2.5 India). PC polygons: `../pc.geojson` (see `../README.md` for
   provenance/licence; community geometry, not a certified survey).
4. Hand-checked parents for post-2024/renamed districts — e.g. AP
   Markapuram (from Prakasam) and Polavaram (from Alluri Sitharama Raju,
   i.e. 2011 East Godavari), eff. 31 Dec 2025; Bichom (West + East Kameng)
   and Keyi Panyor (Lower Subansiri), 2024; Karimganj renamed Sribhumi,
   2024; Rajasthan 2023 districts and parents (Anupgarh←Ganganagar,
   Balotra←Barmer, Beawar/Kekri←Ajmer, Deeg←Bharatpur,
   Didwana-Kuchaman←Nagaur, Dudu/Jaipur Rural←Jaipur,
   Gangapur City←Sawai Madhopur, Jodhpur Rural/Phalodi←Jodhpur,
   Khairthal-Tijara←Alwar, Kotputli-Behror←Jaipur+Alwar,
   Neem Ka Thana←Sikar, Salumbar←Udaipur, Sanchore←Jalor,
   Shahpura←Bhilwara); Delhi South West ACs 31–37 (DEO South West,
   https://cdn.s3waas.gov.in/s388ae6372cfdc5df69a976e893f4d554b/uploads/2026/07/17853084948817.pdf).
5. Existing PARISIMAN frame — `../constituencies.csv`, `../states.csv`,
   `../pc.geojson` (543 PCs, 4,123 assembly seats; see `../README.md`).

### AC source pages (title pattern "List of constituencies of the X Legislative Assembly")

| State/UT | ACs | Revision id |
|---|---:|---:|
| Andhra Pradesh | 175 | 1388751388 |
| Arunachal Pradesh | 60 | 1388754469 |
| Assam | 126 | 1388754422 |
| Bihar | 243 | 1388753632 |
| Chhattisgarh | 90 | 1388755383 |
| Goa | 40 | 1388758897 |
| Gujarat | 182 | 1388756685 |
| Haryana | 90 | 1388754447 |
| Himachal Pradesh | 68 | 1388754537 |
| Jharkhand | 81 | 1388762433 |
| Karnataka | 224 | 1388762443 |
| Kerala | 140 | 1388759262 |
| Madhya Pradesh | 230 | 1388754380 |
| Maharashtra | 288 | 1388750571 |
| Manipur | 60 | 1388762451 |
| Meghalaya | 60 | 1388765402 |
| Mizoram | 40 | 1388768406 |
| Nagaland | 60 | 1388762501 |
| Odisha | 147 | 1388756970 |
| Punjab | 117 | 1388762459 |
| Rajasthan | 200 | 1388747769 |
| Sikkim | 32 | 1388762470 |
| Tamil Nadu | 234 | 1370145502 |
| Telangana | 119 | 1388759541 |
| Tripura | 60 | 1388763198 |
| Uttar Pradesh | 403 | 1388755374 |
| Uttarakhand | 70 | 1388758608 |
| West Bengal | 294 | 1388758916 |
| Delhi | 70 | 1388754552 |
| Jammu and Kashmir | 90 | 1318723909 |
| Puducherry | 30 | 1388761824 |

## Limits

- **Principal-district attribution.** Most source tables list one district
  per AC even where the AC crosses a (2011) district boundary. The overlay
  catches the large cases (PARTIAL list); smaller leakage (<10% of a
  district's area) remains inside MODELLED shares. This is the dominant
  error term, ahead of AC population variance.
- **AC-count share ≠ population share.** ACs were equalised on 2001 (2011
  for J&K) population; differential growth to 2011 — and far more to
  2026/2029 projections — moves true shares. Urban ACs in particular can
  deviate strongly. `share_area_overlay` bounds the geography, not the
  population.
- **Equal split among multi-parent districts** (65 ACs) creates small
  spurious district→PC links (e.g. Ahmadabad district shows fractional
  weight in Bhavnagar/Surendranagar PCs via Botad/Morbi ACs).
- **District-name frame** follows the genealogy file's Census-2011 names
  (e.g. Ahmadabad, Punch, Barddhaman, North Twenty Four Parganas); join on
  `state_2011 + district`, and expect spelling variants in other sources.
  Khammam's 327 villages transferred to AP in 2014 are not separately
  allocated (noted on the row).
- **Geometry is community/simplified** (`pc.geojson` ~0.01°; DataMeet
  districts likewise). Overlay shares are a cross-check with the defect
  list above, not a boundary survey; EXACT rule (iii) inherits that limit.
- A village/town-PCA aggregation over PC boundaries, or ECI AC-level
  electorate weighting, would tighten MODELLED shares; neither is in this
  layer.
