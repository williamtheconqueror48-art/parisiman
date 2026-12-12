// PARISIMAN seat arithmetic. Pure functions, shared by ingestion checks
// and the browser. Every rule here is stated on the page next to its
// numbers; where the 2026 Acts are silent (half-seats), both readings
// are computed and labelled — never silently chosen.

export const ceilDiv = (a, b) => Math.ceil(a / b);

// 50% increase, halves rounded UP: ceil(3s/2). National total 824.
export const halvesUp = (s) => Math.ceil((3 * s) / 2);
// 50% increase, halves rounded DOWN: floor(3s/2). National total 805.
export const halvesDown = (s) => Math.floor((3 * s) / 2);
// Government figure 816: the Law Minister's reported state-wise list
// (28 Nov 2026), ingested from law/law.json seat_scenarios.government.
// It rounds some half-seats down (MP 43.5->43), holds DNHDD at 2 and
// three single-seat UTs at 1, while raising other single-seat units to
// 2. No stated principle reconciles it with "+50% in each State/UT";
// the Acts state no rounding rule — the Commission decides. This
// fallback (halves up, single-seat frozen) only runs if law.json is
// absent; it reproduces the total, not the reported distribution.
export const gov816 = (s) => (s <= 1 ? s : Math.ceil((3 * s) / 2));
// Half-seats to even (banker's rounding): 821. Proved total in Lean.
export const halvesEven = (s) => {
  const x = 1.5 * s, f = Math.floor(x);
  return x - f === 0.5 ? (f % 2 === 0 ? f : f + 1) : Math.round(x);
};

// Women's reservation: "as nearly as may be, one-third" (Arts.330A/
// 332A; Delimitation Act s.8(c)) — nearest whole seat, halves up.
// Includes SC/ST women within SC/ST seats. Tie-breaking at exactly
// .5 is unspecified in the Acts; flagged on the page.
export const womenSeats = (seats) => Math.round(seats / 3);
export const womenInReserved = (reserved) => Math.round(reserved / 3);

// SC/ST reserved seats scale with the house, preserving today's
// reserved share within the state, rounded to nearest (halves up).
export const scaleReserved = (reservedNow, seatsNow, seatsNew) =>
  seatsNow === 0 ? 0 : Math.round((reservedNow * seatsNew) / seatsNow);

// Largest-remainder apportionment of `total` seats by population,
// minimum 1 seat per state/UT (constitutional floor for representation).
export function apportionByPop(states, total) {
  const pop = states.reduce((a, s) => a + (s.pop2011 || 0), 0);
  const rows = states.map((s) => {
    const quota = pop ? (total * (s.pop2011 || 0)) / pop : 0;
    return { name: s.name, quota, seats: Math.max(1, Math.floor(quota)) };
  });
  let assigned = rows.reduce((a, r) => a + r.seats, 0);
  const byRemainder = [...rows].sort(
    (a, b) => b.quota - Math.floor(b.quota) - (a.quota - Math.floor(a.quota))
  );
  let i = 0;
  while (assigned < total && byRemainder.length) {
    byRemainder[i % byRemainder.length].seats += 1;
    assigned += 1; i += 1;
  }
  while (assigned > total) {
    const cand = [...rows].filter((r) => r.seats > 1)
      .sort((a, b) => (a.quota - Math.floor(a.quota)) - (b.quota - Math.floor(b.quota)))[0];
    if (!cand) break;
    cand.seats -= 1; assigned -= 1;
  }
  return Object.fromEntries(rows.map((r) => [r.name, r.seats]));
}

// Scale today's seat shares to a fixed house size (ceiling 850),
// largest remainder, minimum 1.
export function scaleToTotal(states, total) {
  const now = states.reduce((a, s) => a + s.ls_seats_now, 0);
  const rows = states.map((s) => {
    const quota = (total * s.ls_seats_now) / now;
    return { name: s.name, quota, seats: Math.max(1, Math.floor(quota)) };
  });
  let assigned = rows.reduce((a, r) => a + r.seats, 0);
  const order = [...rows].sort(
    (a, b) => b.quota - Math.floor(b.quota) - (a.quota - Math.floor(a.quota))
  );
  let i = 0;
  while (assigned < total) { order[i % order.length].seats += 1; assigned += 1; i += 1; }
  while (assigned > total) {
    const cand = [...rows].filter((r) => r.seats > 1)
      .sort((a, b) => (a.quota - Math.floor(a.quota)) - (b.quota - Math.floor(b.quota)))[0];
    if (!cand) break;
    cand.seats -= 1; assigned -= 1;
  }
  return Object.fromEntries(rows.map((r) => [r.name, r.seats]));
}

