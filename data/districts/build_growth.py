#!/usr/bin/env python3
"""2001 districts (MOSPI SA2006 Table 1.2, source RGI, final Census 2001),
boundary-change mapping 2001->2011, comparable-boundary growth.
Cross-check: census2011.co.in detail pages' 2001 column (2001 population
recast to 2011 district boundaries) summed over each comparable unit must
equal the official 2001 population of the unit; any delta flags a boundary
adjustment / non-comparability and growth is then NOT computed.
"""
import csv, html, os, re
from collections import defaultdict

ROOT = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(ROOT, "raw")

S01_TO_2011 = {'ORISSA':'ODISHA','UTTARANCHAL':'UTTARAKHAND',
 'PONDICHERRY':'PUDUCHERRY','A and N ISLANDS':'ANDAMAN & NICOBAR ISLANDS',
 'DELHI':'NCT OF DELHI','DADRA and NAGAR HAVELI':'DADRA & NAGAR HAVELI',
 'DAMAN and DIU':'DAMAN & DIU'}
MIRROR_TO_2011 = {'Orissa':'ODISHA','Delhi':'NCT OF DELHI',
 'Jammu and Kashmir':'JAMMU & KASHMIR','Daman and Diu':'DAMAN & DIU',
 'Dadra and Nagar Haveli':'DADRA & NAGAR HAVELI',
 'Andaman and Nicobar Islands':'ANDAMAN & NICOBAR ISLANDS'}

# renames: (state2011, district2001 as printed) -> district2011 as in mirror list
RENAMES = {
 ('ANDHRA PRADESH','Rangareddi'):'Rangareddy',
 ('ANDHRA PRADESH','Nellore'):'Sri Potti Sriramulu Nellore',
 ('ANDHRA PRADESH','Cuddapah'):'YSR',
 ('ASSAM','Marigaon'):'Morigaon', ('ASSAM','Sibsagar'):'Sivasagar',
 ('ASSAM','North Cachar Hills'):'Dima Hasao',
 ('BIHAR','Purba Champaran'):'Purbi Champaran',
 ('BIHAR','Kaimur (Bhabua)'):'Kaimur',
 ('CHHATTISGARH','Koriya'):'Korea', ('CHHATTISGARH','Kawardha'):'Kabirdham',
 ('GUJARAT','Panch Mahals'):'PanchMahal',
 ('JAMMU & KASHMIR','Leh (Ladakh)'):'Leh',
 ('JAMMU & KASHMIR','Rajauri'):'Rajouri',
 ('JHARKHAND','Hazaribag'):'Hazaribagh', ('JHARKHAND','Pakaur'):'Pakur',
 ('MADHYA PRADESH','Chhatarpur'):'Chhattarpur',
 ('MAHARASHTRA','Mumbai'):'Mumbai City',
 ('ODISHA','Sonapur'):'Subarnapur',
 ('PUDUCHERRY','Pondicherry'):'Puducherry',
 ('PUNJAB','Nawanshahr'):'Shahid Bhagat Singh Nagar',
 ('UTTAR PRADESH','Bulandshahr'):'Bulandshahar',
 ('UTTAR PRADESH','Hathras'):'Mahamaya Nagar',
 ('UTTAR PRADESH','Kanpur Dehat'):'Ramabai Nagar',
 ('UTTAR PRADESH','Mahrajganj'):'Maharajganj',
 ('UTTAR PRADESH','Sant Ravidas Nagar Bhadohi'):'Sant Ravidas Nagar',
 ('UTTARAKHAND','Garhwal'):'Pauri Garhwal',
 ('ARUNACHAL PRADESH','Papum Pare'):'Papumpare',
 ('CHHATTISGARH','Janjgir - Champa'):'Janjgir Champa',
 ('GUJARAT','Banas Kantha'):'Banaskantha',
 ('GUJARAT','Sabar Kantha'):'Sabarkantha',
 ('MAHARASHTRA','Mumbai (Suburban)'):'Mumbai Suburban',
 ('UTTAR PRADESH','Siddharthnagar'):'Siddharth Nagar',
 ('UTTARAKHAND','Hardwar'):'Haridwar',
}
for d in ['North West','North','North East','East','Central','West','South West','South']:
    RENAMES[('NCT OF DELHI', d)] = d + ' Delhi'
for d in ['North','West','South','East']:
    RENAMES[('SIKKIM', d)] = d + ' Sikkim'

