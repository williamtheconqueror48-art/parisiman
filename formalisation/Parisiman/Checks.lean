import Parisiman.Basic
import Parisiman.Data

/-!
# PARISIMAN — generated checks (scripts/generate.py; do not edit)

Every theorem here is kernel-checked by `decide` against the data in
`Data.lean`.  Legal premises are listed in README.md / status.json;
what is proved is arithmetic given those premises and that data.
-/

namespace Parisiman

theorem states_count : states.length = 36 := by decide
theorem pop_total : (states.map StateRecord.pop).foldl (· + ·) 0
    = 1210854977 := by decide
theorem ls_total : (states.map StateRecord.ls).foldl (· + ·) 0
    = 543 := by decide
theorem ls_states_total :
    ((states.filter (fun s => s.isState)).map StateRecord.ls).foldl (· + ·) 0
    = 524 := by decide
theorem ls_uts_total :
    ((states.filter (fun s => !s.isState)).map StateRecord.ls).foldl (· + ·) 0
    = 19 := by decide
theorem sc_total_now : (states.map StateRecord.sc).foldl (· + ·) 0
    = 84 := by decide
theorem st_total_now : (states.map StateRecord.st).foldl (· + ·) 0
    = 47 := by decide
theorem assembly_total_now :
    (states.map StateRecord.assembly).foldl (· + ·) 0
    = 4123 := by decide

/-- Exact 50% of 543 is 814.5: `3·543 =
1629 = 2·814 + 1`.  No integer house size is
exactly +50%; half-seat rounding is unavoidable and the Acts are
silent on it. -/
theorem exact_fifty_percent :
    3 * 543 = 1629 ∧ 1629 = 2 * 814 + 1 := by
  decide

/-- The half-seat cases: units with odd current Lok Sabha seats. -/
theorem odd_ls_units :
    (states.filter (fun s => s.ls % 2 == 1)).map StateRecord.name
    = ["Andhra Pradesh", "Chhattisgarh", "Madhya Pradesh", "Mizoram", "Nagaland", "Odisha", "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu", "Telangana", "Uttarakhand", "Andaman and Nicobar Islands", "Chandigarh", "Delhi", "Jammu and Kashmir", "Ladakh", "Lakshadweep", "Puducherry"] := by decide

theorem odd_assembly_units :
    (states.filter (fun s => s.assembly % 2 == 1)).map StateRecord.name
    = ["Andhra Pradesh", "Bihar", "Jharkhand", "Odisha", "Punjab", "Telangana", "Uttar Pradesh"] := by decide

theorem single_seat_units :
    (states.filter (fun s => s.ls == 1)).map StateRecord.name
    = ["Mizoram", "Nagaland", "Sikkim", "Andaman and Nicobar Islands", "Chandigarh", "Ladakh", "Lakshadweep", "Puducherry"] := by decide

theorem scenario_floor_total :
    (states.map (fun s => incFloor s.ls)).foldl (· + ·) 0 = 805 := by decide
theorem scenario_floor_split :
    ((states.filter (fun s => s.isState)).map (fun s => incFloor s.ls)).foldl (· + ·) 0
      = 780 ∧
    ((states.filter (fun s => !s.isState)).map (fun s => incFloor s.ls)).foldl (· + ·) 0
      = 25 := by decide
theorem scenario_floor_ceilings :
    805 ≤ 850 ∧ 780 ≤ 815 ∧ 25 ≤ 35 := by
  decide
theorem scenario_floor_women :
    (states.map (fun s => thirdNearest (incFloor s.ls))).foldl (· + ·) 0
      = 262 ∧
    (states.map (fun s => thirdCeil (incFloor s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdFloor (incFloor s.ls))).foldl (· + ·) 0
      = 262 := by decide
theorem scenario_floor_sc_st_scaled :
    (states.map (fun s => scaledReserved s.sc s.ls (incFloor s.ls))).foldl (· + ·) 0
      = 126 ∧
    (states.map (fun s => scaledReserved s.st s.ls (incFloor s.ls))).foldl (· + ·) 0
      = 70 := by decide
theorem scenario_floor_sc_st_women :
    (states.map (fun s =>
      thirdNearest (scaledReserved s.sc s.ls (incFloor s.ls)))).foldl (· + ·) 0
      = 42 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.sc s.ls (incFloor s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdNearest (scaledReserved s.st s.ls (incFloor s.ls)))).foldl (· + ·) 0
      = 23 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.st s.ls (incFloor s.ls)))).foldl (· + ·) 0
      = 28 := by decide
theorem scenario_floor_sc_st_direct50 :
    (states.map (fun s => incFloor s.sc)).foldl (· + ·) 0
      = 120 ∧
    (states.map (fun s => incFloor s.st)).foldl (· + ·) 0
      = 66 := by decide
theorem scenario_floor_assembly :
    (states.map (fun s => incFloor s.assembly)).foldl (· + ·) 0
      = 6181 ∧
    (states.map (fun s => incFloor s.assembly)).foldl (fun a b => max a b) 0
      = 604 ∧ 604 ≤ 650 := by decide
theorem scenario_floor_assembly_women :
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdNearest (incFloor s.assembly))).foldl (· + ·) 0
      = 2058 ∧
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdCeil (incFloor s.assembly))).foldl (· + ·) 0
      = 2065 := by decide
theorem scenario_floor_share_deviation_max :
    (states.map (fun s =>
      Int.natAbs ((incFloor s.ls * 543 : Int) - s.ls * 805))).foldl
      (fun a b => max a b) 0 = 760 := by decide
