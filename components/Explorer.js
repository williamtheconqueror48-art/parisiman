'use client';
import { useEffect, useMemo, useRef, useState } from 'react';
import {
  SCENARIOS, scenarioSeats, womenSeats, womenInReserved, scaleReserved,
  halvesUp, halvesDown, gov816, fmt, fmtPop,
} from '../lib/compute';

const METRICS = [
  { id: 'pps', label: 'People per seat' },
  { id: 'change', label: 'Seat change' },
  { id: 'women', label: "Women's seats" },
  { id: 'scst', label: 'SC/ST reserved' },
];

// Sequential cream -> amber -> deep red; diverging for change.
const SEQ = [[243, 236, 220], [232, 176, 75], [158, 42, 43]];
const DIV = [[47, 93, 140], [243, 236, 220], [158, 42, 43]];
function lerpScale(stops, t) {
  t = Math.max(0, Math.min(1, t));
  const seg = t * (stops.length - 1), i = Math.min(stops.length - 2, Math.floor(seg));
  const f = seg - i;
  const c = stops[i].map((v, k) => Math.round(v + (stops[i + 1][k] - v) * f));
  return `rgb(${c.join(',')})`;
}

export default function Explorer() {
  const [data, setData] = useState(null);
  const [scenario, setScenario] = useState('gov816');
  const [metric, setMetric] = useState('pps');
  const [selected, setSelected] = useState(null); // constituency record
  const [hover, setHover] = useState(null);
  const [tip, setTip] = useState(null);
  const [query, setQuery] = useState('');
  const [formulaState, setFormulaState] = useState('Uttar Pradesh');
  const [view, setView] = useState(null); // {x,y,w,h} viewBox
  const svgRef = useRef(null);
  const pointers = useRef(new Map());
  const drag = useRef(null);

  useEffect(() => {
    Promise.all(['states', 'constituencies', 'map', 'status', 'law', 'pc-derived'].map((n) =>
      fetch(`/data/${n}.json`).then((r) => r.json()).catch(() => null)
    )).then(([states, constituencies, map, status, law, pcDerived]) => {
      setData({ states: states || [], constituencies: constituencies || [], map, status, law, pcDerived });
      if (map?.width) setView({ x: 0, y: 0, w: map.width, h: map.height });
    });
  }, []);

  const statusScenarios = useMemo(() => {
    // Law-reported per-state tables first; Lean status overrides.
    const lawSc = data?.law?.seat_scenarios;
    const base = {};
    if (lawSc?.government?.per_state) base.gov816 = lawSc.government.per_state;
    if (lawSc?.prs?.per_state) base.prs824 = lawSc.prs.per_state;
    const s = data?.status?.site_scenarios || data?.status?.scenarios;
    if (data?.status?.scenarios?.floor?.per_state) base.floor805 = data.status.scenarios.floor.per_state;
    if (data?.status?.scenarios?.nearest_half_even?.per_state) base.halfeven821 = data.status.scenarios.nearest_half_even.per_state;
    if (!s) return Object.keys(base).length ? base : null;
    // Accept {gov816:{State:seats}} or [{id, per_state:{...}}] shapes.
    if (Array.isArray(s)) {
      const out = { ...base };
      for (const sc of s) out[sc.id || sc.rule] = sc.per_state || sc.perState || sc.states;
      return out;
    }
    return { ...base, ...s };
  }, [data]);

  const seats = useMemo(
    () => (data ? scenarioSeats(data.states, scenario, statusScenarios) : {}),
    [data, scenario, statusScenarios]
  );
  const total = Object.values(seats).reduce((a, b) => a + b, 0);
  const stateByName = useMemo(
    () => Object.fromEntries((data?.states || []).map((s) => [s.name, s])), [data]
  );
  const pcById = useMemo(
    () => Object.fromEntries((data?.constituencies || []).map((c) => [String(c.id), c])), [data]
  );
  // Derived constituency populations (district layer): 57 EXACT, 486
  // MODELLED; 2026/2029 ranges are ESTIMATE, labelled as such in the panel.
  const derivedById = useMemo(
    () => Object.fromEntries((data?.pcDerived?.pcs || []).map((c) => [String(c.id), c])), [data]
  );

  // Per-state metric values + colour domain.
  const metricOf = (st) => {
    const now = st.ls_seats_now, nw = seats[st.name] ?? now;
    if (metric === 'pps') return nw ? (st.pop2011 || 0) / nw : 0;
    if (metric === 'change') return now ? (nw - now) / now : 0;
    if (metric === 'women') return nw ? womenSeats(nw) / nw : 0;
    const sc = scaleReserved(st.sc_reserved, now, nw), stt = scaleReserved(st.st_reserved, now, nw);
    return nw ? (sc + stt) / nw : 0;
  };
  const domain = useMemo(() => {
    if (!data) return [0, 1];
    const vals = data.states.map(metricOf).filter((v) => isFinite(v));
    return [Math.min(...vals), Math.max(...vals)];
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data, metric, seats]);
  const fillFor = (stateName) => {
    const st = stateByName[stateName];
    if (!st) return '#ccc';
    const v = metricOf(st), [lo, hi] = domain;
    if (metric === 'change') {
      const m = Math.max(Math.abs(lo), Math.abs(hi), 0.01);
      return lerpScale(DIV, 0.5 + v / (2 * m));
    }
    return lerpScale(SEQ, hi > lo ? (v - lo) / (hi - lo) : 0.5);
  };
  const metricLabel = (st) => {
    const v = metricOf(st);
    if (metric === 'pps') return `${fmt(v)} people per seat`;
    if (metric === 'change') return `${v >= 0 ? '+' : ''}${(v * 100).toFixed(1)}% seats`;
    if (metric === 'women') return `${womenSeats(seats[st.name] ?? st.ls_seats_now)} women's seats (${(v * 100).toFixed(0)}%)`;
    return `${(v * 100).toFixed(0)}% SC/ST reserved`;
  };

  if (!data) return <p className="label">Loading the map…</p>;
  const { states, constituencies, map, status } = data;
  const scen = SCENARIOS.find((s) => s.id === scenario);
  const theorems = status?.theorems;
  const theoremFor = (kw) => {
    if (Array.isArray(theorems)) {
      const t = theorems.find((x) => JSON.stringify(x).toLowerCase().includes(kw));
      return t ? (t.name || t.theorem || JSON.stringify(t)) : null;
    }
    if (theorems && typeof theorems === 'object') {
      const k = Object.keys(theorems).find((x) => x.toLowerCase().includes(kw));
      return k || null;
    }
    return null;
  };

  // ---- pan / zoom ----
  const clampView = (v) => {
    const W = map.width, H = map.height;
    const w = Math.max(W / 14, Math.min(W, v.w)), h = w * H / W;
    return { w, h, x: Math.max(-w * 0.2, Math.min(W - w * 0.8, v.x)), y: Math.max(-h * 0.2, Math.min(H - h * 0.8, v.y)) };
  };
  const zoomBy = (f, cx, cy) => setView((v) => {
    if (!v) return v;
    const px = cx ?? v.x + v.w / 2, py = cy ?? v.y + v.h / 2;
    const w = v.w * f;
    return clampView({ w, h: w * map.height / map.width, x: px - (px - v.x) * f, y: py - (py - v.y) * f });
  });
  const toSvg = (e) => {
    const r = svgRef.current.getBoundingClientRect();
    return { x: view.x + ((e.clientX - r.left) / r.width) * view.w,
             y: view.y + ((e.clientY - r.top) / r.height) * view.h, rx: e.clientX - r.left, ry: e.clientY - r.top };
  };
  const onWheel = (e) => { e.preventDefault(); const p = toSvg(e); zoomBy(e.deltaY > 0 ? 1.18 : 1 / 1.18, p.x, p.y); };
  const onPointerDown = (e) => {
    pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    drag.current = { moved: false, last: { x: e.clientX, y: e.clientY }, pinch: null };
    e.currentTarget.setPointerCapture?.(e.pointerId);
  };
  const onPointerMove = (e) => {
    if (!pointers.current.has(e.pointerId)) return;
    pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    const r = svgRef.current.getBoundingClientRect();
    if (pointers.current.size === 2) {
      const [a, b] = [...pointers.current.values()];
      const d = Math.hypot(a.x - b.x, a.y - b.y);
      if (drag.current.pinch) zoomBy(drag.current.pinch / d);
      drag.current.pinch = d; drag.current.moved = true;
      return;
    }
    const dx = e.clientX - drag.current.last.x, dy = e.clientY - drag.current.last.y;
    if (Math.abs(dx) + Math.abs(dy) > 2) drag.current.moved = true;
    drag.current.last = { x: e.clientX, y: e.clientY };
    if (drag.current.moved) setView((v) => clampView({ ...v, x: v.x - dx / r.width * v.w, y: v.y - dy / r.height * v.h }));
  };
  const onPointerUp = (e) => { pointers.current.delete(e.pointerId); if (drag.current) drag.current.pinch = null; };

  const pick = (path) => {
    if (drag.current?.moved) return;
    const rec = pcById[String(path.id)] || { id: path.id, name: path.name, state: path.state, reserved: path.reserved, pop2011: null, pop_status: 'NOT ESTABLISHED' };
    setSelected(rec);
  };

  const selState = selected ? stateByName[selected.state] : null;
  const searchHits = query.trim()
    ? constituencies.filter((c) => c.name.toLowerCase().includes(query.trim().toLowerCase())).slice(0, 8)
    : [];
  const fs = stateByName[formulaState] || states[0];

  const womenTotal = states.reduce((a, s) => a + womenSeats(seats[s.name] ?? s.ls_seats_now), 0);
  const scTotal = states.reduce((a, s) => a + scaleReserved(s.sc_reserved, s.ls_seats_now, seats[s.name] ?? s.ls_seats_now), 0);
  const stTotal = states.reduce((a, s) => a + scaleReserved(s.st_reserved, s.ls_seats_now, seats[s.name] ?? s.ls_seats_now), 0);

  return (
    <div>
      <div className="switcher" role="group" aria-label="Scenario">
        {SCENARIOS.map((s) => (
          <button key={s.id} aria-pressed={scenario === s.id} onClick={() => setScenario(s.id)}>{s.label}</button>
        ))}
      </div>
      <p className="rule-line"><strong>{scen.label}.</strong> {scen.rule}</p>
      <p className="rule-line mono">
        House {fmt(total)} · women {fmt(womenTotal)} · SC {fmt(scTotal)} · ST {fmt(stTotal)} ·
        {' '}{fmt(states.reduce((a, s) => a + (s.pop2011 || 0), 0) / Math.max(total, 1))} people per seat (2011)
      </p>

      <div className="explorer-grid">
        <div>
          <div className="map-box">
            {map?.paths?.length ? (
              <svg ref={svgRef} viewBox={view ? `${view.x} ${view.y} ${view.w} ${view.h}` : map.viewBox}
                role="img" aria-label={`Map of India's ${map.paths.length} parliamentary constituencies`}
                onWheel={onWheel} onPointerDown={onPointerDown} onPointerMove={onPointerMove}
                onPointerUp={onPointerUp} onPointerCancel={onPointerUp}>
                {map.paths.map((p) => (
                  <path key={p.id || p.name} className={`pc${selected && String(selected.id) === String(p.id) ? ' selected' : ''}`}
                    d={p.d} fill={fillFor(p.state)}
                    onClick={() => pick(p)}
                    onMouseEnter={(e) => { setHover(p); const r = e.currentTarget.closest('.map-box').getBoundingClientRect(); setTip({ x: e.clientX - r.left + 12, y: e.clientY - r.top + 12 }); }}
                    onMouseMove={(e) => { const r = e.currentTarget.closest('.map-box').getBoundingClientRect(); setTip({ x: e.clientX - r.left + 12, y: e.clientY - r.top + 12 }); }}
                    onMouseLeave={() => { setHover(null); setTip(null); }}>
                    <title>{p.name}, {p.state}</title>
                  </path>
                ))}
              </svg>
            ) : <p style={{ padding: 24 }}>Map geometry is being ingested — see method note.</p>}
            <div className="map-controls">
              <button aria-label="Zoom in" onClick={() => zoomBy(1 / 1.4)}>+</button>
              <button aria-label="Zoom out" onClick={() => zoomBy(1.4)}>−</button>
              <button aria-label="Reset view" onClick={() => setView({ x: 0, y: 0, w: map.width, h: map.height })}>⌂</button>
            </div>
            {hover && tip && <div className="map-tip" style={{ left: tip.x, top: tip.y }}>{hover.name} · {hover.state}</div>}
          </div>
          <div className="metric-row" role="group" aria-label="Colour metric">
            <span className="label">Colour by</span>
            {METRICS.map((m) => (
              <button key={m.id} aria-pressed={metric === m.id} onClick={() => setMetric(m.id)}>{m.label}</button>
            ))}
          </div>
          <div className="legend" aria-label="Legend">
            {[0, 0.25, 0.5, 0.75, 1].map((t) => {
              const v = metric === 'change'
                ? (t - 0.5) * 2 * Math.max(Math.abs(domain[0]), Math.abs(domain[1]))
                : domain[0] + t * (domain[1] - domain[0]);
              const txt = metric === 'pps' ? fmt(v) : `${metric === 'change' && v > 0 ? '+' : ''}${(v * 100).toFixed(0)}%`;
              return <span key={t}><span className="sw" style={{ background: metric === 'change' ? lerpScale(DIV, t) : lerpScale(SEQ, t) }} />{txt}</span>;
            })}
            <span>{metric === 'pps' ? 'people per seat, by state (2011 population)' : 'by state, under the selected scenario'}</span>
          </div>
          <div className="hover-readout" aria-live="polite">
            {hover
              ? <><strong>{hover.name}</strong> · {hover.state} · {hover.reserved !== 'GEN' ? `${hover.reserved} reserved · ` : ''}{stateByName[hover.state] ? metricLabel(stateByName[hover.state]) : ''}</>
              : 'Point at a constituency to name it. Click for its arithmetic. Drag to pan, scroll or pinch to zoom.'}
          </div>
          <div className="search-row">
            <label><span className="label">Find a constituency</span>
              <input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="e.g. Varanasi" />
            </label>
            {searchHits.map((c) => (
              <button key={c.id} className="mono" style={{ background: 'none', border: '1px solid var(--hairline)', color: 'var(--ink)', padding: '8px 12px', cursor: 'pointer' }}
                onClick={() => { setSelected(c); setQuery(''); }}>{c.name} ({c.state})</button>
            ))}
          </div>
        </div>

        <aside className="panel" aria-live="polite">
          {selected && selState ? (() => {
            const now = selState.ls_seats_now, nw = seats[selState.name] ?? now;
            const ppsNow = selState.pop2011 / now, ppsNew = selState.pop2011 / nw;
            const club = nw / now;
            const der = derivedById[String(selected.id)];
            const scenIdx = data.pcDerived?.scenarios?.indexOf(scenario) ?? -1;
            const ppsEst = der && scenIdx >= 0 ? der.ppsEst26?.[scenIdx] : null;
            return (<>
              <span className="label">Constituency</span>
              <h3>{selected.name}</h3>
              <p className="meta">{selected.state} · {selected.reserved === 'GEN' ? 'General (unreserved)' : `${selected.reserved} reserved`}</p>
              <dl className="facts">
                <dt>Population 2011</dt>
                <dd>{selected.pop2011 != null
                  ? <>{fmtPop(selected.pop2011)} (published; single-constituency territory)</>
                  : der
                    ? <>{fmt(der.pop2011)} derived — <span className={`badge ${der.status === 'EXACT' ? 'exact' : ''}`}>{der.status}</span>
                        {' '}from {der.districts} contributing district{der.districts === 1 ? '' : 's'} by
                        assembly-constituency share; published PC-level Census population exists for
                        only 10 of 543 seats, so this is allocation arithmetic, labelled, not a count</>
                    : <>NOT ESTABLISHED — constituency population is established for only 10 of 543 seats; the state norm below is exact</>}</dd>
                {der && <>
                  <dt>ESTIMATE 2026</dt>
                  <dd><span className="est">{fmt(der.est26[0])}–{fmt(der.est26[1])}</span>{' '}
                    <span className="badge estimate">ESTIMATE</span> population of today's
                    constituency area; 2029 <span className="est">{fmt(der.est29[0])}–{fmt(der.est29[1])}</span></dd>
                  <dt>People / seat (derived)</dt>
                  <dd>{fmt(der.pop2011)} today (2011 derived) → {fmt(der.pop2011 / club)} under {scen.short}
                    {ppsEst && <>; ESTIMATE 2026 under {scen.short}:{' '}
                      <span className="est">{fmt(ppsEst[0])}–{fmt(ppsEst[1])}</span>{' '}
                      <span className="badge estimate">ESTIMATE</span></>}</dd>
                </>}
                <dt>State seats</dt><dd>{now} today → <strong>{nw}</strong> under {scen.short}</dd>
                <dt>People / seat</dt><dd>{fmt(ppsNow)} today → {fmt(ppsNew)} ({scen.short}, state average)</dd>
                <dt>Clubbing factor</dt><dd>{club.toFixed(3)}× — each present constituency's territory carries {club.toFixed(2)} seats' worth of representation</dd>
                <dt>Women's seats</dt><dd>{womenSeats(nw)} of {nw} in {selected.state} (as nearly as may be one-third)</dd>
                <dt>SC / ST seats</dt><dd>{scaleReserved(selState.sc_reserved, now, nw)} SC · {scaleReserved(selState.st_reserved, now, nw)} ST (today {selState.sc_reserved} / {selState.st_reserved})</dd>
                <dt>Lean check</dt><dd>{theoremFor('gov816_total') || theoremFor('inc_bound') || 'see formula explorer — theorem names from the formalisation status file'}</dd>
              </dl>
              <p style={{ fontSize: 16 }}>
                Derivation: {selected.state} has {now} seats. Under {scen.short} the rule gives {nw}
                {' '}({now} × 1.5 = {(now * 1.5).toFixed(1)} before rounding where the 50% rule applies).
                Future boundaries inside {selected.state} are the Delimitation Commission's to draw —
                this panel formalises the arithmetic constraint, never an invented boundary.
              </p>
            </>);
          })() : (<>
            <span className="label">Detail</span>
            <h3>Click a constituency</h3>
            <p className="meta">All {map?.paths?.length || 543} present constituencies are on the map as real
            boundary polygons. Click one — or search — for its population, reservation status,
            people-per-seat today and under each scenario, and the formula that produces its state's numbers.</p>
            <dl className="facts">
              <dt>House today</dt><dd>543 elected seats</dd>
              <dt>Selected</dt><dd>{scen.label} — {fmt(total)} seats</dd>
              <dt>Women</dt><dd>{fmt(womenTotal)} seats (as nearly as may be one-third, per state)</dd>
              <dt>SC / ST</dt><dd>{fmt(scTotal)} / {fmt(stTotal)} reserved seats</dd>
            </dl>
          </>)}
        </aside>
      </div>

      <h3 style={{ fontSize: 30, fontWeight: 400, margin: '44px 0 6px' }}>Every state, under {scen.short}</h3>
      <p className="rule-line">Rounding rule stated, not hidden: {scen.rule}</p>
      <div className="table-scroll">
        <table className="account">
          <thead><tr>
            <th>State / UT</th><th className="n">Pop. 2011</th><th className="n">Seats today</th>
            <th className="n">Seats ({scen.short})</th><th className="n">Change</th>
            <th className="n">People/seat</th><th className="n">Women</th><th className="n">SC</th><th className="n">ST</th>
          </tr></thead>
          <tbody>
            {states.map((s) => {
              const nw = seats[s.name] ?? s.ls_seats_now;
              return (<tr key={s.name}>
                <td>{s.name}</td><td className="n">{fmt(s.pop2011)}</td>
                <td className="n">{s.ls_seats_now}</td><td className="n"><strong>{nw}</strong></td>
                <td className="n">{nw - s.ls_seats_now >= 0 ? '+' : ''}{nw - s.ls_seats_now}</td>
                <td className="n">{fmt(s.pop2011 / nw)}</td>
                <td className="n">{womenSeats(nw)}</td>
                <td className="n">{scaleReserved(s.sc_reserved, s.ls_seats_now, nw)}</td>
                <td className="n">{scaleReserved(s.st_reserved, s.ls_seats_now, nw)}</td>
              </tr>);
            })}
            <tr className="total"><td>India</td>
              <td className="n">{fmt(states.reduce((a, s) => a + (s.pop2011 || 0), 0))}</td>
              <td className="n">{states.reduce((a, s) => a + s.ls_seats_now, 0)}</td>
              <td className="n">{fmt(total)}</td>
              <td className="n">+{fmt(total - states.reduce((a, s) => a + s.ls_seats_now, 0))}</td>
              <td className="n">{fmt(states.reduce((a, s) => a + (s.pop2011 || 0), 0) / total)}</td>
              <td className="n">{fmt(womenTotal)}</td><td className="n">{fmt(scTotal)}</td><td className="n">{fmt(stTotal)}</td>
            </tr>
          </tbody>
        </table>
      </div>

      <h3 style={{ fontSize: 30, fontWeight: 400, margin: '52px 0 6px' }}>Formula explorer</h3>
      <p className="rule-line">Every formula the instrument uses, with its Lean theorem where the
      formalisation has landed, its interpretation flags, and a live worked example.</p>
      <div className="search-row">
        <label><span className="label">Worked example state</span>
          <select value={formulaState} onChange={(e) => setFormulaState(e.target.value)}>
            {states.map((s) => <option key={s.name} value={s.name}>{s.name}</option>)}
          </select>
        </label>
      </div>
      {fs && <Formulas fs={fs} seats={seats} theoremFor={theoremFor} />}
    </div>
  );
}