# splits / multi-parent components:
# (state2011, [2001 districts as printed], [2011 districts], note)
SPLITS = [
 ('ANDAMAN & NICOBAR ISLANDS',['Andamans'],['South Andaman','North and Middle Andaman'],'Andamans split 2006'),
 ('ARUNACHAL PRADESH',['Lower Subansiri'],['Lower Subansiri','Kurung Kumey'],'Kurung Kumey created 2001 (after Census)'),
 ('ARUNACHAL PRADESH',['Dibang Valley'],['Dibang Valley','Lower Dibang Valley'],'Lower Dibang Valley created 2001 (after Census)'),
 ('ARUNACHAL PRADESH',['Lohit'],['Lohit','Anjaw'],'Anjaw created 2004'),
 ('ASSAM',['Kamrup','Barpeta','Nalbari'],['Kamrup','Kamrup Metropolitan','Baksa','Barpeta','Nalbari'],'Kamrup Metropolitan 2003; Baksa 2004 from Barpeta/Nalbari/Kamrup (multi-parent)'),
 ('ASSAM',['Bongaigaon'],['Bongaigaon','Chirang'],'Chirang created 2004'),
 ('ASSAM',['Darrang'],['Darrang','Udalguri'],'Udalguri created 2004'),
 ('BIHAR',['Jehanabad'],['Jehanabad','Arwal'],'Arwal created 2001 (after Census)'),
 ('CHHATTISGARH',['Dantewada'],['Dantewada','Bijapur'],'Bijapur created 2007'),
 ('CHHATTISGARH',['Bastar'],['Bastar','Narayanpur'],'Narayanpur created 2007'),
 ('GUJARAT',['Surat'],['Surat','Tapi'],'Tapi created 2007'),
 ('HARYANA',['Gurgaon','Faridabad'],['Gurgaon','Faridabad','Mewat','Palwal'],'Mewat 2005 from Gurgaon/Faridabad (multi-parent); Palwal 2008 from Faridabad'),
 ('JAMMU & KASHMIR',['Anantnag'],['Anantnag','Kulgam'],'Kulgam created 2007'),
 ('JAMMU & KASHMIR',['Baramula'],['Baramula','Bandipora'],'Bandipora created 2007'),
 ('JAMMU & KASHMIR',['Jammu'],['Jammu','Samba'],'Samba created 2007'),
 ('JAMMU & KASHMIR',['Udhampur'],['Udhampur','Reasi'],'Reasi created 2007'),
 ('JAMMU & KASHMIR',['Srinagar'],['Srinagar','Ganderbal'],'Ganderbal created 2007'),
 ('JAMMU & KASHMIR',['Doda'],['Doda','Ramban','Kishtwar'],'Ramban and Kishtwar created 2007'),
 ('JAMMU & KASHMIR',['Pulwama'],['Pulwama','Shupiyan'],'Shupiyan (Shopian) created 2007'),
 ('JHARKHAND',['Pashchimi Singhbhum'],['Pashchimi Singhbhum','Saraikela Kharsawan'],'Saraikela Kharsawan created 2001 (after Census)'),
 ('JHARKHAND',['Hazaribag'],['Hazaribagh','Ramgarh'],'Ramgarh created 2007; Hazaribag spelling'),
 ('JHARKHAND',['Dumka'],['Dumka','Jamtara'],'Jamtara created 2001 (after Census)'),
 ('JHARKHAND',['Palamu'],['Palamu','Latehar'],'Latehar created 2001 (after Census)'),
 ('JHARKHAND',['Gumla'],['Gumla','Simdega'],'Simdega created 2001 (after Census)'),
 ('JHARKHAND',['Ranchi'],['Ranchi','Khunti'],'Khunti created 2007'),
 ('KARNATAKA',['Kolar'],['Kolar','Chikkaballapura'],'Chikkaballapura created 2007'),
 ('KARNATAKA',['Gulbarga'],['Gulbarga','Yadgir'],'Yadgir created 2009'),
 ('KARNATAKA',['Bangalore Rural'],['Bangalore Rural','Ramanagara'],'Ramanagara created 2007'),
 ('MADHYA PRADESH',['Sidhi'],['Sidhi','Singrauli'],'Singrauli created 2008'),
 ('MADHYA PRADESH',['Guna'],['Guna','Ashoknagar'],'Ashoknagar created 2003'),
 ('MADHYA PRADESH',['East Nimar'],['East Nimar','Burhanpur'],'Burhanpur created 2003'),
 ('MADHYA PRADESH',['Shahdol'],['Shahdol','Anuppur'],'Anuppur created 2003'),
 ('MADHYA PRADESH',['Jhabua'],['Jhabua','Alirajpur'],'Alirajpur created 2008'),
 ('NAGALAND',['Kohima'],['Kohima','Peren'],'Peren created 2004'),
 ('NAGALAND',['Tuensang'],['Tuensang','Kiphire','Longleng'],'Longleng 2004; Kiphire 2004'),
 ('PUNJAB',['Amritsar'],['Amritsar','Tarn Taran'],'Tarn Taran created 2006'),
 ('PUNJAB',['Sangrur'],['Sangrur','Barnala'],'Barnala created 2006'),
 ('PUNJAB',['Rupnagar','Patiala'],['Rupnagar','Patiala','Mohali'],'Mohali (SAS Nagar) 2006 from Rupnagar/Patiala (multi-parent)'),
 ('RAJASTHAN',['Chittaurgarh','Banswara','Udaipur'],['Chittaurgarh','Banswara','Udaipur','Pratapgarh'],'Pratapgarh 2008 from Chittorgarh/Banswara/Udaipur (multi-parent)'),
 ('TAMIL NADU',['Dharmapuri'],['Dharmapuri','Krishnagiri'],'Krishnagiri created 2004'),
 ('TAMIL NADU',['Coimbatore','Erode'],['Coimbatore','Erode','Tiruppur'],'Tiruppur 2009 from Coimbatore/Erode (multi-parent)'),
 ('UTTAR PRADESH',['Etah'],['Etah','Kanshiram Nagar'],'Kanshiram Nagar (now Kasganj) created 2008'),
 ('WEST BENGAL',['Medinipur'],['Paschim Medinipur','Purba Medinipur'],'Medinipur split 2002'),
]