theorem scenario_floor_pop_per_seat :
    1210854977 / 805 = 1504167 ∧
    1504167 * 805 ≤ 1210854977 ∧
    1210854977 < (1504167 + 1) * 805 := by decide

theorem scenario_ceil_total :
    (states.map (fun s => incCeil s.ls)).foldl (· + ·) 0 = 824 := by decide
theorem scenario_ceil_split :
    ((states.filter (fun s => s.isState)).map (fun s => incCeil s.ls)).foldl (· + ·) 0
      = 792 ∧
    ((states.filter (fun s => !s.isState)).map (fun s => incCeil s.ls)).foldl (· + ·) 0
      = 32 := by decide
theorem scenario_ceil_ceilings :
    824 ≤ 850 ∧ 792 ≤ 815 ∧ 32 ≤ 35 := by
  decide
theorem scenario_ceil_women :
    (states.map (fun s => thirdNearest (incCeil s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdCeil (incCeil s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdFloor (incCeil s.ls))).foldl (· + ·) 0
      = 262 := by decide
theorem scenario_ceil_sc_st_scaled :
    (states.map (fun s => scaledReserved s.sc s.ls (incCeil s.ls))).foldl (· + ·) 0
      = 132 ∧
    (states.map (fun s => scaledReserved s.st s.ls (incCeil s.ls))).foldl (· + ·) 0
      = 75 := by decide
theorem scenario_ceil_sc_st_women :
    (states.map (fun s =>
      thirdNearest (scaledReserved s.sc s.ls (incCeil s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.sc s.ls (incCeil s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdNearest (scaledReserved s.st s.ls (incCeil s.ls)))).foldl (· + ·) 0
      = 28 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.st s.ls (incCeil s.ls)))).foldl (· + ·) 0
      = 28 := by decide
theorem scenario_ceil_sc_st_direct50 :
    (states.map (fun s => incCeil s.sc)).foldl (· + ·) 0
      = 132 ∧
    (states.map (fun s => incCeil s.st)).foldl (· + ·) 0
      = 75 := by decide
theorem scenario_ceil_assembly :
    (states.map (fun s => incCeil s.assembly)).foldl (· + ·) 0
      = 6188 ∧
    (states.map (fun s => incCeil s.assembly)).foldl (fun a b => max a b) 0
      = 605 ∧ 605 ≤ 650 := by decide
theorem scenario_ceil_assembly_women :
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdNearest (incCeil s.assembly))).foldl (· + ·) 0
      = 2065 ∧
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdCeil (incCeil s.assembly))).foldl (· + ·) 0
      = 2065 := by decide
theorem scenario_ceil_share_deviation_max :
    (states.map (fun s =>
      Int.natAbs ((incCeil s.ls * 543 : Int) - s.ls * 824))).foldl
      (fun a b => max a b) 0 = 760 := by decide
theorem scenario_ceil_pop_per_seat :
    1210854977 / 824 = 1469484 ∧
    1469484 * 824 ≤ 1210854977 ∧
    1210854977 < (1469484 + 1) * 824 := by decide

theorem scenario_nearest_half_up_total :
    (states.map (fun s => incHalfUp s.ls)).foldl (· + ·) 0 = 824 := by decide
theorem scenario_nearest_half_up_split :
    ((states.filter (fun s => s.isState)).map (fun s => incHalfUp s.ls)).foldl (· + ·) 0
      = 792 ∧
    ((states.filter (fun s => !s.isState)).map (fun s => incHalfUp s.ls)).foldl (· + ·) 0
      = 32 := by decide
theorem scenario_nearest_half_up_ceilings :
    824 ≤ 850 ∧ 792 ≤ 815 ∧ 32 ≤ 35 := by
  decide
theorem scenario_nearest_half_up_women :
    (states.map (fun s => thirdNearest (incHalfUp s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdCeil (incHalfUp s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdFloor (incHalfUp s.ls))).foldl (· + ·) 0
      = 262 := by decide
theorem scenario_nearest_half_up_sc_st_scaled :
    (states.map (fun s => scaledReserved s.sc s.ls (incHalfUp s.ls))).foldl (· + ·) 0
      = 132 ∧
    (states.map (fun s => scaledReserved s.st s.ls (incHalfUp s.ls))).foldl (· + ·) 0
      = 75 := by decide
theorem scenario_nearest_half_up_sc_st_women :
    (states.map (fun s =>
      thirdNearest (scaledReserved s.sc s.ls (incHalfUp s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.sc s.ls (incHalfUp s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdNearest (scaledReserved s.st s.ls (incHalfUp s.ls)))).foldl (· + ·) 0
      = 28 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.st s.ls (incHalfUp s.ls)))).foldl (· + ·) 0
      = 28 := by decide
theorem scenario_nearest_half_up_sc_st_direct50 :
    (states.map (fun s => incHalfUp s.sc)).foldl (· + ·) 0
      = 132 ∧
    (states.map (fun s => incHalfUp s.st)).foldl (· + ·) 0
      = 75 := by decide
theorem scenario_nearest_half_up_assembly :
    (states.map (fun s => incHalfUp s.assembly)).foldl (· + ·) 0
      = 6188 ∧
    (states.map (fun s => incHalfUp s.assembly)).foldl (fun a b => max a b) 0
      = 605 ∧ 605 ≤ 650 := by decide
theorem scenario_nearest_half_up_assembly_women :
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdNearest (incHalfUp s.assembly))).foldl (· + ·) 0
      = 2065 ∧
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdCeil (incHalfUp s.assembly))).foldl (· + ·) 0
      = 2065 := by decide
