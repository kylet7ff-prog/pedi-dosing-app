# Pedi dosing guide — working notes (extraction in progress)

## Color bands (from Atlas PTG2A + 2013 manual; consistent across sources)
| Color | Weight kg | Weight lbs | Representative weight used by guide tables |
|---|---|---|---|
| Gray | 3–5 | 6–11 | 4 |
| Pink | 6–7 | 13–15 | 6.5 |
| Red | 8–9 | 18–20 | 8.5 |
| Purple | 10–11 | 22–24 | 10.5 |
| Yellow | 12–14 | 27–31 | 13 |
| White | 15–18 | 33–40 | 17 |
| Blue | 19–23 | 42–51 | 21 |
| Orange | 24–29 | 53–64 | 27 |
| Green | 30–36 | 66–80 | 33 |
| (row) | 40 kg | — | 40 |
| (row) | 45 kg | — | 45 |

Note: representative weights are the midpoints of each band (Gray 4). The guide's
per-color absolute values are computed from these, with rounding that varies by
drug (e.g. epinephrine 0.01 mg/kg x 6.5 kg = 0.065 -> printed 0.06 mg; naloxone
0.1 mg/kg x 6.5 = 0.65 -> printed 0.7 mg). Record printed values verbatim; do not
recompute.

## Sources
- PRIMARY (current doses): EMS Protocol Atlas, parsed from the official Contra Costa
  County EMS Agency "Medical Treatment Guidelines" (latest revision October 2026;
  Atlas statement pages show Effective 2026-10-15). Atlas agency page:
  https://emsprotocolatlas.com/authorities/contra-costa-county-ems-agency
  Official distribution is the Acid Remap portal
  (portal.acidremap.com/sites/ContraCostaCountyEMS/744) — the portal 404s in the
  fetcher and cannot be read directly; Atlas is the readable parse of that same PDF.
- SECONDARY (concentrations + mL as printed): 2013 Contra Costa Prehospital Care
  Manual, Yumpu copy:
  https://www.yumpu.com/en/document/view/17264679/prehospital-care-manual-online-contra-costa-health-services
  Pediatric Drug Reference is manual pp. 173-192. Doses may have changed since 2013;
  mL values only carry forward where the 2013 per-kg dose matches the current dose.
- CURRENT stocked concentrations cross-check: CCCEMSA Minimum Equipment List
  (REV. 26.4.1), ccHealth.org:
  https://www.cchealth.org/home/showpublisheddocument/33018/639184333775470000
  (Adenosine 18 mg; Albuterol 2.5mg/3ml; Amiodarone 150mg/3ml; Atropine 1mg preload;
  Calcium Chloride 1 gm; Dextrose 10% 250 ml; Diphenhydramine 100 mg; Epinephrine
  1:1,000 1mg/1cc; Epinephrine 1:10,000 1mg/10cc; Fentanyl 50 mcg/ml; Glucagon
  1mg/1cc; Lidocaine 2%; Midazolam ampule 10 mg; Naloxone ampule 4 mg; Naloxone IN
  preload 4 mg; Ondansetron ODT 8 mg; Ondansetron vial 8 mg; Sodium Bicarbonate
  50mEq/50cc. NOTE: no morphine on the current equipment list.)

## VERIFIED — Epinephrine (Atlas, read directly by coordinator)
- Epinephrine 0.1 mg/ml, Cardiac Arrest/Bradycardia, 0.01 mg/kg IV/IO:
  Gray 0.04, Pink 0.06, Red 0.08, Purple 0.1, Yellow 0.13, White 0.17, Blue 0.21,
  Orange 0.27, Green 0.33, 40 kg 0.4, 45 kg 0.45 mg. (mL = mg / 0.1 mg/ml:
  0.4, 0.6, 0.8, 1, 1.3, 1.7, 2.1, 2.7, 3.3, 4, 4.5 ml — computed, to verify
  against 2013 printed mL.)