def parse_detail_2001(path):
    h = open(path, encoding="utf-8", errors="replace").read()
    t = re.sub(r"<script.*?</script>", "", h, flags=re.S | re.I)
    t = re.sub(r"<style.*?</style>", "", t, flags=re.S | re.I)
    t = html.unescape(re.sub(r"<[^>]+>", "|", t))
    t = re.sub(r"\s*\|\s*", "|", t)
    def grab2(label):
        m = re.search(re.escape(label) + r"\|+([\d,]+)\|+([\d,]+)\|", t)
        return (int(m.group(1).replace(",", "")), int(m.group(2).replace(",", ""))) if m else (None, None)
    return grab2("Actual Population"), grab2("Male"), grab2("Female")

def main():
    d01 = list(csv.DictReader(open(os.path.join(ROOT, "mospi-2001-parsed.csv"))))
    s01 = list(csv.DictReader(open(os.path.join(ROOT, "mospi-2001-states.csv"))))
    list11 = list(csv.DictReader(open(os.path.join(ROOT, "list-rows.csv"))))
    dist11 = {(MIRROR_TO_2011.get(r["state_mirror"], r["state_mirror"].upper()),
               r["district"]): r for r in list11}
    dist01 = {}
    for r in d01:
        st = S01_TO_2011.get(r["state_2001"], r["state_2001"])
        dist01[(st, r["district"])] = r

    # districts-2001.csv
    src = ("MOSPI Statistical Abstract 2006 Table 1.2 (Census 2001 final), "
           "source: Office of Registrar General of India; "
           "raw-2001/mospi-sa2006-area-population.pdf")
    with open(os.path.join(ROOT, "districts-2001.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["district","state_2001","state_2011_name","persons","males",
                    "females","source","provenance_note"])
        for r in d01:
            st11 = S01_TO_2011.get(r["state_2001"], r["state_2001"])
            w.writerow([r["district"], r["state_2001"], st11, r["persons"],
                        r["males"], r["females"], src,
                        "district as enumerated 2001 (593 districts)"])

    # mirror 2001 recast per 2011 district
    recast = {}
    for (st, name), r in dist11.items():
        fname = r["detail_path"].rsplit("/", 1)[-1]
        (p11, p01), (m11, m01), (f11, f01) = parse_detail_2001(
            os.path.join(RAW, "district", fname))
        if st == "NAGALAND":
            # mirror bug: 2001 columns rotated (Actual=Males, Male=Females,
            # Female=Persons) for all 11 Nagaland districts; verified vs MOSPI
            p01, m01, f01 = f01, p01, m01
        recast[(st, name)] = dict(persons2001=p01, males2001=m01, females2001=f01)

    # build components
    used01, used11, components = set(), set(), []
    for st, parents, children, note in SPLITS:
        components.append(dict(state=st, d01=parents, d11=children,
                               type="split" if len(parents) == 1 else "split-multi-parent",
                               note=note))
        used01.update((st, p) for p in parents); used11.update((st, c) for c in children)
    for (st, name01), r in sorted(dist01.items()):
        if (st, name01) in used01: continue
        name11 = RENAMES.get((st, name01), name01)
        assert (st, name11) in dist11, f"no 2011 match {st} {name01}->{name11}"
        assert (st, name11) not in used11, f"dup 2011 {st} {name11}"
        components.append(dict(state=st, d01=[name01], d11=[name11],
                               type="renamed" if name11 != name01 else "unchanged",
                               note="renamed/spelling" if name11 != name01 else ""))
        used01.add((st, name01)); used11.add((st, name11))
    assert len(used01) == 593, len(used01)
    assert len(used11) == 640, (len(used11), set(dist11) - used11)

    rows, boundary = [], []
    for c in components:
        st = c["state"]
        pop01 = sum(int(dist01[(st, d)]["persons"]) for d in c["d01"])
        pop11 = sum(int(dist11[(st, d)]["persons_list"]) for d in c["d11"])
        rec = sum(recast[(st, d)]["persons2001"] or 0 for d in c["d11"])
        delta = rec - pop01
        unit = " + ".join(c["d01"]) if len(c["d01"]) > 1 else c["d01"][0]
        special = ""
        if st == "MANIPUR" and c["d01"] == ["Senapati"]:
            special = ("2001 Senapati/Manipur excludes Mao-Maram, Paomata, Purul "
                       "sub-divisions (results cancelled; estimated population "
                       "included at state level per MOSPI footnote); 2011 includes them")
        comparable = (delta == 0 and not special)
        status = "comparable" if comparable else "NON-COMPARABLE-flagged"
        note = c["note"]
        if delta != 0:
            note = (note + f" mirror 2001-recast sum differs from official 2001 "
                    f"by {delta:+,} — boundary adjustment or source discrepancy; "
                    f"growth not computed").strip()
        if special: note = (note + " " + special).strip()
        btype = c["type"] + ("+boundary-adjusted" if delta != 0 else "")
        rows.append(dict(
            comparable_unit=unit, state_2011=st,
            districts_2001="; ".join(c["d01"]), districts_2011="; ".join(c["d11"]),
            boundary_type=btype, pop2001=pop01, pop2011=pop11,
            decadal_growth_pct=(f"{(pop11-pop01)/pop01*100:.4f}" if comparable else ""),
            growth_pct_2011_boundaries_recast=(
                "" if special else f"{(pop11-rec)/rec*100:.4f}"),
            comparability_status=status,
            mirror_2001_recast_sum=rec, recast_delta=delta, note=note))
        boundary.append(dict(state_2011=st, districts_2001="; ".join(c["d01"]),
                             districts_2011="; ".join(c["d11"]),
                             boundary_type=c["type"], note=note))

    order = {}
    for r in list11:
        order.setdefault(MIRROR_TO_2011.get(r["state_mirror"], r["state_mirror"].upper()), len(order))
    rows.sort(key=lambda r: (order.get(r["state_2011"], 99), r["comparable_unit"].lower()))
    boundary.sort(key=lambda r: (order.get(r["state_2011"], 99), r["districts_2001"].lower()))

    with open(os.path.join(ROOT, "district-growth-2001-2011.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
    with open(os.path.join(ROOT, "boundary-changes.csv"), "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(boundary[0].keys())); w.writeheader(); w.writerows(boundary)

    # 2001 reconciliation + summary for GROWTH.md (printed; md assembled by hand-check)
    agg = defaultdict(lambda: [0,0,0,0])
    for r in d01:
        a = agg[r["state_2001"]]; a[0]+=1; a[1]+=int(r["persons"]); a[2]+=int(r["males"]); a[3]+=int(r["females"])
    print(f"components={len(rows)} comparable={sum(r['comparability_status']=='comparable' for r in rows)}")
    print("pop2001 sum", sum(r['pop2001'] for r in rows), "pop2011 sum", sum(r['pop2011'] for r in rows))
    print("mirror recast national sum", sum(r['mirror_2001_recast_sum'] for r in rows))
    for r in rows:
        if r["comparability_status"] != "comparable":
            print("NONCOMP", r["state_2011"], r["comparable_unit"], r["pop2001"],
                  r["pop2011"], "delta", r["recast_delta"], r["boundary_type"])
    print("\n2001 state reconciliation (districts, delta P/M/F):")
    for s in s01:
        a = agg[s["state"]]
        print(s["state"], a[0], a[1]-int(s["persons"]), a[2]-int(s["males"]), a[3]-int(s["females"]))
    from collections import Counter
    print(Counter(r["boundary_type"] for r in rows))

if __name__ == "__main__":
    main()