theorem scenario_nearest_half_up_share_deviation_max :
    (states.map (fun s =>
      Int.natAbs ((incHalfUp s.ls * 543 : Int) - s.ls * 824))).foldl
      (fun a b => max a b) 0 = 760 := by decide
theorem scenario_nearest_half_up_pop_per_seat :
    1210854977 / 824 = 1469484 ∧
    1469484 * 824 ≤ 1210854977 ∧
    1210854977 < (1469484 + 1) * 824 := by decide

theorem scenario_nearest_half_even_total :
    (states.map (fun s => incHalfEven s.ls)).foldl (· + ·) 0 = 821 := by decide
theorem scenario_nearest_half_even_split :
    ((states.filter (fun s => s.isState)).map (fun s => incHalfEven s.ls)).foldl (· + ·) 0
      = 790 ∧
    ((states.filter (fun s => !s.isState)).map (fun s => incHalfEven s.ls)).foldl (· + ·) 0
      = 31 := by decide
theorem scenario_nearest_half_even_ceilings :
    821 ≤ 850 ∧ 790 ≤ 815 ∧ 31 ≤ 35 := by
  decide
theorem scenario_nearest_half_even_women :
    (states.map (fun s => thirdNearest (incHalfEven s.ls))).foldl (· + ·) 0
      = 278 ∧
    (states.map (fun s => thirdCeil (incHalfEven s.ls))).foldl (· + ·) 0
      = 281 ∧
    (states.map (fun s => thirdFloor (incHalfEven s.ls))).foldl (· + ·) 0
      = 262 := by decide
theorem scenario_nearest_half_even_sc_st_scaled :
    (states.map (fun s => scaledReserved s.sc s.ls (incHalfEven s.ls))).foldl (· + ·) 0
      = 129 ∧
    (states.map (fun s => scaledReserved s.st s.ls (incHalfEven s.ls))).foldl (· + ·) 0
      = 75 := by decide
theorem scenario_nearest_half_even_sc_st_women :
    (states.map (fun s =>
      thirdNearest (scaledReserved s.sc s.ls (incHalfEven s.ls)))).foldl (· + ·) 0
      = 45 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.sc s.ls (incHalfEven s.ls)))).foldl (· + ·) 0
      = 48 ∧
    (states.map (fun s =>
      thirdNearest (scaledReserved s.st s.ls (incHalfEven s.ls)))).foldl (· + ·) 0
      = 28 ∧
    (states.map (fun s =>
      thirdCeil (scaledReserved s.st s.ls (incHalfEven s.ls)))).foldl (· + ·) 0
      = 28 := by decide
theorem scenario_nearest_half_even_sc_st_direct50 :
    (states.map (fun s => incHalfEven s.sc)).foldl (· + ·) 0
      = 129 ∧
    (states.map (fun s => incHalfEven s.st)).foldl (· + ·) 0
      = 74 := by decide
theorem scenario_nearest_half_even_assembly :
    (states.map (fun s => incHalfEven s.assembly)).foldl (· + ·) 0
      = 6183 ∧
    (states.map (fun s => incHalfEven s.assembly)).foldl (fun a b => max a b) 0
      = 604 ∧ 604 ≤ 650 := by decide
theorem scenario_nearest_half_even_assembly_women :
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdNearest (incHalfEven s.assembly))).foldl (· + ·) 0
      = 2060 ∧
    ((states.filter (fun s => s.assembly != 0)).map
      (fun s => thirdCeil (incHalfEven s.assembly))).foldl (· + ·) 0
      = 2065 := by decide
theorem scenario_nearest_half_even_share_deviation_max :
    (states.map (fun s =>
      Int.natAbs ((incHalfEven s.ls * 543 : Int) - s.ls * 821))).foldl
      (fun a b => max a b) 0 = 525 := by decide
theorem scenario_nearest_half_even_pop_per_seat :
    1210854977 / 821 = 1474853 ∧
    1474853 * 821 ≤ 1210854977 ∧
    1210854977 < (1474853 + 1) * 821 := by decide

/-! ## Government 816 list (REPORTED data, not a rule) -/

theorem gov816_total : govSeats.foldl (· + ·) 0 = 816 := by decide
theorem gov816_split :
    (((govSeats.zip states).filter (fun p => p.2.isState)).map Prod.fst).foldl
      (· + ·) 0 = 789 ∧
    (((govSeats.zip states).filter (fun p => !p.2.isState)).map Prod.fst).foldl
      (· + ·) 0 = 27 := by decide
theorem gov816_ceilings :
    816 ≤ 850 ∧ 789 ≤ 815 ∧ 27 ≤ 35 := by
  decide
theorem gov816_women :
    (govSeats.map thirdNearest).foldl (· + ·) 0 = 274 ∧
    (govSeats.map thirdCeil).foldl (· + ·) 0 = 281 ∧
    (govSeats.map thirdFloor).foldl (· + ·) 0 = 261 := by
  decide
theorem gov816_sc_st_scaled :
    ((states.zip govSeats).map
      (fun p => scaledReserved p.1.sc p.1.ls p.2)).foldl (· + ·) 0
      = 130 ∧
    ((states.zip govSeats).map
      (fun p => scaledReserved p.1.st p.1.ls p.2)).foldl (· + ·) 0
      = 72 := by decide
theorem gov816_share_deviation_max :
    ((states.zip govSeats).map (fun p =>
      Int.natAbs ((p.2 * 543 : Int) - p.1.ls * 816))).foldl
      (fun a b => max a b) 0 = 546 := by decide
theorem gov816_pop_per_seat :
    1210854977 / 816 = 1483890 := by decide