function Formulas({ fs, seats, theoremFor }) {
  const s = fs.ls_seats_now, nw = seats[fs.name] ?? s;
  const asm = fs.assembly_seats;
  const rows = [
    { title: 'The 50% increase', kw: 'inc_bound',
      stmt: `seats' = ⌈3s/2⌉  or  ⌊3s/2⌋  — the Acts do not say`,
      flag: 'AMBIGUOUS — Commission decides',
      body: <>Half of India's states have an odd seat count, so 50% more is a half-seat.
        Halves up gives 824 nationally (the PRS reading); halves down, 805. The
        government's reported list totals 816 but rounds some halves down, holds
        DNHDD at 2 and three single-seat UTs at 1 — no stated principle
        reconciles it with “+50% in each State and Union territory”. {fs.name}: {s} × 1.5 = {(s * 1.5).toFixed(1)}
        {' '}→ {halvesUp(s)} up, {halvesDown(s)} down, {gov816(s)} on the 816 reading.</> },
    { title: "Women's one-third", kw: 'thirdnearest',
      stmt: `women = round(seats' / 3) — “as nearly as may be, one-third” (Arts.330A/332A)`,
      flag: 'Tie-breaking unspecified — Commission decides',
      body: <>One-third of seats reserved for women, including SC/ST women inside the SC/ST
        quota. {fs.name} at {nw} seats: {nw}/3 = {(nw/3).toFixed(2)} → {womenSeats(nw)} women's seats;
        of its {scaleReserved(fs.sc_reserved, s, nw)} SC seats, {womenInReserved(scaleReserved(fs.sc_reserved, s, nw))} for SC women;
        of {scaleReserved(fs.st_reserved, s, nw)} ST seats, {womenInReserved(scaleReserved(fs.st_reserved, s, nw))} for ST women.
        “As nearly as may be” means nearest whole seat; at exactly .5 the Acts are silent.</> },
    { title: 'SC/ST proportion', kw: 'proportionnearest',
      stmt: `reserved' / seats' ≈ SC (or ST) population / total population — 2011, “as nearly as may be” (Arts.330(2)/332(3))`,
      flag: 'Refixed by proportion, not literal +50%',
      body: <>There is no literal +50% mandate for reserved counts: they are refixed by
        2011 population proportion applied to the enlarged totals, rising roughly 50%.
        This tool approximates the proportion by today's reserved share where SC/ST
        population shares are not in the ingested data — labelled, not hidden.
        {fs.name}: SC {fs.sc_reserved} → {scaleReserved(fs.sc_reserved, s, nw)},
        ST {fs.st_reserved} → {scaleReserved(fs.st_reserved, s, nw)} at {nw} seats.
        A population-proportion basis could differ by a seat either way; both are
        arithmetic constraints, the choice is not this tool's.</> },
    { title: 'Assembly increase and the 650 ceiling', kw: 'ut_assembly_floors',
      stmt: `assembly' = min(650, ⌈3a/2⌉)`,
      flag: null,
      body: asm
        ? <>{fs.name}'s assembly: {asm} → {Math.min(650, halvesUp(asm))} on halves-up
          ({asm} × 1.5 = {(asm * 1.5).toFixed(1)}), capped at the 650 ceiling.
          No present assembly reaches the cap; it binds only as a bound. UT assembly
          floors are statutory: Puducherry not less than 30, Delhi 70, J&amp;K 114
          (24 PoK seats vacant and uncounted) — the +50% applies above the floors.</>
        : <>Assembly seat count for {fs.name} is NOT ESTABLISHED in the ingested data.</> },
    { title: 'People-per-seat norm', kw: 'share_deviation',
      stmt: `people per seat = pop2011 / seats'`,
      flag: '2011 Census basis',
      body: <>{fs.name}: {fmtPop(fs.pop2011)} people (2011) over {s} seats today =
        {' '}{fmt(fs.pop2011 / s)} per seat; over {nw} seats = {fmt(fs.pop2011 / nw)}.
        The 50% rule shrinks every state's ratio by the same factor, so the
        inter-state inequality frozen since 1971 is preserved exactly — that is
        the political content of the formula, stated plainly.</> },
    { title: 'Clubbing factor', kw: 'inc_even',
      stmt: `clubbing = seats' / seats`,
      flag: null,
      body: <>{fs.name}: {nw}/{s} = {(nw / s).toFixed(3)}×. Each present constituency's
        territory must be re-carved into {(nw / s).toFixed(2)} seats' worth of
        representation. The factor is proved arithmetic; where the new lines fall
        is the Commission's, and no boundary on this site pretends otherwise.</> },
    { title: 'Counterfactual population apportionment', kw: 'cf_largest_remainder_min1_816',
      stmt: `seats' = largest-remainder(816 × pop2011 / Σpop), minimum 1`,
      flag: 'Not in the Acts — a measuring rod',
      body: <>What 816 seats by 2011 population alone would give {fs.name}: see the
        Population-formula scenario in the table above. The gap between that column
        and the 816 column is the size of the freeze, in seats. Largest-remainder
        apportionment carries its own pathology, proved here: the Alabama paradox
        — growing the house from 544 to 545 costs Mizoram its seat
        (Parisiman.alabama_paradox_witness).</> },
    { title: 'The integral-multiple conflict', kw: 'rajasthan_integral_multiple',
      stmt: `assembly' must be an integral multiple of Lok Sabha seats' (Delimitation Act s.8 proviso)`,
      flag: 'CONFLICT — no priority rule in the Acts',
      body: <>Section 8 requires each State Assembly's total to be an integral multiple of
        its Lok Sabha allocation. Uniform +50% in both Houses breaks that for many
        States: Rajasthan's Assembly 200 → 300, its Lok Sabha 25 → 37.5 → 38,
        and 300 is not a multiple of 38 (PRS example). For {fs.name}: Assembly
        {' '}{asm ?? '—'} → {asm ? Math.min(650, halvesUp(asm)) : '—'} against {nw} Lok Sabha seats
        under the selected scenario{asm && nw && Math.min(650, halvesUp(asm)) % nw !== 0
          ? <> — {Math.min(650, halvesUp(asm))} is <strong>not</strong> a multiple of {nw}: the conflict bites here</>
          : <> — no conflict on these numbers</>}.
        Section 10's “Notwithstanding anything contained in this Act” may subordinate
        the proviso, but that is inference, not stated law.</> },
    { title: 'The freeze to 2051', kw: 'exact_fifty_percent',
      stmt: `state shares fixed until 2051; within-state boundaries redrawn`,
      flag: null,
      body: <>State shares of the Lok Sabha stay as the 50% rule sets them until 2051;
        delimitation redraws boundaries within states. Two generations of
        differential population growth are thereby held outside the formula.</> },
  ];
  return (
    <div>
      {rows.map((r) => (
        <div className="formula" key={r.title}>
          <span className="label">Formula{theoremFor(r.kw) ? <> · Lean: <span className="mono" style={{ textTransform: 'none' }}>{theoremFor(r.kw)}</span></> : ' · Lean theorem name pending formalisation status'}</span>
          <h3>{r.title}{r.flag && <span className="flag">{r.flag}</span>}</h3>
          <div className="stmt">{r.stmt}</div>
          <p className="worked">{r.body}</p>
        </div>
      ))}
    </div>
  );
}
