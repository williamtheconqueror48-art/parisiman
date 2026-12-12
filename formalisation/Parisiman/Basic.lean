/-!
# PARISIMAN — basic seat arithmetic

Formalisation of the arithmetic in the Constitution (107th Amendment)
Act, 2026, the Delimitation Act, 2026 and the Union Territories Laws
(Amendment) Act, 2026, as grounded in `../law/LAW.md`.

Legal premises are *premises*, not theorems: the Acts mandate a uniform
50% increase (Art. 334A(1) proviso; Delimitation Act s.10) and are
silent on half-seat rounding.  Rounding is therefore an explicit
parameter here.  No Mathlib; Lean core only.
-/

namespace Parisiman

/-- Rounding rules for a half-seat (or any fractional seat). -/
inductive RoundingRule where
  | floor
  | ceil
  | nearestHalfUp
  | nearestHalfEven
deriving DecidableEq, Repr

/-- 50% increase, halves rounded down: `⌊3n/2⌋`. -/
def incFloor (n : Nat) : Nat := (3 * n) / 2

/-- 50% increase, halves rounded up: `⌈3n/2⌉`. -/
def incCeil (n : Nat) : Nat := (3 * n + 1) / 2

/-- 50% increase, nearest with halves up.  For `3n/2` the only
fractional case is exactly one half, so this coincides with `incCeil`
(proved below as `incHalfUp_eq_incCeil`). -/
def incHalfUp (n : Nat) : Nat := (3 * n + 1) / 2

