import Parisiman.Basic
import Parisiman.Data

set_option maxRecDepth 16384

/-!
# PARISIMAN — per-constituency verification (generated; do not edit)

Coverage, stated plainly: PC-level Census 2011 population is FOUND
for 10 of 543 constituencies (single-PC territories,
exact identity) and NOT_FOUND for 533; no published
PC-level Census 2011 table exists in public ECI/Census sources and
nothing is modelled.  Every record is verified for reserved status
and state norm arithmetic; the PC-population-to-norm ratio is
verified only for the 10 FOUND records.

Encoding: (state index into `states`, reserved code 0=GEN 1=SC 2=ST,
pop2011 or 0, pop found).  Names/ids live in
data/constituencies.json, in the same order.
-/

namespace Parisiman

def constituencies : List (Nat × Nat × Nat × Bool) :=
  [
    (28, 0, 380581, true),
    (0, 2, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 1, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 1, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 0, 0, false),
    (0, 1, 0, false),
    (0, 0, 0, false),
    (0, 1, 0, false),
    (1, 0, 0, false),
    (1, 0, 0, false),
    (2, 2, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 2, 0, false),
    (2, 0, 0, false),
    (2, 1, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (2, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (3, 0, 0, false),
    (3, 1, 0, false),
    (29, 0, 1055450, true),
    (4, 2, 0, false),
    (4, 2, 0, false),
    (4, 1, 0, false),
    (4, 0, 0, false),
    (4, 0, 0, false),
    (4, 0, 0, false),
    (4, 0, 0, false),
    (4, 0, 0, false),
    (4, 0, 0, false),
    (4, 2, 0, false),
    (4, 2, 0, false),
    (30, 0, 243247, true),
    (30, 2, 343709, true),
    (31, 0, 0, false),
    (31, 0, 0, false),
    (31, 0, 0, false),
    (31, 0, 0, false),
    (31, 1, 0, false),
    (31, 0, 0, false),
    (31, 0, 0, false),
    (5, 0, 0, false),
    (5, 0, 0, false),
    (6, 1, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 1, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 2, 0, false),
    (6, 0, 0, false),
    (6, 2, 0, false),
    (6, 0, 0, false),
    (6, 2, 0, false),
    (6, 0, 0, false),
    (6, 0, 0, false),
    (6, 2, 0, false),
    (7, 1, 0, false),
    (7, 0, 0, false),
    (7, 1, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (7, 0, 0, false),
    (8, 0, 0, false),
    (8, 0, 0, false),
    (8, 0, 0, false),
    (8, 1, 0, false),
    (32, 0, 0, false),
    (32, 0, 0, false),
    (32, 0, 0, false),
    (32, 0, 0, false),
    (32, 0, 0, false),
    (9, 2, 0, false),
    (9, 2, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 0, 0, false),
    (9, 2, 0, false),
    (9, 2, 0, false),
    (9, 2, 0, false),
    (9, 1, 0, false),
    (9, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 1, 0, false),
    (10, 1, 0, false),
    (10, 2, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 2, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 1, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 1, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 0, 0, false),
    (10, 1, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 1, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 1, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (11, 0, 0, false),
    (33, 0, 274289, true),
    (34, 2, 64473, true),
    (12, 0, 0, false),
    (12, 1, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 1, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 2, 0, false),
    (12, 0, 0, false),
    (12, 2, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 0, 0, false),
    (12, 1, 0, false),
    (12, 1, 0, false),
    (12, 0, 0, false),
    (12, 2, 0, false),
    (12, 2, 0, false),
    (12, 0, 0, false),
    (12, 2, 0, false),
    (12, 0, 0, false),
    (12, 2, 0, false),
    (13, 2, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 1, 0, false),
    (13, 0, 0, false),
    (13, 1, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 2, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 2, 0, false),
    (13, 0, 0, false),
    (13, 2, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 1, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 1, 0, false),
    (13, 1, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (13, 0, 0, false),
    (14, 0, 0, false),
    (14, 2, 0, false),
    (15, 2, 0, false),
    (15, 2, 0, false),
    (16, 2, 1097206, true),
    (17, 0, 1978502, true),
    (18, 0, 0, false),
    (18, 2, 0, false),
    (18, 0, 0, false),
    (18, 2, 0, false),
    (18, 2, 0, false),
    (18, 0, 0, false),
    (18, 1, 0, false),
    (18, 1, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 2, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 1, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 0, 0, false),
    (18, 2, 0, false),
    (35, 0, 1247953, true),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (19, 1, 0, false),
    (19, 1, 0, false),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (19, 1, 0, false),
    (19, 1, 0, false),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (19, 0, 0, false),
    (20, 1, 0, false),
    (20, 1, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 1, 0, false),
    (20, 1, 0, false),
    (20, 2, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 2, 0, false),
    (20, 2, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (20, 0, 0, false),
    (21, 0, 610577, true),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (22, 1, 0, false),
    (22, 0, 0, false),
    (22, 0, 0, false),
    (23, 2, 0, false),
    (23, 1, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 1, 0, false),
    (23, 0, 0, false),
    (23, 0, 0, false),
    (23, 1, 0, false),
    (23, 2, 0, false),
    (23, 0, 0, false),
    (24, 0, 0, false),
    (24, 2, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 0, 0, false),
    (25, 1, 0, false),
    (26, 0, 0, false),
    (26, 0, 0, false),
    (26, 1, 0, false),
    (26, 0, 0, false),
    (26, 0, 0, false),
    (27, 1, 0, false),
    (27, 2, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 1, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 1, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 2, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 1, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false),
    (27, 0, 0, false),
    (27, 1, 0, false),
    (27, 0, 0, false)
  ]

theorem constituencies_count : constituencies.length = 543 := by decide
theorem constituencies_gen_count :
    (constituencies.filter (fun c => c.2.1 == 0)).length
    = 412 := by decide
theorem constituencies_sc_count :
    (constituencies.filter (fun c => c.2.1 == 1)).length
    = 84 := by decide
theorem constituencies_st_count :
    (constituencies.filter (fun c => c.2.1 == 2)).length
    = 47 := by decide
theorem constituencies_pop_found_count :
    (constituencies.filter (fun c => c.2.2.2)).length = 10 := by decide

theorem pc_counts_andhra_pradesh :
    (constituencies.filter (fun c => c.1 == 0)).length = 25 ∧
    (constituencies.filter (fun c => c.1 == 0 && c.2.1 == 1)).length
      = 4 ∧
    (constituencies.filter (fun c => c.1 == 0 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_arunachal_pradesh :
    (constituencies.filter (fun c => c.1 == 1)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 1 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 1 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_assam :
    (constituencies.filter (fun c => c.1 == 2)).length = 14 ∧
    (constituencies.filter (fun c => c.1 == 2 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 2 && c.2.1 == 2)).length
      = 2 := by decide

theorem pc_counts_bihar :
    (constituencies.filter (fun c => c.1 == 3)).length = 40 ∧
    (constituencies.filter (fun c => c.1 == 3 && c.2.1 == 1)).length
      = 6 ∧
    (constituencies.filter (fun c => c.1 == 3 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_chhattisgarh :
    (constituencies.filter (fun c => c.1 == 4)).length = 11 ∧
    (constituencies.filter (fun c => c.1 == 4 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 4 && c.2.1 == 2)).length
      = 4 := by decide

theorem pc_counts_goa :
    (constituencies.filter (fun c => c.1 == 5)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 5 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 5 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_gujarat :
    (constituencies.filter (fun c => c.1 == 6)).length = 26 ∧
    (constituencies.filter (fun c => c.1 == 6 && c.2.1 == 1)).length
      = 2 ∧
    (constituencies.filter (fun c => c.1 == 6 && c.2.1 == 2)).length
      = 4 := by decide

theorem pc_counts_haryana :
    (constituencies.filter (fun c => c.1 == 7)).length = 10 ∧
    (constituencies.filter (fun c => c.1 == 7 && c.2.1 == 1)).length
      = 2 ∧
    (constituencies.filter (fun c => c.1 == 7 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_himachal_pradesh :
    (constituencies.filter (fun c => c.1 == 8)).length = 4 ∧
    (constituencies.filter (fun c => c.1 == 8 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 8 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_jharkhand :
    (constituencies.filter (fun c => c.1 == 9)).length = 14 ∧
    (constituencies.filter (fun c => c.1 == 9 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 9 && c.2.1 == 2)).length
      = 5 := by decide

theorem pc_counts_karnataka :
    (constituencies.filter (fun c => c.1 == 10)).length = 28 ∧
    (constituencies.filter (fun c => c.1 == 10 && c.2.1 == 1)).length
      = 5 ∧
    (constituencies.filter (fun c => c.1 == 10 && c.2.1 == 2)).length
      = 2 := by decide

theorem pc_counts_kerala :
    (constituencies.filter (fun c => c.1 == 11)).length = 20 ∧
    (constituencies.filter (fun c => c.1 == 11 && c.2.1 == 1)).length
      = 2 ∧
    (constituencies.filter (fun c => c.1 == 11 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_madhya_pradesh :
    (constituencies.filter (fun c => c.1 == 12)).length = 29 ∧
    (constituencies.filter (fun c => c.1 == 12 && c.2.1 == 1)).length
      = 4 ∧
    (constituencies.filter (fun c => c.1 == 12 && c.2.1 == 2)).length
      = 6 := by decide

theorem pc_counts_maharashtra :
    (constituencies.filter (fun c => c.1 == 13)).length = 48 ∧
    (constituencies.filter (fun c => c.1 == 13 && c.2.1 == 1)).length
      = 5 ∧
    (constituencies.filter (fun c => c.1 == 13 && c.2.1 == 2)).length
      = 4 := by decide

theorem pc_counts_manipur :
    (constituencies.filter (fun c => c.1 == 14)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 14 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 14 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_meghalaya :
    (constituencies.filter (fun c => c.1 == 15)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 15 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 15 && c.2.1 == 2)).length
      = 2 := by decide

theorem pc_counts_mizoram :
    (constituencies.filter (fun c => c.1 == 16)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 16 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 16 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_nagaland :
    (constituencies.filter (fun c => c.1 == 17)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 17 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 17 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_odisha :
    (constituencies.filter (fun c => c.1 == 18)).length = 21 ∧
    (constituencies.filter (fun c => c.1 == 18 && c.2.1 == 1)).length
      = 3 ∧
    (constituencies.filter (fun c => c.1 == 18 && c.2.1 == 2)).length
      = 5 := by decide

theorem pc_counts_punjab :
    (constituencies.filter (fun c => c.1 == 19)).length = 13 ∧
    (constituencies.filter (fun c => c.1 == 19 && c.2.1 == 1)).length
      = 4 ∧
    (constituencies.filter (fun c => c.1 == 19 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_rajasthan :
    (constituencies.filter (fun c => c.1 == 20)).length = 25 ∧
    (constituencies.filter (fun c => c.1 == 20 && c.2.1 == 1)).length
      = 4 ∧
    (constituencies.filter (fun c => c.1 == 20 && c.2.1 == 2)).length
      = 3 := by decide

theorem pc_counts_sikkim :
    (constituencies.filter (fun c => c.1 == 21)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 21 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 21 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_tamil_nadu :
    (constituencies.filter (fun c => c.1 == 22)).length = 39 ∧
    (constituencies.filter (fun c => c.1 == 22 && c.2.1 == 1)).length
      = 7 ∧
    (constituencies.filter (fun c => c.1 == 22 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_telangana :
    (constituencies.filter (fun c => c.1 == 23)).length = 17 ∧
    (constituencies.filter (fun c => c.1 == 23 && c.2.1 == 1)).length
      = 3 ∧
    (constituencies.filter (fun c => c.1 == 23 && c.2.1 == 2)).length
      = 2 := by decide

theorem pc_counts_tripura :
    (constituencies.filter (fun c => c.1 == 24)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 24 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 24 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_uttar_pradesh :
    (constituencies.filter (fun c => c.1 == 25)).length = 80 ∧
    (constituencies.filter (fun c => c.1 == 25 && c.2.1 == 1)).length
      = 17 ∧
    (constituencies.filter (fun c => c.1 == 25 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_uttarakhand :
    (constituencies.filter (fun c => c.1 == 26)).length = 5 ∧
    (constituencies.filter (fun c => c.1 == 26 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 26 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_west_bengal :
    (constituencies.filter (fun c => c.1 == 27)).length = 42 ∧
    (constituencies.filter (fun c => c.1 == 27 && c.2.1 == 1)).length
      = 10 ∧
    (constituencies.filter (fun c => c.1 == 27 && c.2.1 == 2)).length
      = 2 := by decide

theorem pc_counts_andaman_and_nicobar_islands :
    (constituencies.filter (fun c => c.1 == 28)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 28 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 28 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_chandigarh :
    (constituencies.filter (fun c => c.1 == 29)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 29 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 29 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_dadra_and_nagar_haveli_and_daman_and_diu :
    (constituencies.filter (fun c => c.1 == 30)).length = 2 ∧
    (constituencies.filter (fun c => c.1 == 30 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 30 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_delhi :
    (constituencies.filter (fun c => c.1 == 31)).length = 7 ∧
    (constituencies.filter (fun c => c.1 == 31 && c.2.1 == 1)).length
      = 1 ∧
    (constituencies.filter (fun c => c.1 == 31 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_jammu_and_kashmir :
    (constituencies.filter (fun c => c.1 == 32)).length = 5 ∧
    (constituencies.filter (fun c => c.1 == 32 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 32 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_ladakh :
    (constituencies.filter (fun c => c.1 == 33)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 33 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 33 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_counts_lakshadweep :
    (constituencies.filter (fun c => c.1 == 34)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 34 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 34 && c.2.1 == 2)).length
      = 1 := by decide

theorem pc_counts_puducherry :
    (constituencies.filter (fun c => c.1 == 35)).length = 1 ∧
    (constituencies.filter (fun c => c.1 == 35 && c.2.1 == 1)).length
      = 0 ∧
    (constituencies.filter (fun c => c.1 == 35 && c.2.1 == 2)).length
      = 0 := by decide

theorem pc_000 :
    constituencies[0]? = some (28, 0, 380581, true) ∧
    28 < 36 ∧ 0 ≤ 2 ∧
    380581 * 2 * 1000 / 380581 = 2000 := by decide

theorem pc_001 :
    constituencies[1]? = some (0, 2, 0, false) ∧
    0 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_002 :
    constituencies[2]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_003 :
    constituencies[3]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_004 :
    constituencies[4]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_005 :
    constituencies[5]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_006 :
    constituencies[6]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_007 :
    constituencies[7]? = some (0, 1, 0, false) ∧
    0 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_008 :
    constituencies[8]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_009 :
    constituencies[9]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_010 :
    constituencies[10]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_011 :
    constituencies[11]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_012 :
    constituencies[12]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_013 :
    constituencies[13]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_014 :
    constituencies[14]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_015 :
    constituencies[15]? = some (0, 1, 0, false) ∧
    0 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_016 :
    constituencies[16]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_017 :
    constituencies[17]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_018 :
    constituencies[18]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_019 :
    constituencies[19]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_020 :
    constituencies[20]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_021 :
    constituencies[21]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_022 :
    constituencies[22]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_023 :
    constituencies[23]? = some (0, 1, 0, false) ∧
    0 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_024 :
    constituencies[24]? = some (0, 0, 0, false) ∧
    0 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_025 :
    constituencies[25]? = some (0, 1, 0, false) ∧
    0 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_026 :
    constituencies[26]? = some (1, 0, 0, false) ∧
    1 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_027 :
    constituencies[27]? = some (1, 0, 0, false) ∧
    1 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_028 :
    constituencies[28]? = some (2, 2, 0, false) ∧
    2 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_029 :
    constituencies[29]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_030 :
    constituencies[30]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_031 :
    constituencies[31]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_032 :
    constituencies[32]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_033 :
    constituencies[33]? = some (2, 2, 0, false) ∧
    2 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_034 :
    constituencies[34]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_035 :
    constituencies[35]? = some (2, 1, 0, false) ∧
    2 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_036 :
    constituencies[36]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_037 :
    constituencies[37]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_038 :
    constituencies[38]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_039 :
    constituencies[39]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_040 :
    constituencies[40]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_041 :
    constituencies[41]? = some (2, 0, 0, false) ∧
    2 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_042 :
    constituencies[42]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_043 :
    constituencies[43]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_044 :
    constituencies[44]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_045 :
    constituencies[45]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_046 :
    constituencies[46]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_047 :
    constituencies[47]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_048 :
    constituencies[48]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_049 :
    constituencies[49]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_050 :
    constituencies[50]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_051 :
    constituencies[51]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_052 :
    constituencies[52]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_053 :
    constituencies[53]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_054 :
    constituencies[54]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_055 :
    constituencies[55]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_056 :
    constituencies[56]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_057 :
    constituencies[57]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_058 :
    constituencies[58]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_059 :
    constituencies[59]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_060 :
    constituencies[60]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_061 :
    constituencies[61]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_062 :
    constituencies[62]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_063 :
    constituencies[63]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_064 :
    constituencies[64]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_065 :
    constituencies[65]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_066 :
    constituencies[66]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_067 :
    constituencies[67]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_068 :
    constituencies[68]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_069 :
    constituencies[69]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_070 :
    constituencies[70]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_071 :
    constituencies[71]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_072 :
    constituencies[72]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_073 :
    constituencies[73]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_074 :
    constituencies[74]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_075 :
    constituencies[75]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_076 :
    constituencies[76]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_077 :
    constituencies[77]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_078 :
    constituencies[78]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_079 :
    constituencies[79]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_080 :
    constituencies[80]? = some (3, 0, 0, false) ∧
    3 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_081 :
    constituencies[81]? = some (3, 1, 0, false) ∧
    3 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_082 :
    constituencies[82]? = some (29, 0, 1055450, true) ∧
    29 < 36 ∧ 0 ≤ 2 ∧
    1055450 * 2 * 1000 / 1055450 = 2000 := by decide

theorem pc_083 :
    constituencies[83]? = some (4, 2, 0, false) ∧
    4 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_084 :
    constituencies[84]? = some (4, 2, 0, false) ∧
    4 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_085 :
    constituencies[85]? = some (4, 1, 0, false) ∧
    4 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_086 :
    constituencies[86]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_087 :
    constituencies[87]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_088 :
    constituencies[88]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_089 :
    constituencies[89]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_090 :
    constituencies[90]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_091 :
    constituencies[91]? = some (4, 0, 0, false) ∧
    4 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_092 :
    constituencies[92]? = some (4, 2, 0, false) ∧
    4 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_093 :
    constituencies[93]? = some (4, 2, 0, false) ∧
    4 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_094 :
    constituencies[94]? = some (30, 0, 243247, true) ∧
    30 < 36 ∧ 0 ≤ 2 ∧
    243247 * 3 * 1000 / 586956 = 1243 := by decide

theorem pc_095 :
    constituencies[95]? = some (30, 2, 343709, true) ∧
    30 < 36 ∧ 2 ≤ 2 ∧
    343709 * 3 * 1000 / 586956 = 1756 := by decide

theorem pc_096 :
    constituencies[96]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_097 :
    constituencies[97]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_098 :
    constituencies[98]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_099 :
    constituencies[99]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_100 :
    constituencies[100]? = some (31, 1, 0, false) ∧
    31 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_101 :
    constituencies[101]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_102 :
    constituencies[102]? = some (31, 0, 0, false) ∧
    31 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_103 :
    constituencies[103]? = some (5, 0, 0, false) ∧
    5 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_104 :
    constituencies[104]? = some (5, 0, 0, false) ∧
    5 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_105 :
    constituencies[105]? = some (6, 1, 0, false) ∧
    6 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_106 :
    constituencies[106]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_107 :
    constituencies[107]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_108 :
    constituencies[108]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_109 :
    constituencies[109]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_110 :
    constituencies[110]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_111 :
    constituencies[111]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_112 :
    constituencies[112]? = some (6, 1, 0, false) ∧
    6 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_113 :
    constituencies[113]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_114 :
    constituencies[114]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_115 :
    constituencies[115]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_116 :
    constituencies[116]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_117 :
    constituencies[117]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_118 :
    constituencies[118]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_119 :
    constituencies[119]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_120 :
    constituencies[120]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_121 :
    constituencies[121]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_122 :
    constituencies[122]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_123 :
    constituencies[123]? = some (6, 2, 0, false) ∧
    6 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_124 :
    constituencies[124]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_125 :
    constituencies[125]? = some (6, 2, 0, false) ∧
    6 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_126 :
    constituencies[126]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_127 :
    constituencies[127]? = some (6, 2, 0, false) ∧
    6 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_128 :
    constituencies[128]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_129 :
    constituencies[129]? = some (6, 0, 0, false) ∧
    6 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_130 :
    constituencies[130]? = some (6, 2, 0, false) ∧
    6 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_131 :
    constituencies[131]? = some (7, 1, 0, false) ∧
    7 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_132 :
    constituencies[132]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_133 :
    constituencies[133]? = some (7, 1, 0, false) ∧
    7 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_134 :
    constituencies[134]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_135 :
    constituencies[135]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_136 :
    constituencies[136]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_137 :
    constituencies[137]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_138 :
    constituencies[138]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_139 :
    constituencies[139]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_140 :
    constituencies[140]? = some (7, 0, 0, false) ∧
    7 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_141 :
    constituencies[141]? = some (8, 0, 0, false) ∧
    8 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_142 :
    constituencies[142]? = some (8, 0, 0, false) ∧
    8 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_143 :
    constituencies[143]? = some (8, 0, 0, false) ∧
    8 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_144 :
    constituencies[144]? = some (8, 1, 0, false) ∧
    8 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_145 :
    constituencies[145]? = some (32, 0, 0, false) ∧
    32 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_146 :
    constituencies[146]? = some (32, 0, 0, false) ∧
    32 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_147 :
    constituencies[147]? = some (32, 0, 0, false) ∧
    32 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_148 :
    constituencies[148]? = some (32, 0, 0, false) ∧
    32 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_149 :
    constituencies[149]? = some (32, 0, 0, false) ∧
    32 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_150 :
    constituencies[150]? = some (9, 2, 0, false) ∧
    9 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_151 :
    constituencies[151]? = some (9, 2, 0, false) ∧
    9 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_152 :
    constituencies[152]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_153 :
    constituencies[153]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_154 :
    constituencies[154]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_155 :
    constituencies[155]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_156 :
    constituencies[156]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_157 :
    constituencies[157]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_158 :
    constituencies[158]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_159 :
    constituencies[159]? = some (9, 2, 0, false) ∧
    9 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_160 :
    constituencies[160]? = some (9, 2, 0, false) ∧
    9 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_161 :
    constituencies[161]? = some (9, 2, 0, false) ∧
    9 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_162 :
    constituencies[162]? = some (9, 1, 0, false) ∧
    9 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_163 :
    constituencies[163]? = some (9, 0, 0, false) ∧
    9 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_164 :
    constituencies[164]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_165 :
    constituencies[165]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_166 :
    constituencies[166]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_167 :
    constituencies[167]? = some (10, 1, 0, false) ∧
    10 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_168 :
    constituencies[168]? = some (10, 1, 0, false) ∧
    10 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_169 :
    constituencies[169]? = some (10, 2, 0, false) ∧
    10 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_170 :
    constituencies[170]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_171 :
    constituencies[171]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_172 :
    constituencies[172]? = some (10, 2, 0, false) ∧
    10 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_173 :
    constituencies[173]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_174 :
    constituencies[174]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_175 :
    constituencies[175]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_176 :
    constituencies[176]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_177 :
    constituencies[177]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_178 :
    constituencies[178]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_179 :
    constituencies[179]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_180 :
    constituencies[180]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_181 :
    constituencies[181]? = some (10, 1, 0, false) ∧
    10 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_182 :
    constituencies[182]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_183 :
    constituencies[183]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_184 :
    constituencies[184]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_185 :
    constituencies[185]? = some (10, 1, 0, false) ∧
    10 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_186 :
    constituencies[186]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_187 :
    constituencies[187]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_188 :
    constituencies[188]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_189 :
    constituencies[189]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_190 :
    constituencies[190]? = some (10, 0, 0, false) ∧
    10 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_191 :
    constituencies[191]? = some (10, 1, 0, false) ∧
    10 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_192 :
    constituencies[192]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_193 :
    constituencies[193]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_194 :
    constituencies[194]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_195 :
    constituencies[195]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_196 :
    constituencies[196]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_197 :
    constituencies[197]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_198 :
    constituencies[198]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_199 :
    constituencies[199]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_200 :
    constituencies[200]? = some (11, 1, 0, false) ∧
    11 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_201 :
    constituencies[201]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_202 :
    constituencies[202]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_203 :
    constituencies[203]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_204 :
    constituencies[204]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_205 :
    constituencies[205]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_206 :
    constituencies[206]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_207 :
    constituencies[207]? = some (11, 1, 0, false) ∧
    11 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_208 :
    constituencies[208]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_209 :
    constituencies[209]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_210 :
    constituencies[210]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_211 :
    constituencies[211]? = some (11, 0, 0, false) ∧
    11 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_212 :
    constituencies[212]? = some (33, 0, 274289, true) ∧
    33 < 36 ∧ 0 ≤ 2 ∧
    274289 * 2 * 1000 / 274289 = 2000 := by decide

theorem pc_213 :
    constituencies[213]? = some (34, 2, 64473, true) ∧
    34 < 36 ∧ 2 ≤ 2 ∧
    64473 * 2 * 1000 / 64473 = 2000 := by decide

theorem pc_214 :
    constituencies[214]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_215 :
    constituencies[215]? = some (12, 1, 0, false) ∧
    12 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_216 :
    constituencies[216]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_217 :
    constituencies[217]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_218 :
    constituencies[218]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_219 :
    constituencies[219]? = some (12, 1, 0, false) ∧
    12 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_220 :
    constituencies[220]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_221 :
    constituencies[221]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_222 :
    constituencies[222]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_223 :
    constituencies[223]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_224 :
    constituencies[224]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_225 :
    constituencies[225]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_226 :
    constituencies[226]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_227 :
    constituencies[227]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_228 :
    constituencies[228]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_229 :
    constituencies[229]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_230 :
    constituencies[230]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_231 :
    constituencies[231]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_232 :
    constituencies[232]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_233 :
    constituencies[233]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_234 :
    constituencies[234]? = some (12, 1, 0, false) ∧
    12 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_235 :
    constituencies[235]? = some (12, 1, 0, false) ∧
    12 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_236 :
    constituencies[236]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_237 :
    constituencies[237]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_238 :
    constituencies[238]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_239 :
    constituencies[239]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_240 :
    constituencies[240]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_241 :
    constituencies[241]? = some (12, 0, 0, false) ∧
    12 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_242 :
    constituencies[242]? = some (12, 2, 0, false) ∧
    12 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_243 :
    constituencies[243]? = some (13, 2, 0, false) ∧
    13 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_244 :
    constituencies[244]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_245 :
    constituencies[245]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_246 :
    constituencies[246]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_247 :
    constituencies[247]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_248 :
    constituencies[248]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_249 :
    constituencies[249]? = some (13, 1, 0, false) ∧
    13 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_250 :
    constituencies[250]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_251 :
    constituencies[251]? = some (13, 1, 0, false) ∧
    13 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_252 :
    constituencies[252]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_253 :
    constituencies[253]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_254 :
    constituencies[254]? = some (13, 2, 0, false) ∧
    13 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_255 :
    constituencies[255]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_256 :
    constituencies[256]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_257 :
    constituencies[257]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_258 :
    constituencies[258]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_259 :
    constituencies[259]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_260 :
    constituencies[260]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_261 :
    constituencies[261]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_262 :
    constituencies[262]? = some (13, 2, 0, false) ∧
    13 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_263 :
    constituencies[263]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_264 :
    constituencies[264]? = some (13, 2, 0, false) ∧
    13 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_265 :
    constituencies[265]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_266 :
    constituencies[266]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_267 :
    constituencies[267]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_268 :
    constituencies[268]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_269 :
    constituencies[269]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_270 :
    constituencies[270]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_271 :
    constituencies[271]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_272 :
    constituencies[272]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_273 :
    constituencies[273]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_274 :
    constituencies[274]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_275 :
    constituencies[275]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_276 :
    constituencies[276]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_277 :
    constituencies[277]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_278 :
    constituencies[278]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_279 :
    constituencies[279]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_280 :
    constituencies[280]? = some (13, 1, 0, false) ∧
    13 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_281 :
    constituencies[281]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_282 :
    constituencies[282]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_283 :
    constituencies[283]? = some (13, 1, 0, false) ∧
    13 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_284 :
    constituencies[284]? = some (13, 1, 0, false) ∧
    13 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_285 :
    constituencies[285]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_286 :
    constituencies[286]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_287 :
    constituencies[287]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_288 :
    constituencies[288]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_289 :
    constituencies[289]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_290 :
    constituencies[290]? = some (13, 0, 0, false) ∧
    13 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_291 :
    constituencies[291]? = some (14, 0, 0, false) ∧
    14 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_292 :
    constituencies[292]? = some (14, 2, 0, false) ∧
    14 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_293 :
    constituencies[293]? = some (15, 2, 0, false) ∧
    15 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_294 :
    constituencies[294]? = some (15, 2, 0, false) ∧
    15 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_295 :
    constituencies[295]? = some (16, 2, 1097206, true) ∧
    16 < 36 ∧ 2 ≤ 2 ∧
    1097206 * 2 * 1000 / 1097206 = 2000 := by decide

theorem pc_296 :
    constituencies[296]? = some (17, 0, 1978502, true) ∧
    17 < 36 ∧ 0 ≤ 2 ∧
    1978502 * 2 * 1000 / 1978502 = 2000 := by decide

theorem pc_297 :
    constituencies[297]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_298 :
    constituencies[298]? = some (18, 2, 0, false) ∧
    18 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_299 :
    constituencies[299]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_300 :
    constituencies[300]? = some (18, 2, 0, false) ∧
    18 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_301 :
    constituencies[301]? = some (18, 2, 0, false) ∧
    18 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_302 :
    constituencies[302]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_303 :
    constituencies[303]? = some (18, 1, 0, false) ∧
    18 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_304 :
    constituencies[304]? = some (18, 1, 0, false) ∧
    18 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_305 :
    constituencies[305]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_306 :
    constituencies[306]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_307 :
    constituencies[307]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_308 :
    constituencies[308]? = some (18, 2, 0, false) ∧
    18 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_309 :
    constituencies[309]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_310 :
    constituencies[310]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_311 :
    constituencies[311]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_312 :
    constituencies[312]? = some (18, 1, 0, false) ∧
    18 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_313 :
    constituencies[313]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_314 :
    constituencies[314]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_315 :
    constituencies[315]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_316 :
    constituencies[316]? = some (18, 0, 0, false) ∧
    18 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_317 :
    constituencies[317]? = some (18, 2, 0, false) ∧
    18 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_318 :
    constituencies[318]? = some (35, 0, 1247953, true) ∧
    35 < 36 ∧ 0 ≤ 2 ∧
    1247953 * 2 * 1000 / 1247953 = 2000 := by decide

theorem pc_319 :
    constituencies[319]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_320 :
    constituencies[320]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_321 :
    constituencies[321]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_322 :
    constituencies[322]? = some (19, 1, 0, false) ∧
    19 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_323 :
    constituencies[323]? = some (19, 1, 0, false) ∧
    19 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_324 :
    constituencies[324]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_325 :
    constituencies[325]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_326 :
    constituencies[326]? = some (19, 1, 0, false) ∧
    19 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_327 :
    constituencies[327]? = some (19, 1, 0, false) ∧
    19 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_328 :
    constituencies[328]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_329 :
    constituencies[329]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_330 :
    constituencies[330]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_331 :
    constituencies[331]? = some (19, 0, 0, false) ∧
    19 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_332 :
    constituencies[332]? = some (20, 1, 0, false) ∧
    20 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_333 :
    constituencies[333]? = some (20, 1, 0, false) ∧
    20 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_334 :
    constituencies[334]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_335 :
    constituencies[335]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_336 :
    constituencies[336]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_337 :
    constituencies[337]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_338 :
    constituencies[338]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_339 :
    constituencies[339]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_340 :
    constituencies[340]? = some (20, 1, 0, false) ∧
    20 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_341 :
    constituencies[341]? = some (20, 1, 0, false) ∧
    20 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_342 :
    constituencies[342]? = some (20, 2, 0, false) ∧
    20 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_343 :
    constituencies[343]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_344 :
    constituencies[344]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_345 :
    constituencies[345]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_346 :
    constituencies[346]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_347 :
    constituencies[347]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_348 :
    constituencies[348]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_349 :
    constituencies[349]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_350 :
    constituencies[350]? = some (20, 2, 0, false) ∧
    20 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_351 :
    constituencies[351]? = some (20, 2, 0, false) ∧
    20 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_352 :
    constituencies[352]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_353 :
    constituencies[353]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_354 :
    constituencies[354]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_355 :
    constituencies[355]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_356 :
    constituencies[356]? = some (20, 0, 0, false) ∧
    20 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_357 :
    constituencies[357]? = some (21, 0, 610577, true) ∧
    21 < 36 ∧ 0 ≤ 2 ∧
    610577 * 2 * 1000 / 610577 = 2000 := by decide

theorem pc_358 :
    constituencies[358]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_359 :
    constituencies[359]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_360 :
    constituencies[360]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_361 :
    constituencies[361]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_362 :
    constituencies[362]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_363 :
    constituencies[363]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_364 :
    constituencies[364]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_365 :
    constituencies[365]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_366 :
    constituencies[366]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_367 :
    constituencies[367]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_368 :
    constituencies[368]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_369 :
    constituencies[369]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_370 :
    constituencies[370]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_371 :
    constituencies[371]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_372 :
    constituencies[372]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_373 :
    constituencies[373]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_374 :
    constituencies[374]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_375 :
    constituencies[375]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_376 :
    constituencies[376]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_377 :
    constituencies[377]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_378 :
    constituencies[378]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_379 :
    constituencies[379]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_380 :
    constituencies[380]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_381 :
    constituencies[381]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_382 :
    constituencies[382]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_383 :
    constituencies[383]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_384 :
    constituencies[384]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_385 :
    constituencies[385]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_386 :
    constituencies[386]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_387 :
    constituencies[387]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_388 :
    constituencies[388]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_389 :
    constituencies[389]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_390 :
    constituencies[390]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_391 :
    constituencies[391]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_392 :
    constituencies[392]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_393 :
    constituencies[393]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_394 :
    constituencies[394]? = some (22, 1, 0, false) ∧
    22 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_395 :
    constituencies[395]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_396 :
    constituencies[396]? = some (22, 0, 0, false) ∧
    22 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_397 :
    constituencies[397]? = some (23, 2, 0, false) ∧
    23 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_398 :
    constituencies[398]? = some (23, 1, 0, false) ∧
    23 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_399 :
    constituencies[399]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_400 :
    constituencies[400]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_401 :
    constituencies[401]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_402 :
    constituencies[402]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_403 :
    constituencies[403]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_404 :
    constituencies[404]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_405 :
    constituencies[405]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_406 :
    constituencies[406]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_407 :
    constituencies[407]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_408 :
    constituencies[408]? = some (23, 1, 0, false) ∧
    23 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_409 :
    constituencies[409]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_410 :
    constituencies[410]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_411 :
    constituencies[411]? = some (23, 1, 0, false) ∧
    23 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_412 :
    constituencies[412]? = some (23, 2, 0, false) ∧
    23 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_413 :
    constituencies[413]? = some (23, 0, 0, false) ∧
    23 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_414 :
    constituencies[414]? = some (24, 0, 0, false) ∧
    24 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_415 :
    constituencies[415]? = some (24, 2, 0, false) ∧
    24 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_416 :
    constituencies[416]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_417 :
    constituencies[417]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_418 :
    constituencies[418]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_419 :
    constituencies[419]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_420 :
    constituencies[420]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_421 :
    constituencies[421]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_422 :
    constituencies[422]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_423 :
    constituencies[423]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_424 :
    constituencies[424]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_425 :
    constituencies[425]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_426 :
    constituencies[426]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_427 :
    constituencies[427]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_428 :
    constituencies[428]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_429 :
    constituencies[429]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_430 :
    constituencies[430]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_431 :
    constituencies[431]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_432 :
    constituencies[432]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_433 :
    constituencies[433]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_434 :
    constituencies[434]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_435 :
    constituencies[435]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_436 :
    constituencies[436]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_437 :
    constituencies[437]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_438 :
    constituencies[438]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_439 :
    constituencies[439]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_440 :
    constituencies[440]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_441 :
    constituencies[441]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_442 :
    constituencies[442]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_443 :
    constituencies[443]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_444 :
    constituencies[444]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_445 :
    constituencies[445]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_446 :
    constituencies[446]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_447 :
    constituencies[447]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_448 :
    constituencies[448]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_449 :
    constituencies[449]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_450 :
    constituencies[450]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_451 :
    constituencies[451]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_452 :
    constituencies[452]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_453 :
    constituencies[453]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_454 :
    constituencies[454]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_455 :
    constituencies[455]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_456 :
    constituencies[456]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_457 :
    constituencies[457]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_458 :
    constituencies[458]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_459 :
    constituencies[459]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_460 :
    constituencies[460]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_461 :
    constituencies[461]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_462 :
    constituencies[462]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_463 :
    constituencies[463]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_464 :
    constituencies[464]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_465 :
    constituencies[465]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_466 :
    constituencies[466]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_467 :
    constituencies[467]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_468 :
    constituencies[468]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_469 :
    constituencies[469]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_470 :
    constituencies[470]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_471 :
    constituencies[471]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_472 :
    constituencies[472]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_473 :
    constituencies[473]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_474 :
    constituencies[474]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_475 :
    constituencies[475]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_476 :
    constituencies[476]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_477 :
    constituencies[477]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_478 :
    constituencies[478]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_479 :
    constituencies[479]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_480 :
    constituencies[480]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_481 :
    constituencies[481]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_482 :
    constituencies[482]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_483 :
    constituencies[483]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_484 :
    constituencies[484]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_485 :
    constituencies[485]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_486 :
    constituencies[486]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_487 :
    constituencies[487]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_488 :
    constituencies[488]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_489 :
    constituencies[489]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_490 :
    constituencies[490]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_491 :
    constituencies[491]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_492 :
    constituencies[492]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_493 :
    constituencies[493]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_494 :
    constituencies[494]? = some (25, 0, 0, false) ∧
    25 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_495 :
    constituencies[495]? = some (25, 1, 0, false) ∧
    25 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_496 :
    constituencies[496]? = some (26, 0, 0, false) ∧
    26 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_497 :
    constituencies[497]? = some (26, 0, 0, false) ∧
    26 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_498 :
    constituencies[498]? = some (26, 1, 0, false) ∧
    26 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_499 :
    constituencies[499]? = some (26, 0, 0, false) ∧
    26 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_500 :
    constituencies[500]? = some (26, 0, 0, false) ∧
    26 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_501 :
    constituencies[501]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_502 :
    constituencies[502]? = some (27, 2, 0, false) ∧
    27 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_503 :
    constituencies[503]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_504 :
    constituencies[504]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_505 :
    constituencies[505]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_506 :
    constituencies[506]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_507 :
    constituencies[507]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_508 :
    constituencies[508]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_509 :
    constituencies[509]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_510 :
    constituencies[510]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_511 :
    constituencies[511]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_512 :
    constituencies[512]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_513 :
    constituencies[513]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_514 :
    constituencies[514]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_515 :
    constituencies[515]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_516 :
    constituencies[516]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_517 :
    constituencies[517]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_518 :
    constituencies[518]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_519 :
    constituencies[519]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_520 :
    constituencies[520]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_521 :
    constituencies[521]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_522 :
    constituencies[522]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_523 :
    constituencies[523]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_524 :
    constituencies[524]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_525 :
    constituencies[525]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_526 :
    constituencies[526]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_527 :
    constituencies[527]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_528 :
    constituencies[528]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_529 :
    constituencies[529]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_530 :
    constituencies[530]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_531 :
    constituencies[531]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_532 :
    constituencies[532]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_533 :
    constituencies[533]? = some (27, 2, 0, false) ∧
    27 < 36 ∧ 2 ≤ 2 := by decide

theorem pc_534 :
    constituencies[534]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_535 :
    constituencies[535]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_536 :
    constituencies[536]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_537 :
    constituencies[537]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_538 :
    constituencies[538]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_539 :
    constituencies[539]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_540 :
    constituencies[540]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

theorem pc_541 :
    constituencies[541]? = some (27, 1, 0, false) ∧
    27 < 36 ∧ 1 ≤ 2 := by decide

theorem pc_542 :
    constituencies[542]? = some (27, 0, 0, false) ∧
    27 < 36 ∧ 0 ≤ 2 := by decide

end Parisiman
