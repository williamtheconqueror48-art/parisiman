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
};
write('public/data/states.json', states);
write('public/data/constituencies.json', constituencies);
write('public/data/map.json', map);
write('public/data/law.json', law);
write('public/data/status.json', status);
write('data/summary.json', summary);
write('data/law-baked.json', law);
write('data/status-baked.json', status);
console.log('ingest: summary', summary);
if (placeholder) console.warn('ingest: WARNING placeholder data present — do not deploy as real');