/-- 50% increase, nearest with halves to even (banker's rounding). -/
def incHalfEven (n : Nat) : Nat :=
  if (3 * n) % 2 = 0 then (3 * n) / 2
  else if ((3 * n) / 2) % 2 = 0 then (3 * n) / 2
  else (3 * n) / 2 + 1

/-- Apply a rounding rule to the 50% increase of `n` seats. -/
def inc (rule : RoundingRule) (n : Nat) : Nat :=
  match rule with
  | .floor => incFloor n
  | .ceil => incCeil n
  | .nearestHalfUp => incHalfUp n
  | .nearestHalfEven => incHalfEven n

theorem incHalfUp_eq_incCeil (n : Nat) : incHalfUp n = incCeil n := rfl

/-- Every rounding of `3n/2` lies within half a seat of the exact
value, stated without rationals: `|2·inc − 3n| ≤ 1`. -/
theorem incFloor_bound (n : Nat) :
    2 * incFloor n ≤ 3 * n ∧ 3 * n ≤ 2 * incFloor n + 1 := by
  unfold incFloor; omega

theorem incCeil_bound (n : Nat) :
    3 * n ≤ 2 * incCeil n ∧ 2 * incCeil n ≤ 3 * n + 1 := by
  unfold incCeil; omega

theorem incHalfEven_bound (n : Nat) :
    2 * incHalfEven n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * incHalfEven n + 1 := by
  unfold incHalfEven
  split
  · omega
  · split <;> omega

theorem inc_bound (rule : RoundingRule) (n : Nat) :
    2 * inc rule n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * inc rule n + 1 := by
  cases rule with
  | floor =>
      show 2 * incFloor n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * incFloor n + 1
      have h := incFloor_bound n; omega
  | ceil =>
      show 2 * incCeil n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * incCeil n + 1
      have h := incCeil_bound n; omega
  | nearestHalfUp =>
      show 2 * incHalfUp n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * incHalfUp n + 1
      have h := incCeil_bound n; unfold incHalfUp incCeil at *; omega
  | nearestHalfEven =>
      show 2 * incHalfEven n ≤ 3 * n + 1 ∧ 3 * n ≤ 2 * incHalfEven n + 1
      have h := incHalfEven_bound n; omega

/-- Even seat counts increase exactly under every rule: no half-seat. -/
theorem inc_even (rule : RoundingRule) (k : Nat) :
    inc rule (2 * k) = 3 * k := by
  cases rule with
  | floor => show incFloor (2 * k) = 3 * k; unfold incFloor; omega
  | ceil => show incCeil (2 * k) = 3 * k; unfold incCeil; omega
  | nearestHalfUp => show incHalfUp (2 * k) = 3 * k; unfold incHalfUp; omega
  | nearestHalfEven =>
      show incHalfEven (2 * k) = 3 * k; unfold incHalfEven; split <;> omega

/-- Odd seat counts are exactly the half-seat cases:
`3(2k+1)/2 = 3k + 1 + 1/2`, floor and ceil differ by one. -/
theorem inc_odd_floor_ceil (k : Nat) :
    incFloor (2 * k + 1) = 3 * k + 1 ∧ incCeil (2 * k + 1) = 3 * k + 2 := by
  unfold incFloor incCeil; omega

/-- Half-even rounding lands on an even seat count whenever the exact
value is a half-seat. -/
theorem incHalfEven_even_or_exact (n : Nat) :
    incHalfEven n % 2 = 0 ∨ 2 * incHalfEven n = 3 * n := by
  unfold incHalfEven
  split
  · right; omega
  · split
    · left; omega
    · left; omega

/-! ## One-third (women's reservation, Arts. 330A/332A)

"As nearly as may be, one-third" — the nearest-integer reading is
`thirdNearest`; floor and ceil variants are formalised alongside.
A third is never exactly one half, so nearest-half-up and
nearest-half-even coincide. -/

/-- One-third, rounded down. -/
def thirdFloor (n : Nat) : Nat := n / 3

/-- One-third, rounded up (share never below one-third). -/
def thirdCeil (n : Nat) : Nat := (n + 2) / 3

/-- One-third, nearest integer ("as nearly as may be"). -/
def thirdNearest (n : Nat) : Nat := (n + 1) / 3

theorem thirdFloor_bound (n : Nat) :
    3 * thirdFloor n ≤ n ∧ n ≤ 3 * thirdFloor n + 2 := by
  unfold thirdFloor; omega

theorem thirdCeil_bound (n : Nat) :
    n ≤ 3 * thirdCeil n ∧ 3 * thirdCeil n ≤ n + 2 := by
  unfold thirdCeil; omega

/-- Nearest third is within one-third of a seat of exact:
`|3·w − n| ≤ 1`, i.e. `|w − n/3| ≤ 1/3`. -/
theorem thirdNearest_bound (n : Nat) :
    3 * thirdNearest n ≤ n + 1 ∧ n ≤ 3 * thirdNearest n + 1 := by
  unfold thirdNearest; omega

theorem thirdFloor_le_nearest_le_ceil (n : Nat) :
    thirdFloor n ≤ thirdNearest n ∧ thirdNearest n ≤ thirdCeil n := by
  unfold thirdFloor thirdNearest thirdCeil; omega

/-! ## Proportion formula (SC/ST reservation, Arts. 330(2)/332(3))

Reserved seats "shall bear, as nearly as may be, the same proportion
to the total number of seats allotted to that State or Union
territory … as the population of the Scheduled Castes [or Tribes]
bears to the total population" (2011 figures until 2051).  There is
no literal +50% mandate for reserved counts; they are refixed by this
proportion applied to the enlarged total.

`proportionNearest total groupPop pop` is the nearest integer to
`total · groupPop / pop`, halves up.  Where group populations are not
in the data contract, the generator applies the same formula with the
current reserved share as the proportion (see README, premise P6). -/

/-- Nearest integer to `num / den`, halves up (`den > 0`). -/
def roundHalfUpDiv (num den : Nat) : Nat := (2 * num + den) / (2 * den)

/-- The Art. 330(2)/332(3) proportion, nearest integer, halves up. -/
def proportionNearest (total groupPop pop : Nat) : Nat :=
  roundHalfUpDiv (total * groupPop) pop

/-- Scaling today's reserved count by the seat increase, preserving
today's reserved share within the unit: nearest integer to
`reservedNow · seatsNew / seatsNow`, halves up. -/
def scaledReserved (reservedNow seatsNow seatsNew : Nat) : Nat :=
  roundHalfUpDiv (reservedNow * seatsNew) seatsNow

/-- Rounding bound for `roundHalfUpDiv`: the result `q` satisfies
`|2·den·q − 2·num| ≤ den`, i.e. `|q − num/den| ≤ 1/2`. -/
theorem roundHalfUpDiv_bound (num den : Nat) (hden : 0 < den) :
    2 * den * roundHalfUpDiv num den ≤ 2 * num + den ∧
    2 * num ≤ 2 * den * roundHalfUpDiv num den + den := by
  unfold roundHalfUpDiv
  have h1 := Nat.div_add_mod (2 * num + den) (2 * den)
  have h2 := Nat.mod_lt (2 * num + den) (show 0 < 2 * den by omega)
  omega

theorem proportionNearest_bound (total groupPop pop : Nat) (hpop : 0 < pop) :
    2 * pop * proportionNearest total groupPop pop ≤ 2 * (total * groupPop) + pop ∧
    2 * (total * groupPop) ≤ 2 * pop * proportionNearest total groupPop pop + pop :=
  roundHalfUpDiv_bound _ _ hpop

theorem scaledReserved_bound (reservedNow seatsNow seatsNew : Nat)
    (h : 0 < seatsNow) :
    2 * seatsNow * scaledReserved reservedNow seatsNow seatsNew ≤
      2 * (reservedNow * seatsNew) + seatsNow ∧
    2 * (reservedNow * seatsNew) ≤
      2 * seatsNow * scaledReserved reservedNow seatsNow seatsNew + seatsNow :=
  roundHalfUpDiv_bound _ _ h

/-! ## Ceilings (Art. 81(1): 815 States + 35 UTs = 850) -/

theorem ceiling_total (states uts : Nat)
    (hs : states ≤ 815) (hu : uts ≤ 35) : states + uts ≤ 850 := by omega

/-- Filling the 850 ceiling forces the States subtotal to at least
815; with both sub-ceilings respected the only possibility is
exactly 815 + 35. -/
theorem ceiling_full_forces_split (states uts : Nat)
    (htotal : states + uts = 850) (hs : states ≤ 815) (hu : uts ≤ 35) :
    states = 815 ∧ uts = 35 := by omega

/-! ## Share preservation

If every unit's new seats are a rounding of `3·now/2` and the house
total moves from 543 to `T`, each unit's seat-share deviation,
cross-multiplied to avoid rationals, is bounded by
`(543 + now·|2T − 1629|) / 2` (rounded up).  Stated in two-sided
Nat form. -/

theorem share_deviation_bound (now new T k : Nat)
    (hnew : 2 * new ≤ 3 * now + 1 ∧ 3 * now ≤ 2 * new + 1)
    (hT : 2 * T = 1629 + k ∨ 1629 = 2 * T + k) :
    new * 543 ≤ now * T + (543 + now * k + 1) / 2 ∧
    now * T ≤ new * 543 + (543 + now * k + 1) / 2 := by
  have e1 : 2 * (new * 543) = 543 * (2 * new) := by ac_rfl
  have e2 : 2 * (now * T) = now * (2 * T) := by ac_rfl
  rcases hT with hT | hT
  · have e4 : now * (2 * T) = 1629 * now + now * k := by
      rw [hT, Nat.left_distrib, Nat.mul_comm now 1629]
    omega
  · have e4 : 1629 * now = now * (2 * T) + now * k := by
      have : now * 1629 = now * (2 * T + k) := by rw [← hT]
      rw [Nat.left_distrib] at this
      omega
    omega

/-! ## Integral-multiple proviso (Delimitation Act s.8)

"The total number of seats assigned to the Legislative Assembly of
any State … shall be an integral multiple of the number of seats in
the House of the People allocated to that State." -/

/-- `a` is an integral multiple of `b`. -/
def IntegralMultiple (a b : Nat) : Prop := ∃ k, a = k * b

theorem integralMultiple_mod (a b : Nat) (_hb : 0 < b)
    (h : IntegralMultiple a b) : a % b = 0 := by
  obtain ⟨k, rfl⟩ := h
  rw [Nat.mul_comm k b]
  exact Nat.mul_mod_right b k

/-- PRS witness: Rajasthan Assembly 200 → 300 under uniform +50%,
Lok Sabha 25 → 38 with halves up; 300 is not a multiple of 38.
The two mandates cannot both hold exactly here. -/
theorem rajasthan_integral_multiple_conflict :
    incCeil 200 = 300 ∧ incCeil 25 = 38 ∧
    ¬ IntegralMultiple 300 38 := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  have hmod := integralMultiple_mod 300 38 (by decide) h
  revert hmod
  decide

/-! ## No uniform rule produces the government 816 list

The reported government list (law.json, REPORTED) sends Mizoram
1 → 2 but Andaman & Nicobar Islands 1 → 1.  Any rule that is a
function of current seats alone would need `f 1 = 2` and `f 1 = 1`.
The concrete values are verified against the list in `Checks`. -/

theorem no_uniform_rule_of_contradictory_values (f : Nat → Nat)
    (h1 : f 1 = 2) (h2 : f 1 = 1) : False := by omega

end Parisiman