export const SCENARIOS = [
  { id: 'today', label: 'Today · 543', short: 'Today',
    rule: 'The present Lok Sabha: 543 elected seats, state shares frozen on the 1971 Census.' },
  { id: 'gov816', label: 'Government · 816', short: 'Govt 816',
    rule: 'The Law Minister\u2019s reported state-wise list (28 Nov 2026): 816 seats. Some half-seats round down, three single-seat UTs stay at one, DNHDD stays at two. No stated principle reconciles it with \u201c+50% in each State and Union territory\u201d — and the Acts state no rounding rule. REPORTED, not statutory; the Commission decides.' },
  { id: 'prs824', label: 'Halves up · 824', short: 'PRS 824',
    rule: 'Every state/UT up 50% with every half-seat rounded up, including single-seat entities (1 → 2). The PRS-style reading: 824.' },
  { id: 'floor805', label: 'Halves down \u00b7 805', short: 'Halves down 805',
    rule: 'Every state/UT up 50% with every half-seat rounded down: 805. The floor reading \u2014 no one proposes it, but the Acts\u2019 silence permits it, which is the point. Proved: Parisiman.scenario_floor_total.' },
  { id: 'halfeven821', label: 'Half-even \u00b7 821', short: 'Half-even 821',
    rule: 'Half-seats rounded to the nearest even number: 821. A fourth consistent rule the silent Acts neither state nor exclude. Proved: Parisiman.scenario_nearest_half_even_total.' },
  { id: 'ceiling850', label: 'Ceiling · 850', short: 'Ceiling 850',
    rule: 'The constitutional ceiling of 850 (815 States + 35 UTs), filled in today\u2019s proportions by largest remainder. Note: filling it this way breaches the 815 States sub-ceiling \u2014 proved in Lean (Parisiman.ceiling850_breaches_states_ceiling). A bound, not a proposal, and not fillable in present proportions.' },
  { id: 'counterfactual', label: 'Population formula', short: 'By population',
    rule: 'Counterfactual: 816 seats apportioned by 2011 population (largest remainder, minimum 1). What a population formula would do — shown to measure the freeze, not proposed by the Acts.' },
];

// Per-state seats under a scenario. statusScenarios (from the Lean
// formalisation, if landed) override computed values state by state.
export function scenarioSeats(states, scenarioId, statusScenarios) {
  const fromStatus = statusScenarios?.[scenarioId];
  let computed;
  if (scenarioId === 'today') computed = Object.fromEntries(states.map((s) => [s.name, s.ls_seats_now]));
  else if (scenarioId === 'gov816') computed = Object.fromEntries(states.map((s) => [s.name, gov816(s.ls_seats_now)]));
  else if (scenarioId === 'prs824') computed = Object.fromEntries(states.map((s) => [s.name, halvesUp(s.ls_seats_now)]));
  else if (scenarioId === 'floor805') computed = Object.fromEntries(states.map((s) => [s.name, halvesDown(s.ls_seats_now)]));
  else if (scenarioId === 'halfeven821') computed = Object.fromEntries(states.map((s) => [s.name, halvesEven(s.ls_seats_now)]));
  else if (scenarioId === 'ceiling850') computed = scaleToTotal(states, 850);
  else if (scenarioId === 'counterfactual') computed = apportionByPop(states, 816);
  else computed = {};
  if (fromStatus && typeof fromStatus === 'object') {
    const merged = { ...computed };
    const norm = (x) => x.toLowerCase().replace(/[^a-z]/g, '')
      .replace('nctofdelhi', 'delhi').replace('jammuandkashmir', 'jammuandkashmir');
    const byNorm = Object.fromEntries(states.map((s) => [norm(s.name), s.name]));
    for (const [k, v] of Object.entries(fromStatus)) {
      const n = typeof v === 'number' ? v : v?.seats;
      const name = byNorm[norm(k)] || k;
      if (typeof n === 'number' && name in merged) merged[name] = n;
    }
    return merged;
  }
  return computed;
}

export const fmt = (n) =>
  n == null || !isFinite(n) ? '—' : Math.round(n).toLocaleString('en-IN');
export const fmtPop = (n) =>
  n == null ? 'NOT ESTABLISHED' : n.toLocaleString('en-IN');