- Epinephrine 1 mg/ml, Anaphylaxis/Severe Asthma, 0.01 mg/kg IM, max 0.3 mg:
  Gray 0.04, Pink 0.06, Red 0.08, Purple 0.1, Yellow 0.13, White 0.17, Blue 0.21,
  Orange 0.27, Green 0.3 (capped), 40 kg 0.3, 45 kg 0.3 mg IM (40/45 rows not
  separately listed in Atlas; capped by the stated max — flag in file).
  (mL = mg / 1 mg/ml, same numbers in ml.)
- Also Atlas: anaphylactic shock with ineffective IM treatment: 0.01 mg/kg IV/IO
  if under 10 kg; 0.1 mg IV/IO otherwise. SQ and IV routes with 1 mg/ml listed
  as Not allowed (pediatric).

## VERIFIED — Subagent D (Atlas): Sodium bicarbonate, Albuterol, Morphine, Fluid bolus, Defib, Cardioversion
- Sodium bicarbonate, indication tricyclic antidepressant overdose with wide QRS
  and hypotension, 1 mEq/kg, Paramedic, no route/max on PDG rows:
  Gray 5, Pink 6.5, Red 8.5, Purple 10, Yellow 12.5, White 17.5, Blue 20,
  Orange 27, Green 36, 40 kg 40, 45 kg 45 mEq. FLAG: several values do not equal
  1 mEq/kg x representative weight (Gray 5 vs 4; Yellow 12.5 vs 13; White 17.5
  vs 17; Blue 20 vs 21; Green 36 vs 33). Recorded verbatim as shown.
  Concentration per current stock: 50 mEq/50 cc = 1 mEq/ml, so mL = mEq numerically.
- Albuterol: NO Contra Costa Pediatric Dosing Guide entry in Atlas. Only 5 mg NEB
  rows (Drug Reference / Pediatric Respiratory Distress). The 2.5 mg NEB per-color
  rows on the Atlas albuterol page belong to MARIN County — do not use.
- Morphine: NO Contra Costa section at all on the Atlas morphine page; CA meds
  index omits morphine from Contra Costa's list; current equipment list has no
  morphine. => Morphine is NOT in the current (2026) guide/formulary. The 2013
  table below is historical only.
- Fluid bolus (Crystalloid), shock/hypotension, 20 ml/kg, max 500 ml:
  Gray 80, Pink 130, Red 170, Purple 210, Yellow 260, White 340, Blue 420,
  Orange 500, Green 500 ml; 40 kg and 45 kg rows ABSENT from Atlas (presumably
  also 500 ml at cap — do NOT fill in; flag as not shown).
- Pediatric Defibrillation: Atlas PDG rows scrambled/unmappable — 14 values + 1
  blank row, out of order: blank, 8, 15, 30, 50, 70, 20, 100, 125, 175, 200, 250,
  300, 150, 360 J. No per-kg label in Atlas rows. Do NOT map to colors.
  Protocol text (2013 P7 and current): defib 2 J/kg first shock, 4 J/kg subsequent.
- Pediatric Cardioversion (Atlas procedure name "Synchronized cardioversion"):
  rows scrambled/unmappable — 19 values + 1 blank: blank, 5, 10, 7, 14, 9, 18, 11,
  22, 28, 36, 44, 30, 60, 38, 76, 40, 80, 45, 90 J. No per-kg label in Atlas rows.
  NOTE: values form 11 exact double pairs (5/10, 7/14, 9/18, 11/22, 14/28, 18/36,
  22/44, 30/60, 38/76, 40/80, 45/90) — consistent with a first-shock set and a
  second-shock set at 2x, but the first-shock values (5,7,9,11,14,18,22,30,38,40,45)
  do not match 0.5 or 1 J/kg x representative weights, so do NOT map to colors.
  Protocol text (2013 P7): cardioversion 0.5-1 J/kg, repeat at 2 J/kg.