/-- Witness values: Mizoram 1 → 2 but Andaman & Nicobar Islands
1 → 1 in the government list. -/
theorem gov816_witness_values :
    govSeats[16]? = some 2 ∧
    govSeats[28]? = some 1 ∧
    (states[16]?).map StateRecord.ls = some 1 ∧
    (states[28]?).map StateRecord.ls = some 1 := by decide

/-- Hence no rule that is a function of current seats alone produces
the government list: it would need `f 1 = 2` and `f 1 = 1`. -/
theorem gov816_not_uniform_rule :
    ¬ ∃ f : Nat → Nat, f 1 = 2 ∧ f 1 = 1 := by
  rintro ⟨f, h1, h2⟩
  omega

/-- Stronger: DNHDD has 2 seats (exact +50% is 3 under every
rounding) but the government list keeps it at 2, while
Arunachal Pradesh, also 2 seats, goes to 3. -/
theorem gov816_not_any_rounding :
    (∀ rule : RoundingRule, inc rule 2 = 3) ∧
    govSeats[30]? = some 2 ∧
    govSeats[1]? = some 3 := by
  refine ⟨fun rule => ?_, by decide, by decide⟩
  cases rule <;> decide

theorem prs824_total : prsSeats.foldl (· + ·) 0
    = 824 := by decide
theorem prs824_is_halves_up :
    prsSeats = states.map (fun s => incCeil s.ls) := by decide

/-! ## Ceiling-850 filling breaches the States sub-ceiling -/

theorem ceiling850_total : ceiling850Seats.foldl (· + ·) 0 = 850 := by decide
theorem ceiling850_split :
    (((ceiling850Seats.zip states).filter (fun p => p.2.isState)).map
      Prod.fst).foldl (· + ·) 0
      = 819 ∧
    (((ceiling850Seats.zip states).filter (fun p => !p.2.isState)).map
      Prod.fst).foldl (· + ·) 0
      = 31 := by decide
/-- Filling 850 in today's proportions gives States
819 > 815: the Art. 81(1) States
sub-ceiling is breached even though the total is exactly 850. -/
theorem ceiling850_breaches_states_ceiling :
    819 > 815 ∧
    31 ≤ 35 := by decide

/-! ## Integral-multiple proviso (Delimitation Act s.8) vs +50%

Units where no assembly total within rounding of +50%
(`⌊3a/2⌋` or `⌈3a/2⌉`) is an integral multiple of the unit's new
Lok Sabha seats under the stated rule. -/

theorem integral_multiple_incompatible_floor :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incFloor s.ls != 0 &&
      incCeil s.assembly % incFloor s.ls != 0)).map StateRecord.name
    = ["Andhra Pradesh", "Bihar", "Chhattisgarh", "Jharkhand", "Madhya Pradesh", "Odisha", "Punjab", "Rajasthan", "Tamil Nadu", "Telangana", "Uttar Pradesh", "Delhi", "Jammu and Kashmir"] := by decide
theorem integral_multiple_incompatible_floor_count :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incFloor s.ls != 0 &&
      incCeil s.assembly % incFloor s.ls != 0)).length = 13 := by decide

theorem integral_multiple_incompatible_ceil :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incCeil s.ls != 0 &&
      incCeil s.assembly % incCeil s.ls != 0)).map StateRecord.name
    = ["Andhra Pradesh", "Bihar", "Chhattisgarh", "Jharkhand", "Madhya Pradesh", "Odisha", "Punjab", "Rajasthan", "Tamil Nadu", "Telangana", "Uttar Pradesh", "Uttarakhand", "Delhi", "Jammu and Kashmir", "Puducherry"] := by decide
theorem integral_multiple_incompatible_ceil_count :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incCeil s.ls != 0 &&
      incCeil s.assembly % incCeil s.ls != 0)).length = 15 := by decide

theorem integral_multiple_incompatible_nearest_half_up :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incHalfUp s.ls != 0 &&
      incCeil s.assembly % incHalfUp s.ls != 0)).map StateRecord.name
    = ["Andhra Pradesh", "Bihar", "Chhattisgarh", "Jharkhand", "Madhya Pradesh", "Odisha", "Punjab", "Rajasthan", "Tamil Nadu", "Telangana", "Uttar Pradesh", "Uttarakhand", "Delhi", "Jammu and Kashmir", "Puducherry"] := by decide
theorem integral_multiple_incompatible_nearest_half_up_count :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incHalfUp s.ls != 0 &&
      incCeil s.assembly % incHalfUp s.ls != 0)).length = 15 := by decide

theorem integral_multiple_incompatible_nearest_half_even :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incHalfEven s.ls != 0 &&
      incCeil s.assembly % incHalfEven s.ls != 0)).map StateRecord.name
    = ["Andhra Pradesh", "Bihar", "Chhattisgarh", "Jharkhand", "Madhya Pradesh", "Odisha", "Punjab", "Rajasthan", "Tamil Nadu", "Telangana", "Uttar Pradesh", "Uttarakhand", "Delhi", "Jammu and Kashmir", "Puducherry"] := by decide
theorem integral_multiple_incompatible_nearest_half_even_count :
    (states.filter (fun s => s.assembly != 0 &&
      incFloor s.assembly % incHalfEven s.ls != 0 &&
      incCeil s.assembly % incHalfEven s.ls != 0)).length = 15 := by decide

/-! ## UT assembly floors (UT Laws (Amendment) Act, 2026)

