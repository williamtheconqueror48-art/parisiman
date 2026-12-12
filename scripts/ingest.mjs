// PARISIMAN ingestion. Reads the data contracts produced by the data /
// law / formalisation workers and bakes static JSON for the app:
//   data/states.json, data/constituencies.json, data/pc.geojson,
//   law/law.json, formalisation/status.json
//   -> public/data/{states,constituencies,map,status,law}.json
//   -> data/summary.json (build-time import)
// Re-runnable and tolerant: missing contracts produce clearly-flagged
// placeholder-shaped output (placeholder: true) so the app can be built
// during development. Placeholder numbers must never be deployed as real.
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const read = (p) => {
  const f = join(ROOT, p);
  if (!existsSync(f)) return null;
  try { return JSON.parse(readFileSync(f, 'utf8')); }
  catch (e) { console.warn(`ingest: ${p} unparseable: ${e.message}`); return null; }
};
const write = (p, obj) => {
  const f = join(ROOT, p);
  mkdirSync(dirname(f), { recursive: true });
  writeFileSync(f, JSON.stringify(obj));
  console.log(`ingest: wrote ${p} (${(JSON.stringify(obj).length / 1024).toFixed(0)} KB)`);
};

const snapshotDate = new Date().toISOString().slice(0, 10);

// ---- states ----
let statesRaw = read('data/states.json');
let states = Array.isArray(statesRaw) ? statesRaw : statesRaw?.states;
let placeholder = false;
if (!Array.isArray(states) || !states.length) {
  placeholder = true;
  console.warn('ingest: data/states.json missing — PLACEHOLDER sample (TODO: real contract)');
  states = [
    { name: 'Uttar Pradesh', type: 'state', pop2011: 199812341, ls_seats_now: 80, sc_reserved: 17, st_reserved: 0, assembly_seats: 403 },
    { name: 'Maharashtra', type: 'state', pop2011: 112374333, ls_seats_now: 48, sc_reserved: 5, st_reserved: 4, assembly_seats: 288 },
    { name: 'Sikkim', type: 'state', pop2011: 610577, ls_seats_now: 1, sc_reserved: 0, st_reserved: 0, assembly_seats: 32 },
  ];
}
states = states.map((s) => ({
  name: s.name, type: s.type || 'state',
  pop2011: s.pop2011 ?? null,
  ls_seats_now: s.ls_seats_now ?? s.lok_sabha_seats,
  sc_reserved: s.sc_reserved ?? s.ls_sc_seats ?? 0,
  st_reserved: s.st_reserved ?? s.ls_st_seats ?? 0,
  assembly_seats: s.assembly_seats ?? null,
  sc_pop2011: s.sc_pop2011 ?? null, st_pop2011: s.st_pop2011 ?? null,
  note: s.note || null,
})).sort((a, b) => b.ls_seats_now - a.ls_seats_now || a.name.localeCompare(b.name));

// ---- constituencies ----
let consRaw = read('data/constituencies.json');
let constituencies = Array.isArray(consRaw) ? consRaw : consRaw?.constituencies;
if (!Array.isArray(constituencies) || !constituencies.length) {
  placeholder = true;
  console.warn('ingest: data/constituencies.json missing — PLACEHOLDER (TODO)');
  constituencies = [];
}
constituencies = constituencies.map((c) => ({
  id: String(c.id), name: c.name, state: c.state,
  reserved: c.reserved || 'GEN',
  pop2011: c.pop2011 ?? null,
  pop_status: c.pop_status || (c.pop2011 != null ? 'recorded' : 'NOT ESTABLISHED'),
}));

