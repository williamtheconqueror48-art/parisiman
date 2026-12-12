import Parisiman.Apportionment
import Parisiman.Data

/-!
# PARISIMAN — counterfactual apportionment (generated; do not edit)

COUNTERFACTUAL, labelled as such: pure 2011-population apportionment
is not what the 2026 Acts do.  Allocations computed by the generator
(exact fractions; tie-break remainder desc, population desc, name
asc) and verified here against each method's characterising
conditions (see Apportionment.lean).
-/

namespace Parisiman

def pops : List Nat := states.map StateRecord.pop
def lsWeights : List Nat := states.map StateRecord.ls

def cf_dhondt_jefferson_543 : List Nat := [22, 0, 14, 48, 11, 0, 27, 11, 3, 15, 28, 15, 33, 52, 1, 1, 0, 0, 19, 12, 31, 0, 33, 16, 1, 92, 4, 42, 0, 0, 0, 7, 5, 0, 0, 0]

def cf_dhondt_jefferson_816 : List Nat := [34, 0, 21, 71, 17, 1, 41, 17, 4, 22, 42, 22, 50, 77, 1, 2, 0, 1, 28, 19, 47, 0, 49, 24, 2, 137, 6, 62, 0, 0, 0, 11, 8, 0, 0, 0]

def cf_largest_remainder_543 : List Nat := [22, 1, 14, 47, 11, 1, 27, 11, 3, 15, 27, 15, 33, 50, 1, 1, 0, 1, 19, 12, 31, 0, 32, 16, 2, 90, 5, 41, 0, 0, 0, 8, 6, 0, 0, 1]

def cf_largest_remainder_816 : List Nat := [33, 1, 21, 70, 17, 1, 41, 17, 5, 22, 41, 23, 49, 76, 2, 2, 1, 1, 28, 19, 46, 0, 49, 24, 2, 135, 7, 62, 0, 1, 0, 11, 8, 0, 0, 1]

def cf_largest_remainder_min1_543 : List Nat := [22, 1, 14, 46, 11, 1, 27, 11, 3, 15, 27, 15, 32, 50, 1, 1, 1, 2, 19, 12, 31, 1, 32, 15, 1, 89, 4, 41, 1, 1, 1, 7, 5, 1, 1, 1]

def cf_largest_remainder_min1_816 : List Nat := [33, 2, 21, 70, 17, 2, 40, 17, 4, 22, 41, 22, 49, 75, 2, 2, 2, 1, 28, 18, 46, 1, 48, 23, 2, 134, 7, 61, 1, 1, 1, 11, 8, 1, 1, 2]

def cf_ceiling850 : List Nat := ceiling850Seats

theorem cf_dhondt_jefferson_543_verified : dhondtCheck pops cf_dhondt_jefferson_543 543 = true := by decide
theorem cf_dhondt_jefferson_543_total : cf_dhondt_jefferson_543.foldl (· + ·) 0 = 543 := by decide

theorem cf_dhondt_jefferson_816_verified : dhondtCheck pops cf_dhondt_jefferson_816 816 = true := by decide
theorem cf_dhondt_jefferson_816_total : cf_dhondt_jefferson_816.foldl (· + ·) 0 = 816 := by decide

theorem cf_largest_remainder_543_verified : lrCheck pops cf_largest_remainder_543 543 1210854977 = true := by decide
theorem cf_largest_remainder_543_total : cf_largest_remainder_543.foldl (· + ·) 0 = 543 := by decide

theorem cf_largest_remainder_816_verified : lrCheck pops cf_largest_remainder_816 816 1210854977 = true := by decide
theorem cf_largest_remainder_816_total : cf_largest_remainder_816.foldl (· + ·) 0 = 816 := by decide

theorem cf_largest_remainder_min1_543_verified : lrMin1Check pops cf_largest_remainder_min1_543 543 1210854977 = true := by decide
theorem cf_largest_remainder_min1_543_total : cf_largest_remainder_min1_543.foldl (· + ·) 0 = 543 := by decide

theorem cf_largest_remainder_min1_816_verified : lrMin1Check pops cf_largest_remainder_min1_816 816 1210854977 = true := by decide
theorem cf_largest_remainder_min1_816_total : cf_largest_remainder_min1_816.foldl (· + ·) 0 = 816 := by decide

/-- The ceiling-850 list is the largest-remainder scaling of today's
seat shares (weights = current seats, total weight 543). -/
theorem ceiling850_is_lr_scaling :
    lrCheck lsWeights cf_ceiling850 850 543 = true := by decide

def cf_lr_544 : List Nat := [22, 1, 14, 47, 11, 1, 27, 11, 3, 15, 27, 15, 33, 50, 1, 1, 1, 1, 19, 12, 31, 0, 32, 16, 2, 90, 5, 41, 0, 0, 0, 8, 6, 0, 0, 1]
def cf_lr_545 : List Nat := [22, 1, 14, 47, 11, 1, 27, 11, 3, 15, 28, 15, 33, 51, 1, 1, 0, 1, 19, 12, 31, 0, 32, 16, 2, 90, 5, 41, 0, 0, 0, 8, 6, 0, 0, 1]

/-- Alabama paradox witness (largest remainder, 2011 populations):
enlarging the house 544 → 545 costs
Mizoram a seat (1 → 0).  Both
allocations are verified against the largest-remainder conditions;
the witness is under the stated tie-break. -/
theorem alabama_paradox_witness :
    lrCheck pops cf_lr_544 544 1210854977 = true ∧
    lrCheck pops cf_lr_545 545 1210854977 = true ∧
    cf_lr_544[16]? = some 1 ∧
    cf_lr_545[16]? = some 0 := by decide

end Parisiman
