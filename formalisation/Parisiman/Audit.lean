import Parisiman.Basic
import Parisiman.Checks
import Parisiman.Counterfactual
import Parisiman.Constituencies

/-! Axiom audit: printed at build time.  Expected: only
Lean's standard axioms (propext, Classical.choice,
Quot.sound) or none; never sorryAx. -/

namespace Parisiman

#print axioms inc_bound
#print axioms inc_even
#print axioms thirdNearest_bound
#print axioms proportionNearest_bound
#print axioms scaledReserved_bound
#print axioms ceiling_full_forces_split
#print axioms share_deviation_bound
#print axioms rajasthan_integral_multiple_conflict
#print axioms scenario_ceil_total
#print axioms scenario_floor_total
#print axioms scenario_nearest_half_even_total
#print axioms gov816_total
#print axioms gov816_not_uniform_rule
#print axioms gov816_not_any_rounding
#print axioms ceiling850_breaches_states_ceiling
#print axioms integral_multiple_incompatible_ceil
#print axioms cf_largest_remainder_816_verified
#print axioms cf_dhondt_jefferson_816_verified
#print axioms constituencies_count
#print axioms alabama_paradox_witness

end Parisiman