Delhi ≥ 70, Puducherry ≥ 30 (elected; +5 nominated after
readjustment), J&K ≥ 114 total incl. 24 PoK vacant (elected 90 now).
+50% on elected seats clears every floor; the J&K/Puducherry
nominated-member denominator is unspecified in the Acts (premise). -/
theorem ut_assembly_floors_ceil :
    incCeil 70 = 105 ∧
    105 ≥ 70 ∧
    incCeil 30 = 45 ∧
    45 ≥ 30 ∧
    incCeil 90 = 135 ∧
    135 + 24 ≥ 114 := by decide

/-! ## Per-state record verification

One theorem per unit: the record as stored, every scenario value,
women's seats (nearest and ceil readings), SC/ST scaled by the
Art. 330(2) proportion proxy, assembly +50%, population per seat
now and under halves-up, and the exact cross-multiplied
share deviation under halves-up. -/

theorem record_andhra_pradesh :
    states[0]? = some ⟨"Andhra Pradesh", true, 49577103, 25, 4, 1, 175⟩ ∧
    incFloor 25 = 37 ∧
    incCeil 25 = 38 ∧
    incHalfEven 25 = 38 ∧
    govSeats[0]? = some 38 ∧
    thirdNearest 38 = 13 ∧
    thirdCeil 38 = 13 ∧
    scaledReserved 4 25 38 = 6 ∧
    scaledReserved 1 25 38 = 2 ∧
    incCeil 175 = 263 ∧
    49577103 / 25 = 1983084 ∧
    49577103 / 38 = 1304660 ∧
    Int.natAbs ((38 * 543 : Int) - 25 * 824) = 34 := by
  decide

theorem record_arunachal_pradesh :
    states[1]? = some ⟨"Arunachal Pradesh", true, 1383727, 2, 0, 0, 60⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[1]? = some 3 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 0 2 3 = 0 ∧
    incCeil 60 = 90 ∧
    1383727 / 2 = 691863 ∧
    1383727 / 3 = 461242 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_assam :
    states[2]? = some ⟨"Assam", true, 31205576, 14, 1, 2, 126⟩ ∧
    incFloor 14 = 21 ∧
    incCeil 14 = 21 ∧
    incHalfEven 14 = 21 ∧
    govSeats[2]? = some 21 ∧
    thirdNearest 21 = 7 ∧
    thirdCeil 21 = 7 ∧
    scaledReserved 1 14 21 = 2 ∧
    scaledReserved 2 14 21 = 3 ∧
    incCeil 126 = 189 ∧
    31205576 / 14 = 2228969 ∧
    31205576 / 21 = 1485979 ∧
    Int.natAbs ((21 * 543 : Int) - 14 * 824) = 133 := by
  decide

theorem record_bihar :
    states[3]? = some ⟨"Bihar", true, 104099452, 40, 6, 0, 243⟩ ∧
    incFloor 40 = 60 ∧
    incCeil 40 = 60 ∧
    incHalfEven 40 = 60 ∧
    govSeats[3]? = some 60 ∧
    thirdNearest 60 = 20 ∧
    thirdCeil 60 = 20 ∧
    scaledReserved 6 40 60 = 9 ∧
    scaledReserved 0 40 60 = 0 ∧
    incCeil 243 = 365 ∧
    104099452 / 40 = 2602486 ∧
    104099452 / 60 = 1734990 ∧
    Int.natAbs ((60 * 543 : Int) - 40 * 824) = 380 := by
  decide

theorem record_chhattisgarh :
    states[4]? = some ⟨"Chhattisgarh", true, 25545198, 11, 1, 4, 90⟩ ∧
    incFloor 11 = 16 ∧
    incCeil 11 = 17 ∧
    incHalfEven 11 = 16 ∧
    govSeats[4]? = some 16 ∧
    thirdNearest 17 = 6 ∧
    thirdCeil 17 = 6 ∧
    scaledReserved 1 11 17 = 2 ∧
    scaledReserved 4 11 17 = 6 ∧
    incCeil 90 = 135 ∧
    25545198 / 11 = 2322290 ∧
    25545198 / 17 = 1502658 ∧
    Int.natAbs ((17 * 543 : Int) - 11 * 824) = 167 := by
  decide

theorem record_goa :
    states[5]? = some ⟨"Goa", true, 1458545, 2, 0, 0, 40⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[5]? = some 3 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 0 2 3 = 0 ∧
    incCeil 40 = 60 ∧
    1458545 / 2 = 729272 ∧
    1458545 / 3 = 486181 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_gujarat :
    states[6]? = some ⟨"Gujarat", true, 60439692, 26, 2, 4, 182⟩ ∧
    incFloor 26 = 39 ∧
    incCeil 26 = 39 ∧
    incHalfEven 26 = 39 ∧
    govSeats[6]? = some 39 ∧
    thirdNearest 39 = 13 ∧
    thirdCeil 39 = 13 ∧
    scaledReserved 2 26 39 = 3 ∧
    scaledReserved 4 26 39 = 6 ∧
    incCeil 182 = 273 ∧
    60439692 / 26 = 2324603 ∧
    60439692 / 39 = 1549735 ∧
    Int.natAbs ((39 * 543 : Int) - 26 * 824) = 247 := by
  decide

theorem record_haryana :
    states[7]? = some ⟨"Haryana", true, 25351462, 10, 2, 0, 90⟩ ∧
    incFloor 10 = 15 ∧
    incCeil 10 = 15 ∧
    incHalfEven 10 = 15 ∧
    govSeats[7]? = some 15 ∧
    thirdNearest 15 = 5 ∧
    thirdCeil 15 = 5 ∧
    scaledReserved 2 10 15 = 3 ∧
    scaledReserved 0 10 15 = 0 ∧
    incCeil 90 = 135 ∧
    25351462 / 10 = 2535146 ∧
    25351462 / 15 = 1690097 ∧
    Int.natAbs ((15 * 543 : Int) - 10 * 824) = 95 := by
  decide