// ---- map: GeoJSON -> simplified SVG paths, own equirectangular fit ----
const geo = read('data/pc.geojson');
let map = { viewBox: '0 0 1000 1000', paths: [] };
if (geo?.features?.length) {
  // bounds
  let minX = 180, maxX = -180, minY = 90, maxY = -90;
  const eachCoord = (geom, fn) => {
    const polys = geom.type === 'Polygon' ? [geom.coordinates]
      : geom.type === 'MultiPolygon' ? geom.coordinates : [];
    for (const poly of polys) for (const ring of poly) for (const pt of ring) fn(pt);
  };
  for (const f of geo.features) eachCoord(f.geometry, ([x, y]) => {
    if (x < minX) minX = x; if (x > maxX) maxX = x;
    if (y < minY) minY = y; if (y > maxY) maxY = y;
  });
  const W = 1000;
  const midLat = ((minY + maxY) / 2) * Math.PI / 180;
  const kx = Math.cos(midLat); // equirectangular with latitude correction
  const spanX = (maxX - minX) * kx, spanY = maxY - minY;
  const H = Math.round(W * spanY / spanX);
  const proj = ([x, y]) => [
    ((x - minX) * kx / spanX) * W,
    ((maxY - y) / spanY) * H,
  ];
  // Douglas–Peucker in projected units (~0.35px at viewBox scale)
  const simplify = (rawPts, tol) => {
    // Closed rings repeat the first point last; DP seeded on identical
    // endpoints collapses the ring. Seed instead with the point
    // farthest from the start, and close the ring explicitly.
    let pts = rawPts;
    if (pts.length > 2 && pts[0][0] === pts[pts.length - 1][0] && pts[0][1] === pts[pts.length - 1][1])
      pts = [...pts.slice(0, -1), pts[0]];
    if (pts.length < 4) return pts;
    const keep = new Uint8Array(pts.length); keep[0] = keep[pts.length - 1] = 1;
    let far = 1, farD = -1;
    for (let i = 1; i < pts.length - 1; i++) {
      const d = Math.hypot(pts[i][0] - pts[0][0], pts[i][1] - pts[0][1]);
      if (d > farD) { farD = d; far = i; }
    }
    keep[far] = 1;
    const stack = [[0, far], [far, pts.length - 1]];
    while (stack.length) {
      const [a, b] = stack.pop();
      const [ax, ay] = pts[a], [bx, by] = pts[b];
      const dx = bx - ax, dy = by - ay, len = Math.hypot(dx, dy) || 1e-9;
      let dmax = 0, idx = -1;
      for (let i = a + 1; i < b; i++) {
        const d = Math.abs(dy * pts[i][0] - dx * pts[i][1] + bx * ay - by * ax) / len;
        if (d > dmax) { dmax = d; idx = i; }
      }
      if (dmax > tol && idx > 0) { keep[idx] = 1; stack.push([a, idx], [idx, b]); }
    }
    return pts.filter((_, i) => keep[i]);
  };
  const ringPath = (ring) => {
    const pts = simplify(ring.map(proj), 0.5);
    if (pts.length < 3) return '';
    return 'M' + pts.map(([x, y]) => `${x.toFixed(1)},${y.toFixed(1)}`).join('L') + 'Z';
  };
  map = {
    viewBox: `0 0 ${W} ${H}`, width: W, height: H,
    bounds: { minX, maxX, minY, maxY },
    paths: geo.features.map((f) => {
      const p = f.properties || {};
      const polys = f.geometry.type === 'Polygon' ? [f.geometry.coordinates]
        : f.geometry.type === 'MultiPolygon' ? f.geometry.coordinates : [];
      const d = polys.map((poly) => poly.map(ringPath).join('')).join('');
      return { id: String(p.id ?? p.PC_ID ?? p.pc_id ?? ''), name: p.name || p.PC_NAME || p.pc_name || '',
               state: p.state || p.ST_NAME || p.state_name || '',
               reserved: p.reserved || p.RESERVED || 'GEN', d };
    }).filter((p) => p.d),
  };
  console.log(`ingest: map ${map.paths.length} constituency paths, viewBox ${map.viewBox}`);
} else {
  placeholder = true;
  console.warn('ingest: data/pc.geojson missing — PLACEHOLDER empty map (TODO)');
}

