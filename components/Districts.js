'use client';
import { useEffect, useMemo, useState } from 'react';
import { SCENARIOS, fmt } from '../lib/compute';

// District + growth layer. Census-2011 figures are plain; every projected
// figure carries the word ESTIMATE, a dashed badge and hatched ground, so
// an estimate is never presented in the same dress as a census fact.
// Implied seats are population-share arithmetic — districts do not own
// seats, and no district is promised a whole number under any scenario.

// Assembly +50% reading shown alongside each Lok Sabha scenario: the
// matching rounding rule where one exists, halves-up (ceil) otherwise.
const ASM_FOR = {
  today: 'today', gov816: 'ceil', prs824: 'ceil', floor805: 'floor',
  halfeven821: 'halfeven', ceiling850: 'ceil', counterfactual: 'ceil',
};
const ASM_LABEL = { today: 'today', ceil: '+50%, halves up', floor: '+50%, halves down', halfeven: '+50%, half-even' };

const dec = (v, dp = 3) => (v == null ? '—' : v.toFixed(dp));
const signed = (v, dp = 3) => (v == null ? '—' : `${v >= 0 ? '+' : '−'}${Math.abs(v).toFixed(dp)}`);
const range = (r) => (r ? `${fmt(r[0])}–${fmt(r[1])}` : '—');
const bn = (v) => (v == null ? '—' : `${(v / 1e9).toFixed(3)} bn`);
const theorem = (i) => `dist_${String(i).padStart(3, '0')}`;

function StatusBadge({ status }) {
  return <span className={`badge ${status === 'EXACT' ? 'exact' : status === 'PARTIAL' ? 'partial' : ''}`}>{status}</span>;
}
function EstimateBadge() {
  return <span className="badge estimate">ESTIMATE</span>;
}