## VERIFIED — 2013 manual tables (read directly by coordinator, Yumpu p.190)
- MORPHINE IV, pain management, Concentration = 10 mg/ml, dose 0.05 mg/kg implied:
  Gray Not given; Pink 0.3 mg/0.03 ml; Red 0.4/0.04; Purple 0.5/0.05; Yellow
  0.7/0.07; White 0.8/0.08; Blue 1 mg/0.1 ml [OCR shows "1.1 ml" — arithmetic
  says 0.1 ml; flag as OCR anomaly]; Orange 1-2 mg/0.1-0.2 ml; Green 1-2 mg/
  0.1-0.2 ml; 40 kg 1-2 mg/0.1-0.2 ml; 45 kg 1-2 mg/0.1-0.2 ml. Note: "For
  patients 19 kg and above may titrate in 1-2 mg increments up to 10 mg maximum
  (1 ml). For patients 18 kg and below, dose can be repeated once. Additional
  doses require base approval." HISTORICAL ONLY — not in current guide.
- NALOXONE, respiratory depression, Concentration = 1 mg/ml, Dose = 0.1 mg/kg
  IV or IM, max single dose 2 mg (may be repeated): Gray 0.4 mg/0.4 ml; Pink
  0.7/0.7; Red 0.9/0.9; Purple 1/1; Yellow 1.3/1.3; White 1.7/1.7; Blue 2/2;
  Orange 2/2; Green 2/2; 40 kg 2/2; 45 kg 2/2. Note: "Naloxone is available in
  other concentrations. This chart is correct for 1 mg/ml concentration."