theorem record_himachal_pradesh :
    states[8]? = some ⟨"Himachal Pradesh", true, 6864602, 4, 1, 0, 68⟩ ∧
    incFloor 4 = 6 ∧
    incCeil 4 = 6 ∧
    incHalfEven 4 = 6 ∧
    govSeats[8]? = some 6 ∧
    thirdNearest 6 = 2 ∧
    thirdCeil 6 = 2 ∧
    scaledReserved 1 4 6 = 2 ∧
    scaledReserved 0 4 6 = 0 ∧
    incCeil 68 = 102 ∧
    6864602 / 4 = 1716150 ∧
    6864602 / 6 = 1144100 ∧
    Int.natAbs ((6 * 543 : Int) - 4 * 824) = 38 := by
  decide

theorem record_jharkhand :
    states[9]? = some ⟨"Jharkhand", true, 32988134, 14, 1, 5, 81⟩ ∧
    incFloor 14 = 21 ∧
    incCeil 14 = 21 ∧
    incHalfEven 14 = 21 ∧
    govSeats[9]? = some 21 ∧
    thirdNearest 21 = 7 ∧
    thirdCeil 21 = 7 ∧
    scaledReserved 1 14 21 = 2 ∧
    scaledReserved 5 14 21 = 8 ∧
    incCeil 81 = 122 ∧
    32988134 / 14 = 2356295 ∧
    32988134 / 21 = 1570863 ∧
    Int.natAbs ((21 * 543 : Int) - 14 * 824) = 133 := by
  decide

theorem record_karnataka :
    states[10]? = some ⟨"Karnataka", true, 61095297, 28, 5, 2, 224⟩ ∧
    incFloor 28 = 42 ∧
    incCeil 28 = 42 ∧
    incHalfEven 28 = 42 ∧
    govSeats[10]? = some 42 ∧
    thirdNearest 42 = 14 ∧
    thirdCeil 42 = 14 ∧
    scaledReserved 5 28 42 = 8 ∧
    scaledReserved 2 28 42 = 3 ∧
    incCeil 224 = 336 ∧
    61095297 / 28 = 2181974 ∧
    61095297 / 42 = 1454649 ∧
    Int.natAbs ((42 * 543 : Int) - 28 * 824) = 266 := by
  decide

theorem record_kerala :
    states[11]? = some ⟨"Kerala", true, 33406061, 20, 2, 0, 140⟩ ∧
    incFloor 20 = 30 ∧
    incCeil 20 = 30 ∧
    incHalfEven 20 = 30 ∧
    govSeats[11]? = some 30 ∧
    thirdNearest 30 = 10 ∧
    thirdCeil 30 = 10 ∧
    scaledReserved 2 20 30 = 3 ∧
    scaledReserved 0 20 30 = 0 ∧
    incCeil 140 = 210 ∧
    33406061 / 20 = 1670303 ∧
    33406061 / 30 = 1113535 ∧
    Int.natAbs ((30 * 543 : Int) - 20 * 824) = 190 := by
  decide

theorem record_madhya_pradesh :
    states[12]? = some ⟨"Madhya Pradesh", true, 72626809, 29, 4, 6, 230⟩ ∧
    incFloor 29 = 43 ∧
    incCeil 29 = 44 ∧
    incHalfEven 29 = 44 ∧
    govSeats[12]? = some 43 ∧
    thirdNearest 44 = 15 ∧
    thirdCeil 44 = 15 ∧
    scaledReserved 4 29 44 = 6 ∧
    scaledReserved 6 29 44 = 9 ∧
    incCeil 230 = 345 ∧
    72626809 / 29 = 2504372 ∧
    72626809 / 44 = 1650609 ∧
    Int.natAbs ((44 * 543 : Int) - 29 * 824) = 4 := by
  decide

theorem record_maharashtra :
    states[13]? = some ⟨"Maharashtra", true, 112374333, 48, 5, 4, 288⟩ ∧
    incFloor 48 = 72 ∧
    incCeil 48 = 72 ∧
    incHalfEven 48 = 72 ∧
    govSeats[13]? = some 72 ∧
    thirdNearest 72 = 24 ∧
    thirdCeil 72 = 24 ∧
    scaledReserved 5 48 72 = 8 ∧
    scaledReserved 4 48 72 = 6 ∧
    incCeil 288 = 432 ∧
    112374333 / 48 = 2341131 ∧
    112374333 / 72 = 1560754 ∧
    Int.natAbs ((72 * 543 : Int) - 48 * 824) = 456 := by
  decide

