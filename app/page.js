import Explorer from '../components/Explorer';
import summary from '../data/summary.json';
import law from '../data/law-baked.json';
import status from '../data/status-baked.json';

export default function Home() {
  const provisions = law.provisions || [];
  const ambiguity = law.ambiguity_notes || [];
  const theorems = Array.isArray(status.theorems) ? status.theorems : [];
  return (
    <main>
      <section className="hero">
        <div className="wrap">
          <div className="hero-grid">
            <div>
              <span className="label">परिसीमन · Delimitation, formalised · Snapshot {summary.snapshotDate}</span>
              <h1>The delimitation, <em>made checkable.</em></h1>
              <p className="lede">
                On 12 December 2026 three Acts remade India's electoral arithmetic:
                the Constitution (107th Amendment) Act, the Delimitation Act, 2026,
                and the Union Territories Laws (Amendment) Act, 2026. Every State and
                Union territory gains fifty per cent more seats; one-third are reserved
                for women; state shares are frozen until 2051. PARISIMAN maps all 543
                present constituencies, computes every scenario the texts allow, and
                formalises each formula in Lean 4 — including, prominently, the
                questions the Acts do not answer. Exact fifty per cent of 543 is
                814.5. The government says 816. PRS says 824. The Acts say nothing
                about half-seats at all. That silence is shown here, not smoothed over.
              </p>
            </div>
            <figure>
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img src="/featured.png" alt="PARISIMAN — 543 to 816, every formula checked" />
              <figcaption>
                <span className="label">543 → 816 · every formula checked</span>
                <span className="label">Lean 4 · MIT</span>
              </figcaption>
            </figure>
          </div>
          <div className="numbers">
            <div><span className="bignum">543</span><p>present constituencies, mapped as real boundary polygons</p></div>
            <div><span className="bignum">814.5</span><p>exact fifty per cent more — the half-seat the Acts ignore</p></div>
            <div><span className="bignum">816</span><p>the government's reported list; no consistent rounding rule</p></div>
            <div><span className="bignum">824</span><p>PRS: every half-seat rounded up</p></div>
            <div><span className="bignum">850</span><p>constitutional ceiling, 815 + 35 — a bound, not a count</p></div>
            <div><span className="bignum">2051</span><p>state shares frozen until this year</p></div>
          </div>
        </div>
      </section>

      <section className="block" id="map">
        <div className="wrap wide">
          <span className="label">The map · scenarios · formulas</span>
          <h2>Every constituency, every scenario, one arithmetic.</h2>
          <p>
            Switch the scenario and the map, the state table and the totals move
            together. Colour is by state under the selected scenario; boundaries are
            today's. Future boundaries are the Delimitation Commission's to draw —
            this instrument formalises the arithmetic constraints, never invented lines.
          </p>
          <div id="formulas">
            <Explorer />
          </div>
        </div>
      </section>

      <section className="block" id="law">
        <div className="wrap">
          <span className="label">The law · read in the Gazette</span>
          <h2>What the Acts do — and what they do not.</h2>
          <p>
            Provisions below are read from the three Gazette texts of 12 December 2026.
            Labels are claim-strength: <strong>CONFIRMED primary</strong> means read in
            the Act itself; <strong>REPORTED</strong> means press, PIB or PRS, and is
            never dressed as primary text.
          </p>
          <div className="cols">
            {provisions.map((p) => (
              <div key={p.id}>
                <span className="label">{p.label}</span>
                <h3>{p.title}</h3>
                <p className="mono" style={{ color: 'var(--muted)' }}>{p.citation}</p>
                <p>{p.summary}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="block" id="ambiguity">
        <div className="wrap">
          <span className="label">Ambiguity, shown not hidden</span>
          <h2>The Acts are silent where it matters most.</h2>
          <p>
            Neither 816 nor 824 is statutory. The Commission decides each integer
            under section 8 of the Delimitation Act, subject to the fifty per cent
            mandate, the ceilings, and a proviso that contradicts both. The open
            questions, in full:
          </p>
          <ul className="plain" style={{ maxWidth: '78ch' }}>
            {ambiguity.map((a, i) => <li key={i} style={{ marginBottom: 12 }}>{a}</li>)}
          </ul>
          <div className="pending-box">
            <span className="label">The headline ambiguity</span>
            <p style={{ fontSize: 20, margin: '10px 0 0' }}>
              19 of 36 States and UTs have an odd number of seats; fifty per cent more
              is a half-seat for each. No rounding rule appears anywhere in the three
              Acts — full-text search finds no "round", no "fraction". The government's
              816 rounds Madhya Pradesh, Odisha, Chhattisgarh and J&amp;K down, freezes
              four UTs, and raises other single-seat units to two. PRS rounds every
              half up to 824. Both are readings. The law, as enacted, underdetermines
              the size of the next Lok Sabha by at least nineteen seats: halves down
              gives 805, half-even 821, halves up 824 \u2014 all consistent rules, none
              stated. And the government list follows no uniform rule at all, proved
              in Lean: Mizoram 1 \u2192 2 but Andaman &amp; Nicobar 1 \u2192 1; Dadra &amp; Nagar
              Haveli and Daman &amp; Diu 2 \u2192 2 but Arunachal Pradesh 2 \u2192 3
              (Parisiman.gov816_not_uniform_rule, gov816_not_any_rounding).
            </p>
          </div>
        </div>
      </section>

      <section className="block" id="formalisation">
        <div className="wrap">
          <span className="label">Proved, not asserted</span>
          <h2>Every formula, checked in Lean 4.</h2>
          <p>
            The seat arithmetic on this page is formalised in Lean 4 in the repository:
            scenario totals, the women's one-third, SC/ST proportion, ceilings, the
            clubbing factor, the counterfactual apportionment (with an Alabama-paradox
            witness: a 544 \u2192 545 house costs Mizoram its seat), and the
            integral-multiple conflict as an explicit incompatibility \u2014 incompatible
            for 13\u201315 units depending on the rounding rule, Rajasthan's 300-not-a-
            multiple-of-38 the proved exemplar.
            {theorems.length
              ? ` ${theorems.length} theorems are recorded in the formalisation status file${status.checked ? ', kernel-checked by lake build (Lean 4.36, no native_decide, no Mathlib)' : ' — kernel check via lake build is recorded in the status file and labelled there, not assumed here'}.`
              : ' Theorem inventory loads from the formalisation status file at ingestion.'}
          </p>
          {theorems.length > 0 && (
            <div className="table-scroll">
              <table className="account">
                <thead><tr><th>Theorem</th><th>Statement</th><th>Status</th></tr></thead>
                <tbody>
                  {theorems.slice(0, 60).map((t, i) => (
                    <tr key={i}>
                      <td className="mono">{t.name || t.theorem || '—'}</td>
                      <td>{t.statement || t.summary || ''}</td>
                      <td className="mono">{t.status || (status.checked ? 'kernel-checked' : 'formalised')}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
          <pre className="code">{`git clone https://github.com/williamtheconqueror48-art/parisiman
cd parisiman/formalisation && lake build   # kernel-checks every proved theorem`}</pre>
        </div>
      </section>

      <section className="block" id="method">
        <div className="wrap">
          <span className="label">Method · limits · sources</span>
          <h2>How to check this — and where it stops.</h2>
          <div className="cols">
            <div>
              <h3>Method</h3>
              <p>
                Constituency boundaries are rendered as SVG paths from ingested
                GeoJSON with an equirectangular projection fitted in the ingestion
                script — no map tiles, no third-party map library. Seat scenarios
                are computed by the same pure functions the Lean formalisation
                mirrors; the government's 816 and PRS's 824 are ingested as
                reported per-state tables, not derived by a rule invented here.
                Population is the 2011 Census, the latest published at commencement.
              </p>
            </div>
            <div>
              <h3>Limits</h3>
              <ul className="plain">
                <li>Future constituency boundaries are the Commission's. Nothing here predicts or proposes them.</li>
                <li>Constituency-level 2011 population is established for only 10 of 543 constituencies (single-constituency territories); the other 533 are labelled NOT ESTABLISHED, never estimated silently. People-per-seat figures are exact state norms: state population over state seats.</li>
                <li>Andhra Pradesh / Telangana 2011 populations use the published Census-2011 split (49,577,103 / 35,003,674), which excludes the 327 Khammam villages transferred to AP in 2014; on strict 2014 boundaries the pair would be 49,386,799 / 35,193,978.</li>
                <li>Geometry: DataMeet community / Arun Ganesh / Shijith P. K. via india-geodata, CC BY-SA 2.5 India base with Unlicense supplements; share-alike applies to the geometry. Community geometry, not a certified boundary survey.</li>
                <li>SC/ST counts use today's reserved share as the proportion where SC/ST population shares are absent from ingested data; the Acts refix by 2011 population proportion.</li>
                <li>2029 operation is the government's envisaged date (REPORTED), not statutory. Women's reservation runs fifteen years from the 106th Amendment's commencement (reported 16 April 2026), expiring around April 2041 unless Parliament extends it.</li>
                <li>Snapshot {summary.snapshotDate}. Commencement on 12 December 2026 is REPORTED; assent that day is CONFIRMED in the Gazette.</li>
              </ul>
            </div>
            <div>
              <h3>Sources</h3>
              <ul className="plain">
                <li>Constitution (107th Amendment) Act, 2026 — Gazette No. 53, 12 Dec 2026.</li>
                <li>Delimitation Act, 2026 (No. 23 of 2026) — Gazette No. 52.</li>
                <li>Union Territories Laws (Amendment) Act, 2026 (No. 22 of 2026) — Gazette No. 51.</li>
                <li>PRS Legislative Research, <em>Issues for Consideration: Delimitation Bills of November 2026</em>, 30 Nov 2026.</li>
                <li>Law Minister's state-wise 816 list, 28 Nov 2026 (REPORTED, two reproductions cross-checked).</li>
                <li>Census of India 2011, state populations.</li>
              </ul>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
