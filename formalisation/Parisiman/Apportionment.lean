/-!
# PARISIMAN — apportionment checkers (counterfactual)

Counterfactual, labelled as such: pure 2011-population apportionment
is *not* what the 2026 Acts do (inter-state shares are frozen until
2051).  It is formalised to measure the freeze.

Allocations are computed by the generator (Python, exact fractions)
and *verified* here by kernel `decide` against the characterising
conditions of each method.  The Bool checkers below are the formal
definitions of "is a largest-remainder allocation" etc. for this
project; tie-breaking in the generator is remainder descending, then
population descending, then name ascending.
-/

namespace Parisiman

/-- Largest-remainder (Hamilton) characterisation: allocations sum to
`H`; each unit gets `⌊quota⌋` or `⌊quota⌋+1` where
`quota = weight·H / W`; and any unit rounded up has remainder at
least as large as any unit not rounded up.  Remainders share the
denominator `W`, so numerators `(weight·H) % W` are compared. -/
def lrCheck (weights alloc : List Nat) (H W : Nat) : Bool :=
  alloc.foldl (· + ·) 0 == H &&
  (weights.zip alloc).all (fun (w, a) =>
    let q := w * H / W
    (a == q || a == q + 1) &&
    (weights.zip alloc).all (fun (w2, a2) =>
      let q2 := w2 * H / W
      !(a == q + 1 && a2 == q2) || (w * H % W >= w2 * H % W)))

/-- Largest remainder with a one-seat minimum per unit (the site
convention): base `max 1 ⌊quota⌋`, remaining seats by largest
remainder.  Characterisation: sum `H`; each allocation is base or
base+1; incremented units have remainders at least as large as
non-incremented units. -/
def lrMin1Check (weights alloc : List Nat) (H W : Nat) : Bool :=
  alloc.foldl (· + ·) 0 == H &&
  (weights.zip alloc).all (fun (w, a) =>
    let base := max 1 (w * H / W)
    (a == base || a == base + 1) &&
    (weights.zip alloc).all (fun (w2, a2) =>
      let base2 := max 1 (w2 * H / W)
      !(a == base + 1 && a2 == base2) || (w * H % W >= w2 * H % W)))

/-- D'Hondt (Jefferson) divisor-method characterisation: allocations
sum to `H`, and every unit's next-seat priority `pop/(a+1)` is at
most every unit's last-seat priority `pop/a` (for `a > 0`),
cross-multiplied to Nat.  No minimum seat: small units can get 0. -/
def dhondtCheck (pops alloc : List Nat) (H : Nat) : Bool :=
  alloc.foldl (· + ·) 0 == H &&
  (pops.zip alloc).all (fun (p, a) =>
    (pops.zip alloc).all (fun (p2, a2) =>
      a2 == 0 || p * a2 <= p2 * (a + 1)))

end Parisiman