export default function Districts() {
  const [data, setData] = useState(null);
  const [scenario, setScenario] = useState('gov816');
  const [query, setQuery] = useState('');
  const [stateFilter, setStateFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('');
  const [sort, setSort] = useState({ key: 'lsInc', dir: -1 });
  const [selected, setSelected] = useState(null); // district record

  useEffect(() => {
    fetch('/data/districts.json').then((r) => r.json()).catch(() => null).then((d) => {
      setData(d);
      // Default detail: the largest implied increase under gov816 (Thane).
      const top = d?.headlines?.topIncreaseGov816?.[0];
      const rec = d?.districts?.find((x) => x.d === top?.d && x.s === top?.s) || d?.districts?.[0];
      if (rec) setSelected(rec);
    });
  }, []);

  const scenIdx = data ? data.scenarios.indexOf(scenario) : 1;
  const asmIdx = data ? data.assemblyScenarios.indexOf(ASM_FOR[scenario]) : 1;
  const scen = SCENARIOS.find((s) => s.id === scenario);

  const rows = useMemo(() => {
    if (!data?.districts) return [];
    const q = query.trim().toLowerCase();
    const val = (d, key) => {
      switch (key) {
        case 'd': return d.d.toLowerCase();
        case 's': return d.s.toLowerCase();
        case 'pop2011': return d.pop2011 ?? -1;
        case 'status': return d.status;
        case 'lsToday': return d.ls[0] ?? -1;
        case 'lsScen': return d.ls[scenIdx] ?? -1;
        case 'lsInc': return (d.ls[scenIdx] ?? 0) - (d.ls[0] ?? 0);
        case 'asmToday': return d.asmSeats?.[0] ?? -1;
        case 'asmScen': return d.asmSeats?.[asmIdx] ?? -1;
        case 'asmInc': return d.asmSeats ? d.asmSeats[asmIdx] - d.asmSeats[0] : -1;
        case 'est26': return d.est26?.[0] ?? -1;
        default: return 0;
      }
    };
    return data.districts
      .filter((d) => (!q || d.d.toLowerCase().includes(q) || d.s.toLowerCase().includes(q))
        && (!stateFilter || d.s === stateFilter)
        && (!statusFilter || d.status === statusFilter))
      .sort((a, b) => {
        const va = val(a, sort.key), vb = val(b, sort.key);
        const cmp = typeof va === 'string' ? va.localeCompare(vb) : va - vb;
        return cmp * sort.dir || a.d.localeCompare(b.d);
      });
  }, [data, query, stateFilter, statusFilter, sort, scenIdx, asmIdx]);

  if (!data) return <p className="label">Loading the districts…</p>;
  if (!data.districts?.length) return <p className="label">District layer is being ingested — see method note.</p>;

  const h = data.headlines || {};
  const states = [...new Set(data.districts.map((d) => d.s))].sort();
  const statusTally = data.districts.reduce((a, d) => ((a[d.status] = (a[d.status] || 0) + 1), a), {});
  const sortBy = (key) => setSort((s) => ({ key, dir: s.key === key ? -s.dir : (key === 'd' || key === 's' || key === 'status' ? 1 : -1) }));
  const Th = ({ k, children, n }) => (
    <th className={n ? 'n' : ''} aria-sort={sort.key === k ? (sort.dir > 0 ? 'ascending' : 'descending') : undefined}>
      <button type="button" className="sort" onClick={() => sortBy(k)}>
        {children}{sort.key === k ? (sort.dir > 0 ? ' ↑' : ' ↓') : ''}
      </button>
    </th>
  );
  const sel = selected;

  return (
    <div>
      <div className="numbers">
        <div><span className="bignum">{fmt(data.districts.length)}</span><p>Census-2011 districts, every one reconciled to the official PCA state totals — delta zero</p></div>
        <div><span className="bignum">{h.pcDerived2011 ? h.pcDerived2011.ratio.toFixed(2) : '—'}×</span><p>most-to-least populous constituency, 2011 derived populations under the frozen 543</p></div>
        <div><span className="bignum">{fmt(h.nationalNorm2011)}</span><p>people per Lok Sabha seat, 2011 national norm (1,210,854,977 / 543)</p></div>
        <div><span className="bignum" style={{ fontSize: 'clamp(30px, 3.1vw, 46px)', paddingTop: 10 }}>{h.estimate2026 ? `${bn(h.estimate2026[0])}–${bn(h.estimate2026[1])}` : '—'}</span><p><EstimateBadge /> national population 2026, mechanical bracket — it overshoots GoI and UN series, stated below</p></div>
      </div>

      <div className="switcher" role="group" aria-label="District scenario">
        {SCENARIOS.map((s) => (
          <button key={s.id} aria-pressed={scenario === s.id} onClick={() => setScenario(s.id)}>{s.label}</button>
        ))}
      </div>
      <p className="rule-line">
        Implied seats are population-share arithmetic: district population × state seats ÷
        state population (district-sum basis). A district at 2.400 implied seats is a district
        whose 2011 population is 2.4 times its state's people-per-seat norm — not a promise
        of seats, and not a boundary. Assembly figures move on the matching rounding reading
        ({ASM_LABEL[ASM_FOR[scenario]]} for {scen.short}); the ten districts of the five
        no-legislature UTs have no assembly figure at all, shown as —, never zero.
        Largest implied Lok Sabha increases under Government 816:{' '}
        {(h.topIncreaseGov816 || []).slice(0, 3).map((t, i) => (
          <span key={t.d}>{i > 0 ? ' · ' : ''}<strong>{t.d}</strong> ({t.s}) {signed(t.inc)}</span>
        ))}.
      </p>

      <div className="search-row">
        <label><span className="label">Search district or state</span>
          <input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="e.g. Thane, Khammam, Gurgaon" />
        </label>
        <label><span className="label">State / UT</span>
          <select value={stateFilter} onChange={(e) => setStateFilter(e.target.value)}>
            <option value="">All 36</option>
            {states.map((s) => <option key={s} value={s}>{s}</option>)}
          </select>
        </label>
        <label><span className="label">Mapping status</span>
          <select value={statusFilter} onChange={(e) => setStatusFilter(e.target.value)}>
            <option value="">EXACT · MODELLED · PARTIAL</option>
            {['EXACT', 'MODELLED', 'PARTIAL'].map((s) => <option key={s} value={s}>{s} ({fmt(statusTally[s] || 0)})</option>)}
          </select>
        </label>
        <span className="label" aria-live="polite">{fmt(rows.length)} of {fmt(data.districts.length)} districts</span>
      </div>

      <div className="district-grid">
        <div className="district-scroll table-scroll">
          <table className="account">
            <thead><tr>
              <Th k="d">District</Th><Th k="s">State / UT</Th>
              <Th k="pop2011" n>Pop. 2011</Th><Th k="status">Status</Th>
              <Th k="lsToday" n>LS today</Th><Th k="lsScen" n>LS ({scen.short})</Th><Th k="lsInc" n>Increase</Th>
              <Th k="asmToday" n>Asm. today</Th><Th k="asmScen" n>Asm. ({scen.short})</Th><Th k="asmInc" n>Increase</Th>
              <Th k="est26" n>ESTIMATE 2026</Th>
            </tr></thead>
            <tbody>
              {rows.map((d) => (
                <tr key={d.i} className={sel && sel.i === d.i ? 'selected' : ''}
                  onClick={() => setSelected(d)} tabIndex={0}
                  onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); setSelected(d); } }}>
                  <td>{d.d}</td><td>{d.s}</td>
                  <td className="n">{fmt(d.pop2011)}</td>
                  <td><StatusBadge status={d.status} /></td>
                  <td className="n">{dec(d.ls[0])}</td>
                  <td className="n"><strong>{dec(d.ls[scenIdx])}</strong></td>
                  <td className="n">{signed(d.ls[scenIdx] - d.ls[0])}</td>
                  <td className="n">{d.asmSeats ? dec(d.asmSeats[0], 2) : '—'}</td>
                  <td className="n">{d.asmSeats ? <strong>{dec(d.asmSeats[asmIdx], 2)}</strong> : '—'}</td>
                  <td className="n">{d.asmSeats ? signed(d.asmSeats[asmIdx] - d.asmSeats[0], 2) : '—'}</td>
                  <td className="n est-cell">{range(d.est26)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <aside className="panel district-panel" aria-live="polite">
          {sel ? (<>
            <span className="label">District · {theorem(sel.i)}</span>
            <h3>{sel.d}</h3>
            <p className="meta">{sel.s} · <StatusBadge status={sel.status} /> mapping
              {sel.asm ? '' : ' · no legislative assembly (UT)'}</p>
            <dl className="facts">
              <dt>Population 2011</dt><dd>{fmt(sel.pop2011)} (Census 2011 district)</dd>
              <dt>Population 2001</dt>
              <dd>{fmt(sel.pop2001)}{sel.unit
                ? <> — comparable unit “{sel.unit}”, whose 2011 population was {fmt(sel.pop2011Unit)}; this district is part of that unit, so the 2001 figure is the unit's, not the district's alone</>
                : ' (same boundaries)'}</dd>
              <dt>Growth 2001–11</dt>
              <dd>{sel.growth == null ? '—' : `${sel.growth >= 0 ? '+' : '−'}${Math.abs(sel.growth).toFixed(2)}%`} per decade
                {sel.comparability === 'NON-COMPARABLE-flagged'
                  ? ' — NON-COMPARABLE unit: state decadal growth substituted and flagged, not computed for this district'
                  : ` (${sel.boundary} boundaries)`}
                {sel.flags ? <> · <span className="mono">{sel.flags}</span></> : null}</dd>
              <dt>ESTIMATE 2026</dt>
              <dd><span className="est">{range(sel.est26)}</span> <EstimateBadge /></dd>
              <dt>ESTIMATE 2029</dt>
              <dd><span className="est">{range(sel.est29)}</span> <EstimateBadge /></dd>
              <dt>Feeds (PCs)</dt><dd>{sel.pcs.length ? sel.pcs.join(' · ') : '—'}</dd>
              <dt>Feeds (ACs)</dt><dd>{sel.acs == null ? '—' : `${fmt(sel.acs)} assembly constituencies attributed`}</dd>
              <dt>Mapping method</dt><dd>{data.methods?.[sel.method] || '—'}</dd>
              {sel.notes ? <><dt>Note</dt><dd>{sel.notes}</dd></> : null}
              <dt>Implied LS seats</dt>
              <dd>{dec(sel.ls[0])} today → <strong>{dec(sel.ls[scenIdx])}</strong> under {scen.short}
                {' '}({signed(sel.ls[scenIdx] - sel.ls[0])})</dd>
              <dt>Implied Assembly</dt>
              <dd>{sel.asmSeats
                ? <>{dec(sel.asmSeats[0], 2)} today → <strong>{dec(sel.asmSeats[asmIdx], 2)}</strong>
                    {' '}({ASM_LABEL[ASM_FOR[scenario]]}, {signed(sel.asmSeats[asmIdx] - sel.asmSeats[0], 2)})</>
                : '— no assembly in this UT; null, not zero'}</dd>
              <dt>Lean theorem</dt><dd className="mono">Parisiman.{theorem(sel.i)}</dd>
            </dl>
            <p style={{ fontSize: 16 }}>
              The estimate range is a mechanical bracket: 2001–2011 growth compounded
              forward, once constant and once damped by the state's fertility decline.
              It models no migration. Read the district's share, not the level — the
              national bracket overshoots published GoI/UN projections, as stated below.
            </p>
          </>) : (<>
            <span className="label">Detail</span>
            <h3>Click a district</h3>
            <p className="meta">All {fmt(data.districts.length)} Census-2011 districts are in the table.
            Click one for its 2001–2011 growth, ESTIMATE 2026/2029 range, the constituencies
            it feeds, and its implied seats in both legislatures.</p>
          </>)}
        </aside>
      </div>

      <GrowthBlock h={h} statusTally={statusTally} districts={data.districts.length} />
    </div>
  );
}

function GrowthBlock({ h, statusTally, districts }) {
  const pc = h.pcDerived2011, sn = h.stateNorm2011, ac = h.acDerived2011;
  const dev = pc?.deviation;
  return (
    <div>
      <h3 style={{ fontSize: 30, fontWeight: 400, margin: '52px 0 6px' }}>
        How uneven is the frozen 543?
      </h3>
      <p className="rule-line" style={{ maxWidth: '78ch' }}>
        State shares have been frozen since the 1971 Census; within states, boundaries were
        last equalised on 2001 populations (2011 for J&amp;K, 2023 for Assam). Derived
        constituency populations — district populations allocated by assembly-constituency
        share, EXACT where a district lies wholly in one constituency — measure what that
        freeze now contains. The +50% rule shrinks every ratio by the same factor, so it
        preserves this unevenness exactly; it does not repair it.
      </p>
      {pc && sn && (
        <div className="cols" style={{ marginTop: 18 }}>
          <div>
            <span className="label">Constituency basis · 2011 derived</span>
            <h3>{pc.ratio.toFixed(2)}× from least to most</h3>
            <p>
              Derived populations run from {fmt(pc.min)} to {fmt(pc.max)} people per seat,
              median {fmt(pc.median)}, against a national norm of {fmt(h.nationalNorm2011)}.
              {dev && <> The most populous seat sits {Math.abs(dev.max).toFixed(1)}% above the
              norm, the least {Math.abs(dev.min).toFixed(1)}% below it;{' '}
              {fmt(dev.pcs_more_than_10pct_above_norm)} constituencies are more than 10% above
              the norm and {fmt(dev.pcs_more_than_10pct_below_norm)} more than 10% below;
              {' '}{fmt(dev.pcs_more_than_25pct_above_norm)} and {fmt(dev.pcs_more_than_25pct_below_norm)} beyond
              25%. The bottom of the range is small-UT exact seats; the top is modelled and
              carries the allocation caveat.</>}
            </p>
          </div>
          <div>
            <span className="label">State-norm basis · 2011 exact</span>
            <h3>{sn.ratio.toFixed(2)}× between states</h3>
            <p>
              State population over today's seats runs from {fmt(sn.min)} ({sn.minState}) to{' '}
              {fmt(sn.max)} ({sn.maxState}) people per seat; the seat-weighted median state
              norm is {fmt(sn.medianSeatWeighted)}. This is the 1971 freeze in one ratio:
              a vote's population weight differs by state before any boundary is drawn.
              {ac && <> Assembly constituencies are wider still: {fmt(ac.n)} territorial ACs
              from {fmt(ac.min)} to {fmt(ac.max)} derived people, {ac.ratio.toFixed(2)}×,
              median {fmt(ac.median)} — modelled allocations in almost every case, so read
              extremes as allocation artefacts first, demography second.</>}
            </p>
          </div>
          <div>
            <span className="label">ESTIMATE 2026 · people per seat</span>
            <h3><span className="est">{range(h.ppsEstimate2026?.today)}</span></h3>
            <p>
              <EstimateBadge /> Under the frozen 543, estimated 2026 population implies{' '}
              <span className="est">{range(h.ppsEstimate2026?.today)}</span> people per seat;
              under Government 816, <span className="est">{range(h.ppsEstimate2026?.gov816)}</span>.
              Fifty per cent more seats more than offsets estimated growth since 2011 in
              people-per-seat terms — arithmetic on estimate inputs whose national level
              overshoots, so the true offsets run larger in the same directions.
            </p>
          </div>
        </div>
      )}

      {pc && (
        <div className="cols">
          <div>
            <span className="label">Most populous constituencies · 2011 derived</span>
            <div className="table-scroll"><table className="account">
              <thead><tr><th>Constituency</th><th>State</th><th>Status</th><th className="n">People / seat</th></tr></thead>
              <tbody>{pc.most.map((r) => (
                <tr key={r.pc_id}><td>{r.pc}</td><td>{r.state}</td>
                  <td><StatusBadge status={r.status} /></td><td className="n">{fmt(r.population)}</td></tr>
              ))}</tbody>
            </table></div>
          </div>
          <div>
            <span className="label">Least populous constituencies · 2011 derived</span>
            <div className="table-scroll"><table className="account">
              <thead><tr><th>Constituency</th><th>State</th><th>Status</th><th className="n">People / seat</th></tr></thead>
              <tbody>{pc.least.map((r) => (
                <tr key={r.pc_id}><td>{r.pc}</td><td>{r.state}</td>
                  <td><StatusBadge status={r.status} /></td><td className="n">{fmt(r.population)}</td></tr>
              ))}</tbody>
            </table></div>
          </div>
        </div>
      )}

      <div className="cols">
        <div>
          <span className="label">Estimate method</span>
          <h3>A bracket, not a forecast</h3>
          <p>
            Each district's 2001–2011 decadal growth — on comparable boundaries, split
            districts aggregated back to their 2001 parent — is compounded forward two ways:
            constant, and damped by the state's SRS total-fertility decline between
            2009–11 and 2019–21. Low and high are the two paths, for 2026 (1.5 decades
            from Census 2011) and 2029 (1.8). Forty-six districts in non-comparable units
            carry substituted state growth, flagged in their detail panel; twenty-two
            shrank over 2001–2011 and twenty grew over 40% a decade, both flagged.
          </p>
        </div>
        <div>
          <span className="label">Migration caveat · overshoot honesty</span>
          <h3>It overshoots, and says so</h3>
          <p>
            Neither path models migration, mortality or age structure. District growth in
            2001–2011 was often migration-led — Gurgaon, Bangalore, Rangareddi, Daman,
            Yanam all above 40% a decade — so extrapolation overstates receiving districts
            and understates sending regions. Nationally the bracket (
            <span className="est">{range(h.estimate2026)}</span> for 2026,{' '}
            <span className="est">{range(h.estimate2029)}</span> for 2029, <EstimateBadge />)
            overshoots both the Government of India Technical Group projection
            (1,425,908,000 for 1 March 2026) and UN World Population Prospects 2024
            (1,476,625,576 for 1 July 2026; 1,513,423,731 for 2029). Do not use these
            national totals in place of the GoI/UN series; use the district distribution,
            labelled ESTIMATE.
          </p>
        </div>
        <div>
          <span className="label">Mapping status · Khammam basis</span>
          <h3>{fmt(statusTally.EXACT || 0)} exact, {fmt(statusTally.MODELLED || 0)} modelled, {fmt(statusTally.PARTIAL || 0)} partial</h3>
          <p>
            Of {fmt(districts)} districts, {fmt(statusTally.EXACT || 0)} lie wholly in one
            constituency (confirmed against DataMeet Census-2011 district polygons);
            {' '}{fmt(statusTally.MODELLED || 0)} split across constituencies and are allocated
            by assembly-constituency count share; {fmt(statusTally.PARTIAL || 0)} have a
            polygon-overlay feed the AC table does not attribute, stated per district.
            Derived constituency populations inherit the status: 57 EXACT, 486 MODELLED,
            summing exactly to 1,210,854,977. District implied seats use the district-sum
            population basis, so they sum exactly to each state's seats; for Andhra Pradesh
            and Telangana that basis differs from the state layer by the 190,304 people of
            the 327 Khammam villages transferred in 2014 — whole 2011 districts cannot
            split Khammam, and the difference is a basis note, not an error in either layer.
          </p>
        </div>
      </div>
    </div>
  );
}