// ---- districts + growth layer (data/districts/, built 12 Dec 2026) ----
// District ingestion lives here because this script overwrites the baked
// JSON on every run. Sources: district-seats.csv (640 Census-2011
// districts, implied seats per scenario), district-projections.csv
// (2001 comparable-unit growth; 2026/2029 ESTIMATE ranges — never census
// fact), district-constituency-map.csv (PCs/ACs fed, EXACT/MODELLED/
// PARTIAL), pc-derived-full.csv (543 derived PC populations),
// unevenness.json (frozen-543 people-per-seat distribution). Bulk stays
// in public/data/{districts,pc-derived}.json, fetched client-side; only
// headline counts go into summary.json. Source URLs are stripped; full
// provenance is in data/README.md and data/districts/*.md.
const readText = (p) => {
  const f = join(ROOT, p);
  return existsSync(f) ? readFileSync(f, 'utf8') : null;
};
// Minimal RFC-4180 CSV parser (quoted fields, embedded commas/newlines).
function parseCsv(text) {
  const rows = []; let row = [], field = '', quoted = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"') { if (text[i + 1] === '"') { field += '"'; i++; } else quoted = false; }
      else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ',') { row.push(field); field = ''; }
    else if (c === '\n' || c === '\r') {
      if (c === '\r' && text[i + 1] === '\n') i++;
      row.push(field); field = '';
      if (row.length > 1 || row[0] !== '') rows.push(row);
      row = [];
    } else field += c;
  }
  if (field !== '' || row.length) { row.push(field); rows.push(row); }
  const [head, ...body] = rows;
  return body.map((r) => Object.fromEntries(head.map((h, i) => [h, r[i] ?? ''])));
}
const readCsv = (p) => { const t = readText(p); return t ? parseCsv(t) : null; };
const num = (v) => (v === '' || v == null ? null : Number(v));
const r4 = (v) => (v == null ? null : Math.round(v * 10000) / 10000);

const LS_SCENARIOS = ['today', 'gov816', 'prs824', 'floor805', 'halfeven821', 'ceiling850', 'counterfactual'];
const ASM_SCENARIOS = ['today', 'ceil', 'floor', 'halfeven'];
// The mapping layer uses variant spellings for 47 districts; canonicalise
// to district-seats keys (district, UPPER state_2011). Table copied from
// data/districts/compute_districts.py, which asserts the bijection.
const DISTRICT_ALIASES = {
  'Annupur|MADHYA PRADESH': 'Anuppur|MADHYA PRADESH',
  'Banas Kantha|GUJARAT': 'Banaskantha|GUJARAT',
  'Bandipore|JAMMU & KASHMIR': 'Bandipora|JAMMU & KASHMIR',
  'Bara Banki|UTTAR PRADESH': 'Barabanki|UTTAR PRADESH',
  'Bulandshahr|UTTAR PRADESH': 'Bulandshahar|UTTAR PRADESH',
  'Central|NCT OF DELHI': 'Central Delhi|NCT OF DELHI',
  'Chhatarpur|MADHYA PRADESH': 'Chhattarpur|MADHYA PRADESH',
  'Dadra & Nagar Haveli|DADARA & NAGAR HAVELLI': 'Dadra and Nagar Haveli|DADRA & NAGAR HAVELI',
  'Dakshin Bastar Dantewada|CHHATTISGARH': 'Dantewada|CHHATTISGARH',
  'East|NCT OF DELHI': 'East Delhi|NCT OF DELHI',
  'East|SIKKIM': 'East Sikkim|SIKKIM',
  'Garhwal|UTTARAKHAND': 'Pauri Garhwal|UTTARAKHAND',
  'Hardwar|UTTARAKHAND': 'Haridwar|UTTARAKHAND',
  'Janjgir-Champa|CHHATTISGARH': 'Janjgir Champa|CHHATTISGARH',
  'Kabeerdham|CHHATTISGARH': 'Kabirdham|CHHATTISGARH',
  'Kaimur (Bhabua)|BIHAR': 'Kaimur|BIHAR',
  'Kanpur Dehat|UTTAR PRADESH': 'Ramabai Nagar|UTTAR PRADESH',
  'Kasargod|KERALA': 'Kasaragod|KERALA',
  'Khandwa (East Nimar)|MADHYA PRADESH': 'East Nimar|MADHYA PRADESH',
  'Khargone (West Nimar)|MADHYA PRADESH': 'West Nimar|MADHYA PRADESH',
  'Koriya|CHHATTISGARH': 'Korea|CHHATTISGARH',
  'Lahul & Spiti|HIMACHAL PRADESH': 'Lahul and Spiti|HIMACHAL PRADESH',
  'Leh (Ladakh)|JAMMU & KASHMIR': 'Leh|JAMMU & KASHMIR',
  'Mahrajganj|UTTAR PRADESH': 'Maharajganj|UTTAR PRADESH',
  'Mumbai|MAHARASHTRA': 'Mumbai City|MAHARASHTRA',
  'Nicobar|ANDAMAN AND NICOBAR ISLANDS': 'Nicobars|ANDAMAN & NICOBAR ISLANDS',
  'North|NCT OF DELHI': 'North Delhi|NCT OF DELHI',
  'North|SIKKIM': 'North Sikkim|SIKKIM',
  'North & Middle Andaman|ANDAMAN AND NICOBAR ISLANDS': 'North and Middle Andaman|ANDAMAN & NICOBAR ISLANDS',
  'North East|NCT OF DELHI': 'North East Delhi|NCT OF DELHI',
  'North West|NCT OF DELHI': 'North West Delhi|NCT OF DELHI',
  'Panch Mahals|GUJARAT': 'PanchMahal|GUJARAT',
  'Papum Pare|ARUNACHAL PRADESH': 'Papumpare|ARUNACHAL PRADESH',
  'Purba Champaran|BIHAR': 'Purbi Champaran|BIHAR',
  'Sabar Kantha|GUJARAT': 'Sabarkantha|GUJARAT',
  'Sahibzada Ajit Singh Nagar|PUNJAB': 'Mohali|PUNJAB',
  'Sant Ravidas Nagar (Bhadohi)|UTTAR PRADESH': 'Sant Ravidas Nagar|UTTAR PRADESH',
  'Saraikela-kharsawan|JHARKHAND': 'Saraikela Kharsawan|JHARKHAND',
  'Siddharthnagar|UTTAR PRADESH': 'Siddharth Nagar|UTTAR PRADESH',
  'South|NCT OF DELHI': 'South Delhi|NCT OF DELHI',
  'South|SIKKIM': 'South Sikkim|SIKKIM',
  'South Andaman|ANDAMAN AND NICOBAR ISLANDS': 'South Andaman|ANDAMAN & NICOBAR ISLANDS',
  'South West|NCT OF DELHI': 'South West Delhi|NCT OF DELHI',
  'Uttar Bastar Kanker|CHHATTISGARH': 'Kanker|CHHATTISGARH',
  'West|NCT OF DELHI': 'West Delhi|NCT OF DELHI',
  'West|SIKKIM': 'West Sikkim|SIKKIM',
  'Y.S.R.|ANDHRA PRADESH': 'YSR|ANDHRA PRADESH',
};
const canonKey = (district, state2011) => {
  const k = `${district}|${String(state2011).toUpperCase()}`;
  return DISTRICT_ALIASES[k] || k;
};