theorem record_manipur :
    states[14]? = some ⟨"Manipur", true, 2855794, 2, 0, 1, 60⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[14]? = some 3 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 1 2 3 = 2 ∧
    incCeil 60 = 90 ∧
    2855794 / 2 = 1427897 ∧
    2855794 / 3 = 951931 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_meghalaya :
    states[15]? = some ⟨"Meghalaya", true, 2966889, 2, 0, 2, 60⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[15]? = some 3 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 2 2 3 = 3 ∧
    incCeil 60 = 90 ∧
    2966889 / 2 = 1483444 ∧
    2966889 / 3 = 988963 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_mizoram :
    states[16]? = some ⟨"Mizoram", true, 1097206, 1, 0, 1, 40⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[16]? = some 2 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 1 1 2 = 2 ∧
    incCeil 40 = 60 ∧
    1097206 / 1 = 1097206 ∧
    1097206 / 2 = 548603 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_nagaland :
    states[17]? = some ⟨"Nagaland", true, 1978502, 1, 0, 0, 60⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[17]? = some 2 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 60 = 90 ∧
    1978502 / 1 = 1978502 ∧
    1978502 / 2 = 989251 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_odisha :
    states[18]? = some ⟨"Odisha", true, 41974218, 21, 3, 5, 147⟩ ∧
    incFloor 21 = 31 ∧
    incCeil 21 = 32 ∧
    incHalfEven 21 = 32 ∧
    govSeats[18]? = some 31 ∧
    thirdNearest 32 = 11 ∧
    thirdCeil 32 = 11 ∧
    scaledReserved 3 21 32 = 5 ∧
    scaledReserved 5 21 32 = 8 ∧
    incCeil 147 = 221 ∧
    41974218 / 21 = 1998772 ∧
    41974218 / 32 = 1311694 ∧
    Int.natAbs ((32 * 543 : Int) - 21 * 824) = 72 := by
  decide

theorem record_punjab :
    states[19]? = some ⟨"Punjab", true, 27743338, 13, 4, 0, 117⟩ ∧
    incFloor 13 = 19 ∧
    incCeil 13 = 20 ∧
    incHalfEven 13 = 20 ∧
    govSeats[19]? = some 20 ∧
    thirdNearest 20 = 7 ∧
    thirdCeil 20 = 7 ∧
    scaledReserved 4 13 20 = 6 ∧
    scaledReserved 0 13 20 = 0 ∧
    incCeil 117 = 176 ∧
    27743338 / 13 = 2134102 ∧
    27743338 / 20 = 1387166 ∧
    Int.natAbs ((20 * 543 : Int) - 13 * 824) = 148 := by
  decide

theorem record_rajasthan :
    states[20]? = some ⟨"Rajasthan", true, 68548437, 25, 4, 3, 200⟩ ∧
    incFloor 25 = 37 ∧
    incCeil 25 = 38 ∧
    incHalfEven 25 = 38 ∧
    govSeats[20]? = some 38 ∧
    thirdNearest 38 = 13 ∧
    thirdCeil 38 = 13 ∧
    scaledReserved 4 25 38 = 6 ∧
    scaledReserved 3 25 38 = 5 ∧
    incCeil 200 = 300 ∧
    68548437 / 25 = 2741937 ∧
    68548437 / 38 = 1803906 ∧
    Int.natAbs ((38 * 543 : Int) - 25 * 824) = 34 := by
  decide

theorem record_sikkim :
    states[21]? = some ⟨"Sikkim", true, 610577, 1, 0, 0, 32⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[21]? = some 2 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 32 = 48 ∧
    610577 / 1 = 610577 ∧
    610577 / 2 = 305288 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_tamil_nadu :
    states[22]? = some ⟨"Tamil Nadu", true, 72147030, 39, 7, 0, 234⟩ ∧
    incFloor 39 = 58 ∧
    incCeil 39 = 59 ∧
    incHalfEven 39 = 58 ∧
    govSeats[22]? = some 59 ∧
    thirdNearest 59 = 20 ∧
    thirdCeil 59 = 20 ∧
    scaledReserved 7 39 59 = 11 ∧
    scaledReserved 0 39 59 = 0 ∧
    incCeil 234 = 351 ∧
    72147030 / 39 = 1849923 ∧
    72147030 / 59 = 1222831 ∧
    Int.natAbs ((59 * 543 : Int) - 39 * 824) = 99 := by
  decide

theorem record_telangana :
    states[23]? = some ⟨"Telangana", true, 35003674, 17, 3, 2, 119⟩ ∧
    incFloor 17 = 25 ∧
    incCeil 17 = 26 ∧
    incHalfEven 17 = 26 ∧
    govSeats[23]? = some 26 ∧
    thirdNearest 26 = 9 ∧
    thirdCeil 26 = 9 ∧
    scaledReserved 3 17 26 = 5 ∧
    scaledReserved 2 17 26 = 3 ∧
    incCeil 119 = 179 ∧
    35003674 / 17 = 2059039 ∧
    35003674 / 26 = 1346295 ∧
    Int.natAbs ((26 * 543 : Int) - 17 * 824) = 110 := by
  decide

theorem record_tripura :
    states[24]? = some ⟨"Tripura", true, 3673917, 2, 0, 1, 60⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[24]? = some 3 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 1 2 3 = 2 ∧
    incCeil 60 = 90 ∧
    3673917 / 2 = 1836958 ∧
    3673917 / 3 = 1224639 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_uttar_pradesh :
    states[25]? = some ⟨"Uttar Pradesh", true, 199812341, 80, 17, 0, 403⟩ ∧
    incFloor 80 = 120 ∧
    incCeil 80 = 120 ∧
    incHalfEven 80 = 120 ∧
    govSeats[25]? = some 120 ∧
    thirdNearest 120 = 40 ∧
    thirdCeil 120 = 40 ∧
    scaledReserved 17 80 120 = 26 ∧
    scaledReserved 0 80 120 = 0 ∧
    incCeil 403 = 605 ∧
    199812341 / 80 = 2497654 ∧
    199812341 / 120 = 1665102 ∧
    Int.natAbs ((120 * 543 : Int) - 80 * 824) = 760 := by
  decide