## VERIFIED — Subagent B (Atlas): Dextrose, Diphenhydramine, Fentanyl, Glucagon
All Atlas statement pages opened show Effective 2026-10-15 (Oct 2026 revision
CONFIRMED for these drugs). All rows Paramedic, pediatric, Permission "Not stated"
unless noted. Method note: index-page outlinks open national summary pages; the
California pages were reached via the "California" link on each summary page.
- Dextrose 10%, hypoglycemia, 0.5 g/kg (D10% in entry title). ONLY 7 values shown:
  Gray 2 g/20 mL; Pink 3.5/35; Red 4.5/45; Purple 5.5/55; Yellow 6.5/65; White
  8.5/85; Blue 10 g/100 mL* (* in Atlas with no footnote shown). Orange, Green,
  40 kg, 45 kg NOT SHOWN — do not fill. Note row verbatim: "Note: A repeat dose
  equal to the initial dose and be required based on a repeat BGL." (sic). No
  route / max cap on the Contra Costa rows (do not import other agencies' "max
  125 mL / IV/IO"). 2013 manual printed 45 kg = 22.5 g/225 mL (0.5 g/kg) — the
  current Blue value (10 g, not 10.5 g) suggests a possible 10 g cap marked by
  the "*"; unconfirmed — flag.
- Diphenhydramine, allergic reaction, 1 mg/kg, all 11 values: Gray 5 mg (0.1 mL);
  Pink 6.5; Red 8.5; Purple 10; Yellow 12.5; White 17.5; Blue 20; Orange 25;
  Green 36; 40 kg 40; 45 kg 45 mg. Only the Gray volume (0.1 mL) was confirmed
  before the browser 429 stop — other volumes NOT in Atlas report. Note verbatim:
  "Consider giving one-half dose Diphenhydramine if patient has take or been
  given full dose within one hour." No route / max cap on Contra Costa rows.
  Concentration 50 mg/ml (5 mg = 0.1 mL) -> mL = mg/50; verify vs 2013 printed mL.
  FLAG: Orange 25 mg differs from bicarb Orange 27 mEq (same 1 unit/kg pattern);
  check vs 2013 diphenhydramine table when Yumpu worker reports.
- Fentanyl IN, pain management, 3 mcg/kg IN. "Not given / Not allowed" row first,
  then 9 values in order: 18, 24, 30, 36, 45, 57, 72, 90, 100 mcg IN. 11-band
  mapping incomplete — flag. Natural in-order reading (Not given = Gray):
  Pink 18, Red 24, Purple 30, Yellow 36, White 45, Blue 57, Orange 72, Green 90,
  40 kg 100 (cap), 45 kg not shown — LABEL AS INFERRED FROM ORDER, not confirmed.
  Repeat doses: Contact online medical control. Concentration 50 mcg/ml (current
  stock) -> mL = mcg/50 (0.36, 0.48, 0.6, 0.72, 0.9, 1.14, 1.44, 1.8, 2 ml) —
  computed, verify vs 2013 printed mL if present.
- Fentanyl IV/IO/IM, pain management, 1 mcg/kg. "Not given / Not allowed" row
  first, then 10 values: 6, 8, 10, 12.5, 15, 20, 25, 35, 40, 45 mcg. In-order
  reading (Not given = Gray): Pink 6, Red 8, Purple 10, Yellow 12.5, White 15,
  Blue 20, Orange 25, Green 35, 40 kg 40, 45 kg 45 mcg. Route IV/IO/IM is
  INFERRED (non-IN entry) — flag; verify against PDF. Repeat doses: Contact
  online medical control. Note verbatim: "Note: *Doses greater than 25mcg can be
  titrated to effect beginning with 25mcg increments." mL at 50 mcg/ml: 0.12,
  0.16, 0.2, 0.25, 0.3, 0.4, 0.5, 0.7, 0.8, 0.9 ml — computed, verify vs 2013.
- Glucagon, hypoglycemia. NO per-kg dose shown. Only 4 Atlas rows (values
  collapsed): 0.5 mg (0.5 mL) x3, 1 mg (1 mL) x1. Rule verbatim: "Dosage: 0.5 mg
  up to 19 kg then 1mg" — i.e. 0.5 mg below 19 kg, 1 mg at/above 19 kg; 1 mg is
  the top/max dose shown. Color mapping FROM THE RULE (not from row order):
  Gray/Pink/Red/Purple/Yellow/White = 0.5 mg (0.5 mL); Blue/Orange/Green/40 kg/
  45 kg = 1 mg (1 mL). Concentration 1 mg/ml (1mg/1cc). No route on guide rows
  (adult rows show 1 mg IN/IM; pediatric diabetic-emergency row shows IM).
  Corroboration: 2013 fragment "45 kg 1 mg 1 ml Green (30-36 kg) 1..." — Green 1 mg.

## VERIFIED — Subagent A (Atlas): Adenosine, Amiodarone, Atropine, Calcium chloride
Effective 2026-10-15 verified on Adenosine detail pages. Method note: index
outlinks open national summary pages; California pages reached via the
"California" link. For Adenosine/Amiodarone the absolute per-color doses are NOT
in the CA table — each row links to a per-statement detail page (/s/<id>).
- Adenosine, SVT, Paramedic. NO max cap and NO route stated in the 19 guide rows
  (max 6 mg / max 12 mg appear only in the separate Pediatric Tachycardia protocol
  rows, not the guide). Concentration 3 mg/ml (standard; 6 mg/2 mL vial).
  0.2 mg/kg series (2nd dose), 11 values complete: Gray 0.9, Pink 1.35, Red 1.8,
  Purple 2, Yellow 2.7, White 3.4, Blue 4.2, Orange 5.4, Green 6.6, 40 kg 8,
  45 kg 9 mg. (mL at 3 mg/ml: 0.3, 0.45, 0.6, 0.67, 0.9, 1.13, 1.4, 1.8, 2.2,
  2.67, 3 ml — computed; verify vs 2013 printed mL.)
  0.1 mg/kg series (1st dose), only 8 values: Gray 0.45, Pink 0.66, Red NOT SHOWN,
  Purple 1, Yellow NOT SHOWN, White 1.7, Blue 2.1, Orange NOT SHOWN, Green 3.3,
  40 kg 4, 45 kg 4.5 mg. Missing Red/Yellow/Orange positions inferred ONLY from
  statement-ID gaps (172583, 172587, 172593) — NOT verified values, do not fill.
  (Halving the 0.2 series would give 0.9, 1.35, 2.7 mg — but Pink proves the
  series are not exact halves: 0.66 vs 1.35/2 = 0.675. Flag.)
  (mL at 3 mg/ml for shown values: 0.15, 0.22, [0.3], 0.33, [0.45], 0.57, 0.7,
  [0.9], 1.1, 1.33, 1.5 ml — computed; verify vs 2013.)
  FLAG: implied weights differ between series (0.2 series: 4.5, 6.75, 9, 10, 13.5,
  17, 21, 27, 33, 40, 45 kg). Record verbatim.
- Amiodarone, VF/pulseless VT, 5 mg/kg, Paramedic. GAP: absolute doses NOT
  retrieved — the 10 absolute values live only on per-statement detail pages and
  the batch of detail opens hit HTTP 429 (hard stop; NO retry in this run, per
  the rate-limit rule — no more Atlas requests). 11 PDG rows: 1 "Not allowed"
  (blank, presumably Gray) + 10 rows at 5 mg/kg with values unretrieved. No max
  in guide rows (separate protocol row shows max 300 mg). 2013 printed values:
  40 kg 200 mg/4 ml, 45 kg 225 mg/4.5 ml (50 mg/ml) — use ONLY as 2013 values
  with a flag; current absolute values unverified. Resume path for a later run:
  open https://emsprotocolatlas.com/drugs/amiodarone/CA, follow outlinks 85-95
  singly (not a burst) after the rate-limit window.
- Atropine, symptomatic bradycardia, 0.02 mg/kg, max 0.5 mg on every row, no route
  in guide rows. 8 values: Gray 0.1, Pink 0.13, Red 0.17, Purple 0.2, Yellow 0.25,
  White 0.35, Blue 0.42, Orange 0.5 mg; Green, 40 kg, 45 kg NOT SHOWN (cap already
  reached at Orange — presumably also 0.5 mg, NOT filled in). Implied weights:
  5, 6.5, 8.5, 10, 12.5, 17.5, 21, 25 kg. One extra PDG row: asystole, BLANK dose
  (no atropine dose for asystole in the guide). Concentration 0.1 mg/ml -> mL:
  1, 1.3, 1.7, 2, 2.5, 3.5, 4.2, 5 ml — computed; verify vs 2013 printed mL.
  FLAG: Orange implied weight 25 kg here and in diphenhydramine, vs 27 in
  sodium bicarbonate — check vs 2013 tables.
- Calcium chloride: NO Pediatric Dosing Guide entry for Contra Costa (9 rows, all
  adult: hyperkalemia 1 gm, HF tetany 500 mg, asystole/PEA hyperkalemia 1 gm,
  crush 1 g). "No PDG entry" is not "no pediatric calcium dose anywhere" — but
  no per-color calcium entry exists in the current guide parse. (2013 manual may
  have a pediatric calcium table — historical only if found.)

## VERIFIED — Subagent C (Atlas): Lidocaine, Midazolam, Naloxone, Ondansetron
Lidocaine statement pages show Effective 2026-10-15. Band labels not printed on
Atlas rows — assignment by smallest→largest order. Volumes captured ONLY for
Lidocaine (statement-page quotes); Midazolam/Naloxone/Ondansetron volumes NOT
verified at statement level (429 interruptions; rows read via browser.find).
- Lidocaine, pain management for IO placement, 0.5 mg/kg, no max on PDG rows,
  route IO by indication. Gray Not given (Not allowed); Pink 3 mg/0.15 ml;
  Red 4/0.2; Purple 5/0.25; Yellow 7/0.35; White 9/0.45; Blue 10/0.5; Orange
  14/0.7; Green 16/0.8; 40 kg 20 mg/1 ml; 45 kg NO VALUE in Atlas. Concentration
  20 mg/ml (2%) confirmed by dose/volume (3 mg = 0.15 ml).
- Midazolam Status Epilepticus, 0.2 mg/kg IM; 0.2 mg/kg IN, no max shown. 9 values:
  Gray 1 mg IM/IN; Pink 1.4; Red 1.8; Purple 2.2; Yellow 2.8; White 3.6; Blue 4.6;
  Orange 5; Green 10 mg; 40/45 kg NO VALUES. Trailing blank row: Contact online
  medical control. FLAG: 10 mg jump from 5 mg with no cap shown (likely the
  10 mg max, but NOT stated — do not fill 40/45). Concentration 5 mg/ml (from
  2013 table: 4 mg = 0.8 ml) -> mL computed: 0.2, 0.28, 0.36, 0.44, 0.56, 0.72,
  0.92, 1, 2 ml — verify vs 2013 printed mL.
- Midazolam Non Seizure, behavioral emergency / sedation for cardioversion,
  0.1 mg/kg, no route/max on rows. TWELVE values: Gray 0.5, Pink 0.75, Red 0.85,
  Purple 1, Yellow 1.25, White 1.75, Blue 2, Orange 2.75, Green 3.25, 40 kg 4,
  45 kg 4.5, PLUS extra 5 mg, band unknown. FLAG: 12 values for 11 bands; the
  extra 5 mg is consistent with a 50 kg row at 0.1 mg/kg (2013 admin page: "If
  50 kg or greater, utilize adult dosages") but NOT labeled — record as
  unassigned 12th value with that note. Trailing blank row: Contact online
  medical control. 2013 printed values match current exactly for 40/45 kg
  (4 mg/0.8 ml, 4.5 mg/0.9 ml) at 5 mg/ml. mL computed at 5 mg/ml: 0.1, 0.15,
  0.17, 0.2, 0.25, 0.35, 0.4, 0.55, 0.65, 0.8, 0.9, [1.0] ml — verify vs 2013.
- Naloxone, respiratory depression (opioid), 0.1 mg/kg, max 2 mg. 7 values:
  Gray 0.4, Pink 0.7, Red 0.9, Purple 1, Yellow 1.3, White 1.7, Blue 2 mg;
  Orange/Green/40/45 kg NOT SHOWN in Atlas. No route on PDG rows (2013: IV or
  IM). Concentration 1 mg/ml -> mL = mg numerically. Current 7 values match 2013
  table exactly; 2013 shows Orange/Green/40/45 = 2 mg/2 ml (at cap).
- Ondansetron IV/IO/IM, nausea/vomiting. NO per-kg formula row shown. Gray Not
  allowed; Pink 1 mg IM/IO/IV max 4 mg; Red 2; Purple 3; Yellow 4 mg max 4 mg;
  White/Blue/Orange/Green/40/45 kg NOT SHOWN. Extra rows: routes-only ("IM; IO;
  IV", no dose) and "motion sickness" blank. (Per-kg likely 0.15 mg/kg rounded to
  whole mg — NOT stated; do not assert.)
- Ondansetron ODT, nausea/vomiting. NO per-kg row. Gray Not allowed; Pink 4 mg PO
  max 4 mg; Red/Purple/Yellow/White/Blue/Orange/Green/40/45 kg NOT SHOWN. Extra
  "motion sickness" blank row. Only ONE absolute value in Atlas.
- Totals: 6 PDG entries across the 4 drugs (matches Atlas authority page count);
  51 PDG rows for primary indications. No entry has a full 11 absolute values.

## FILL RULE (decided by coordinator — applies in final files)
Where a max cap is EXPLICITLY stated on the guide rows AND already reached at a
smaller band, the larger bands take the cap value, labeled "at stated max cap
(not separately listed in Atlas parse)": epinephrine 1 mg/ml 40/45 kg = 0.3 mg;
atropine Green/40/45 kg = 0.5 mg; naloxone Orange/Green/40/45 kg = 2 mg;
ondansetron IV/IO/IM White/Blue/Orange/Green/40/45 kg = 4 mg. Do NOT apply
where no cap is stated (midazolam SE 40/45 kg; amiodarone; dextrose Orange+;
fentanyl IN 45 kg; lidocaine 45 kg; adenosine 0.1 mg/kg Red/Yellow/Orange).

## PENDING (1 subagent running)
- Yumpu: all 2013 tables (concentrations + mL as printed)

## TO VERIFY AFTER SUBAGENTS RETURN
- Sodium bicarbonate Atlas values vs 2013 printed values (cross-check mapping).
- Defib/cardioversion: 2013 note pp.180-181 per-color energies vs Atlas raw values.
- Any drug where current per-kg dose differs from 2013 per-kg dose -> mL must be
  recomputed from current dose / concentration, flagged as computed, NOT copied
  from 2013.
- Epinephrine 1 mg/ml 40/45 kg rows (Atlas shows only 9 values; capped at 0.3).
- Confirm no other PTG2A entries exist beyond the ~23 listed in the task brief.