let districtsOut = { placeholder: true, districts: [] };
let pcDerivedOut = { placeholder: true, pcs: [] };
let districtSummary = { districts: 0, pcDerived: 0 };
{
  const seatRows = readCsv('data/districts/district-seats.csv');
  const projRows = readCsv('data/districts/district-projections.csv');
  const mapRows = readCsv('data/districts/district-constituency-map.csv');
  const pcRows = readCsv('data/districts/pc-derived-full.csv');
  const uneven = read('data/districts/unevenness.json');
  if (!seatRows?.length || !projRows?.length || !mapRows?.length || !pcRows?.length) {
    placeholder = true;
    console.warn('ingest: data/districts/*.csv missing — PLACEHOLDER district layer (TODO)');
  } else {
    const projByKey = new Map(projRows.map((r) => [canonKey(r.district, r.state_2011), r]));
    const mapByKey = new Map(mapRows.map((r) => [canonKey(r.district, r.state_2011), r]));
    // Long method strings -> small code dictionary (keeps the JSON lean).
    const methods = [];
    const methodCode = (m) => {
      if (!m) return null;
      let i = methods.indexOf(m);
      if (i < 0) { methods.push(m); i = methods.length - 1; }
      return i;
    };
    let joinMisses = 0;
    const districts = seatRows.map((r, idx) => {
      const key = canonKey(r.district, r.state_2011);
      const p = projByKey.get(key);
      const m = mapByKey.get(key);
      if (!p || !m) joinMisses++;
      const hasAsm = r.assembly_status !== 'NO_ASSEMBLY_UT';
      return {
        i: idx, // Lean district index: dist_NNN is 0-based in this order (dist_000 = first row)
        d: r.district, s: r.state,
        pop2011: num(r.pop2011),
        status: r.mapping_status,
        asm: hasAsm,
        // Implied seats, aligned to LS_SCENARIOS / ASM_SCENARIOS.
        // Increase vs today is computed client-side as the difference.
        ls: LS_SCENARIOS.map((sc) => r4(num(r[`ls_implied_${sc}`]))),
        asmSeats: hasAsm ? ASM_SCENARIOS.map((sc) => r4(num(r[`assembly_implied_${sc}`]))) : null,
        // Growth layer: 2001 figure is the comparable unit's, which for
        // split districts is the parent unit, not this district alone.
        pop2001: p ? num(p.pop2001_comparable_unit) : null,
        pop2011Unit: p ? num(p.pop2011_comparable_unit) : null,
        unit: p && p.comparable_unit !== r.district ? p.comparable_unit : null,
        boundary: p?.boundary_type || null,
        comparability: p?.comparability_status || null,
        growth: p ? Math.round(num(p.growth_pct_used) * 100) / 100 : null,
        // ESTIMATE ranges [low, high] — mechanical bracket, not census.
        est26: p ? [num(p.estimate_2026_low), num(p.estimate_2026_high)] : null,
        est29: p ? [num(p.estimate_2029_low), num(p.estimate_2029_high)] : null,
        flags: p?.flags || null,
        pcs: m ? m.pcs_fed.split(';').map((x) => x.trim()).filter(Boolean) : [],
        acs: m ? num(m.acs_fed_count) : null,
        method: methodCode(m?.allocation_method),
        notes: m?.notes || null,
      };
    });
    const pcs = pcRows.map((r) => ({
      id: r.pc_id, name: r.pc, state: r.state,
      pop2011: num(r.derived_population_2011),
      status: r.status,
      districts: num(r.contributing_districts),
      est26: [num(r.estimate_2026_low), num(r.estimate_2026_high)],
      est29: [num(r.estimate_2029_low), num(r.estimate_2029_high)],
      // ESTIMATE 2026 people-per-seat range per LS scenario (aligned).
      ppsEst26: LS_SCENARIOS.map((sc) => [num(r[`pps_est2026_${sc}_low`]), num(r[`pps_est2026_${sc}_high`])]),
    }));
    const tally = (rows, k) => rows.reduce((a, r) => ((a[r[k]] = (a[r[k]] || 0) + 1), a), {});
    const topIncrease = (sc) => [...districts]
      .map((d) => ({ d: d.d, s: d.s, inc: Math.round((d.ls[LS_SCENARIOS.indexOf(sc)] - d.ls[0]) * 1000) / 1000 }))
      .sort((a, b) => b.inc - a.inc).slice(0, 5);
    const u = uneven || {};
    const headlines = {
      nationalPop2011: districts.reduce((a, d) => a + (d.pop2011 || 0), 0),
      nationalNorm2011: Math.round(u.national_people_per_seat_2011 || 0) || null,
      estimate2026: u.national_estimate_ESTIMATE?.['2026']
        ? [u.national_estimate_ESTIMATE['2026'].low, u.national_estimate_ESTIMATE['2026'].high] : null,
      estimate2029: u.national_estimate_ESTIMATE?.['2029']
        ? [u.national_estimate_ESTIMATE['2029'].low, u.national_estimate_ESTIMATE['2029'].high] : null,
      ppsEstimate2026: {
        today: [Math.round(u.pc_estimate_2026_range_basis_ESTIMATE?.national_people_per_seat_543_low || 0) || null,
                Math.round(u.pc_estimate_2026_range_basis_ESTIMATE?.national_people_per_seat_543_high || 0) || null],
        gov816: [Math.round(u.pc_estimate_2026_range_basis_ESTIMATE?.national_people_per_seat_gov816_low || 0) || null,
                 Math.round(u.pc_estimate_2026_range_basis_ESTIMATE?.national_people_per_seat_gov816_high || 0) || null],
      },
      pcDerived2011: u.pc_derived_2011 ? {
        n: u.pc_derived_2011.n, min: Math.round(u.pc_derived_2011.min),
        max: Math.round(u.pc_derived_2011.max),
        ratio: Math.round(u.pc_derived_2011.max_min_ratio * 100) / 100,
        median: Math.round(u.pc_derived_2011.median),
        deviation: u.pc_derived_2011.deviation_from_national_norm_pct,
        most: u.pc_derived_2011.most_populous, least: u.pc_derived_2011.least_populous,
      } : null,
      stateNorm2011: u.state_norm_2011 ? {
        min: Math.round(u.state_norm_2011.min_value), max: Math.round(u.state_norm_2011.max_value),
        ratio: Math.round(u.state_norm_2011.seat_weighted_543.max_min_ratio * 100) / 100,
        minState: u.state_norm_2011.min_state, maxState: u.state_norm_2011.max_state,
        medianSeatWeighted: Math.round(u.state_norm_2011.seat_weighted_543.median),
      } : null,
      acDerived2011: u.ac_derived_2011 ? {
        n: u.ac_derived_2011.n, min: Math.round(u.ac_derived_2011.min),
        max: Math.round(u.ac_derived_2011.max),
        ratio: Math.round(u.ac_derived_2011.max_min_ratio * 100) / 100,
        median: Math.round(u.ac_derived_2011.median),
        statusCounts: u.ac_derived_2011.status_counts,
      } : null,
      topIncreaseGov816: topIncrease('gov816'),
    };
    districtsOut = {
      snapshotDate, scenarios: LS_SCENARIOS, assemblyScenarios: ASM_SCENARIOS,
      methods, headlines, districts,
    };
    pcDerivedOut = { snapshotDate, scenarios: LS_SCENARIOS, pcs };
    districtSummary = {
      districts: districts.length,
      districtStatus: tally(districts, 'status'),
      districtJoinMisses: joinMisses,
      noAssemblyDistricts: districts.filter((d) => !d.asm).length,
      pcDerived: pcs.length,
      pcDerivedStatus: tally(pcs, 'status'),
      estimate2026: headlines.estimate2026,
      estimate2029: headlines.estimate2029,
      pcMaxMinRatio2011: headlines.pcDerived2011?.ratio ?? null,
    };
    // Reconciliation, stated not assumed: implied seats must sum to each
    // scenario total (6dp source rounding allows a small tolerance).
    const totals = { today: 543, gov816: 816, prs824: 824, floor805: 805, halfeven821: 821, ceiling850: 850, counterfactual: 816 };
    LS_SCENARIOS.forEach((sc, i) => {
      const sum = districts.reduce((a, d) => a + (d.ls[i] || 0), 0);
      if (Math.abs(sum - totals[sc]) > 0.05) {
        placeholder = true;
        console.warn(`ingest: district implied ${sc} sums to ${sum.toFixed(3)}, expected ${totals[sc]}`);
      }
    });
    if (joinMisses) { placeholder = true; console.warn(`ingest: ${joinMisses} district join misses`); }
    console.log(`ingest: districts ${districts.length}, pc-derived ${pcs.length}, join misses ${joinMisses}`);
  }
}