theorem record_uttarakhand :
    states[26]? = some ⟨"Uttarakhand", true, 10086292, 5, 1, 0, 70⟩ ∧
    incFloor 5 = 7 ∧
    incCeil 5 = 8 ∧
    incHalfEven 5 = 8 ∧
    govSeats[26]? = some 8 ∧
    thirdNearest 8 = 3 ∧
    thirdCeil 8 = 3 ∧
    scaledReserved 1 5 8 = 2 ∧
    scaledReserved 0 5 8 = 0 ∧
    incCeil 70 = 105 ∧
    10086292 / 5 = 2017258 ∧
    10086292 / 8 = 1260786 ∧
    Int.natAbs ((8 * 543 : Int) - 5 * 824) = 224 := by
  decide

theorem record_west_bengal :
    states[27]? = some ⟨"West Bengal", true, 91276115, 42, 10, 2, 294⟩ ∧
    incFloor 42 = 63 ∧
    incCeil 42 = 63 ∧
    incHalfEven 42 = 63 ∧
    govSeats[27]? = some 63 ∧
    thirdNearest 63 = 21 ∧
    thirdCeil 63 = 21 ∧
    scaledReserved 10 42 63 = 15 ∧
    scaledReserved 2 42 63 = 3 ∧
    incCeil 294 = 441 ∧
    91276115 / 42 = 2173240 ∧
    91276115 / 63 = 1448827 ∧
    Int.natAbs ((63 * 543 : Int) - 42 * 824) = 399 := by
  decide

theorem record_andaman_and_nicobar_islands :
    states[28]? = some ⟨"Andaman and Nicobar Islands", false, 380581, 1, 0, 0, 0⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[28]? = some 1 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 0 = 0 ∧
    380581 / 1 = 380581 ∧
    380581 / 2 = 190290 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_chandigarh :
    states[29]? = some ⟨"Chandigarh", false, 1055450, 1, 0, 0, 0⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[29]? = some 2 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 0 = 0 ∧
    1055450 / 1 = 1055450 ∧
    1055450 / 2 = 527725 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_dadra_and_nagar_haveli_and_daman_and_diu :
    states[30]? = some ⟨"Dadra and Nagar Haveli and Daman and Diu", false, 586956, 2, 0, 1, 0⟩ ∧
    incFloor 2 = 3 ∧
    incCeil 2 = 3 ∧
    incHalfEven 2 = 3 ∧
    govSeats[30]? = some 2 ∧
    thirdNearest 3 = 1 ∧
    thirdCeil 3 = 1 ∧
    scaledReserved 0 2 3 = 0 ∧
    scaledReserved 1 2 3 = 2 ∧
    incCeil 0 = 0 ∧
    586956 / 2 = 293478 ∧
    586956 / 3 = 195652 ∧
    Int.natAbs ((3 * 543 : Int) - 2 * 824) = 19 := by
  decide

theorem record_delhi :
    states[31]? = some ⟨"Delhi", false, 16787941, 7, 1, 0, 70⟩ ∧
    incFloor 7 = 10 ∧
    incCeil 7 = 11 ∧
    incHalfEven 7 = 10 ∧
    govSeats[31]? = some 11 ∧
    thirdNearest 11 = 4 ∧
    thirdCeil 11 = 4 ∧
    scaledReserved 1 7 11 = 2 ∧
    scaledReserved 0 7 11 = 0 ∧
    incCeil 70 = 105 ∧
    16787941 / 7 = 2398277 ∧
    16787941 / 11 = 1526176 ∧
    Int.natAbs ((11 * 543 : Int) - 7 * 824) = 205 := by
  decide

theorem record_jammu_and_kashmir :
    states[32]? = some ⟨"Jammu and Kashmir", false, 12267013, 5, 0, 0, 90⟩ ∧
    incFloor 5 = 7 ∧
    incCeil 5 = 8 ∧
    incHalfEven 5 = 8 ∧
    govSeats[32]? = some 7 ∧
    thirdNearest 8 = 3 ∧
    thirdCeil 8 = 3 ∧
    scaledReserved 0 5 8 = 0 ∧
    scaledReserved 0 5 8 = 0 ∧
    incCeil 90 = 135 ∧
    12267013 / 5 = 2453402 ∧
    12267013 / 8 = 1533376 ∧
    Int.natAbs ((8 * 543 : Int) - 5 * 824) = 224 := by
  decide

theorem record_ladakh :
    states[33]? = some ⟨"Ladakh", false, 274289, 1, 0, 0, 0⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[33]? = some 1 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 0 = 0 ∧
    274289 / 1 = 274289 ∧
    274289 / 2 = 137144 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_lakshadweep :
    states[34]? = some ⟨"Lakshadweep", false, 64473, 1, 0, 1, 0⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[34]? = some 1 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 1 1 2 = 2 ∧
    incCeil 0 = 0 ∧
    64473 / 1 = 64473 ∧
    64473 / 2 = 32236 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

theorem record_puducherry :
    states[35]? = some ⟨"Puducherry", false, 1247953, 1, 0, 0, 30⟩ ∧
    incFloor 1 = 1 ∧
    incCeil 1 = 2 ∧
    incHalfEven 1 = 2 ∧
    govSeats[35]? = some 2 ∧
    thirdNearest 2 = 1 ∧
    thirdCeil 2 = 1 ∧
    scaledReserved 0 1 2 = 0 ∧
    scaledReserved 0 1 2 = 0 ∧
    incCeil 30 = 45 ∧
    1247953 / 1 = 1247953 ∧
    1247953 / 2 = 623976 ∧
    Int.natAbs ((2 * 543 : Int) - 1 * 824) = 262 := by
  decide

end Parisiman
