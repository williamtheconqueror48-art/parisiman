/-!
# PARISIMAN — generated data (scripts/generate.py; do not edit by hand)

Source: data/states.json; government list: law/law.json seat_scenarios.government (REPORTED).
Snapshot: 2026-12-12.  Assembly seats are elected seats (J&K 90 excl.
24 PoK vacant and nominated members; Puducherry 30 excl. nominated).
-/

namespace Parisiman

structure StateRecord where
  name : String
  isState : Bool
  pop : Nat
  ls : Nat
  sc : Nat
  st : Nat
  assembly : Nat
deriving DecidableEq, Repr

def states : List StateRecord :=
  [
  ⟨"Andhra Pradesh", true, 49577103, 25, 4, 1, 175⟩,
  ⟨"Arunachal Pradesh", true, 1383727, 2, 0, 0, 60⟩,
  ⟨"Assam", true, 31205576, 14, 1, 2, 126⟩,
  ⟨"Bihar", true, 104099452, 40, 6, 0, 243⟩,
  ⟨"Chhattisgarh", true, 25545198, 11, 1, 4, 90⟩,
  ⟨"Goa", true, 1458545, 2, 0, 0, 40⟩,
  ⟨"Gujarat", true, 60439692, 26, 2, 4, 182⟩,
  ⟨"Haryana", true, 25351462, 10, 2, 0, 90⟩,
  ⟨"Himachal Pradesh", true, 6864602, 4, 1, 0, 68⟩,
  ⟨"Jharkhand", true, 32988134, 14, 1, 5, 81⟩,
  ⟨"Karnataka", true, 61095297, 28, 5, 2, 224⟩,
  ⟨"Kerala", true, 33406061, 20, 2, 0, 140⟩,
  ⟨"Madhya Pradesh", true, 72626809, 29, 4, 6, 230⟩,
  ⟨"Maharashtra", true, 112374333, 48, 5, 4, 288⟩,
  ⟨"Manipur", true, 2855794, 2, 0, 1, 60⟩,
  ⟨"Meghalaya", true, 2966889, 2, 0, 2, 60⟩,
  ⟨"Mizoram", true, 1097206, 1, 0, 1, 40⟩,
  ⟨"Nagaland", true, 1978502, 1, 0, 0, 60⟩,
  ⟨"Odisha", true, 41974218, 21, 3, 5, 147⟩,
  ⟨"Punjab", true, 27743338, 13, 4, 0, 117⟩,
  ⟨"Rajasthan", true, 68548437, 25, 4, 3, 200⟩,
  ⟨"Sikkim", true, 610577, 1, 0, 0, 32⟩,
  ⟨"Tamil Nadu", true, 72147030, 39, 7, 0, 234⟩,
  ⟨"Telangana", true, 35003674, 17, 3, 2, 119⟩,
  ⟨"Tripura", true, 3673917, 2, 0, 1, 60⟩,
  ⟨"Uttar Pradesh", true, 199812341, 80, 17, 0, 403⟩,
  ⟨"Uttarakhand", true, 10086292, 5, 1, 0, 70⟩,
  ⟨"West Bengal", true, 91276115, 42, 10, 2, 294⟩,
  ⟨"Andaman and Nicobar Islands", false, 380581, 1, 0, 0, 0⟩,
  ⟨"Chandigarh", false, 1055450, 1, 0, 0, 0⟩,
  ⟨"Dadra and Nagar Haveli and Daman and Diu", false, 586956, 2, 0, 1, 0⟩,
  ⟨"Delhi", false, 16787941, 7, 1, 0, 70⟩,
  ⟨"Jammu and Kashmir", false, 12267013, 5, 0, 0, 90⟩,
  ⟨"Ladakh", false, 274289, 1, 0, 0, 0⟩,
  ⟨"Lakshadweep", false, 64473, 1, 0, 1, 0⟩,
  ⟨"Puducherry", false, 1247953, 1, 0, 0, 30⟩
  ]

/-- Government 816 list, aligned with `states` (REPORTED; see
law/LAW.md §7).  Follows no consistent rounding rule. -/
def govSeats : List Nat := [38, 3, 21, 60, 16, 3, 39, 15, 6, 21, 42, 30, 43, 72, 3, 3, 2, 2, 31, 20, 38, 2, 59, 26, 3, 120, 8, 63, 1, 2, 2, 11, 7, 1, 1, 2]

/-- PRS 824 list, aligned with `states` (halves rounded up). -/
def prsSeats : List Nat := [38, 3, 21, 60, 17, 3, 39, 15, 6, 21, 42, 30, 44, 72, 3, 3, 2, 2, 32, 20, 38, 2, 59, 26, 3, 120, 8, 63, 2, 2, 3, 11, 8, 2, 2, 2]

/-- Ceiling-850 allocation: today's shares scaled to 850 by largest
remainder (a bound-filling exercise, not a proposal). -/
def ceiling850Seats : List Nat := [39, 3, 22, 63, 17, 3, 41, 16, 6, 22, 44, 31, 45, 75, 3, 3, 2, 1, 33, 20, 39, 1, 61, 27, 3, 125, 8, 66, 2, 2, 3, 11, 8, 2, 2, 1]

end Parisiman