// ---- law + formalisation status (passed through, tolerant) ----
const law = read('law/law.json') || { placeholder: true };
const status = read('formalisation/status.json') || { placeholder: true };
if (law.placeholder || status.placeholder) placeholder = true;

const summary = {
  snapshotDate, placeholder,
  states: states.length,
  seatsNow: states.reduce((a, s) => a + s.ls_seats_now, 0),
  constituencies: constituencies.length,
  mapPaths: map.paths.length,
  pop2011: states.reduce((a, s) => a + (s.pop2011 || 0), 0),
  scReserved: states.reduce((a, s) => a + s.sc_reserved, 0),
  stReserved: states.reduce((a, s) => a + s.st_reserved, 0),
  // District headline counts only — bulk lives in public/data/districts.json.
  ...districtSummary,
};
write('public/data/states.json', states);
write('public/data/constituencies.json', constituencies);
write('public/data/map.json', map);
write('public/data/law.json', law);
write('public/data/status.json', status);
write('public/data/districts.json', districtsOut);
write('public/data/pc-derived.json', pcDerivedOut);
write('data/summary.json', summary);
write('data/law-baked.json', law);
write('data/status-baked.json', status);
console.log('ingest: summary', summary);
if (placeholder) console.warn('ingest: WARNING placeholder data present — do not deploy as real');
