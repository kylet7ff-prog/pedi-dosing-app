# Pedi app — defib / cardioversion cross-check + NEMSIS log scoping
Prepared 2026-12-03 (13:30 PT) by proactivity research. Companion to
`_WORKING_NOTES.md`. Nothing here ships into the app until verified against
the CURRENT (Oct 2026) LEMSA guide — see flags.

## 1. Defibrillation energies — 2013 manual, verified verbatim
Source: 2013 Contra Costa Prehospital Care Manual, manual pp. 180–181,
Yumpu copy, page view opened 2026-12-03:
https://www.yumpu.com/en/document/view/17264679/prehospital-care-manual-online-contra-costa-health-services/180
Table title: "DEFIBRILLATION ZOLL Energy Selection", columns COLOR | First |
Second | Maximum. Values read in smallest→largest order (OCR lists them
bottom-up on the page; mapping below follows the COLOR labels printed with
each row):

| Color / weight | First (J) | Second (J) | Maximum (J) |
|---|---|---|---|
| Gray (3–5 kg) | 8 | 15 | 30 |
| Pink (6–7 kg) | 10 | 20 | 50 |
| Red (8–9 kg) | 15 | 30 | 75 |
| Purple (10–11 kg) | 20 | 30 | 100 |
| Yellow (12–14 kg) | 20 | 50 | 120 |
| White (15–18 kg) | 30 | 50 | 150 |
| Blue (19–23 kg) | 30 | 75 | 150 |
| Orange (24–29 kg) | 50 | 100 | 200 |
| Green (30–36 kg) | 50 | 120 | 200 |
| 40 kg | 75 | 150 | 200 |
| 45 kg | 75 | 150 | 200 |

Corroboration: P4 protocol in the same manual — defib 2–4 J/kg, then
4 J/kg, higher levels not to exceed 10 J/kg or the adult maximum. The table
values are ZOLL discrete energy steps rounded from 2 J/kg / 4 J/kg, so they
are internally consistent — but they are 2013 values.

FLAG — DO NOT SHIP AS CURRENT: `_WORKING_NOTES.md` records the current
Atlas (Oct 2026 revision) defib rows as scrambled/unmappable (14 values +
1 blank: blank, 8, 15, 30, 50, 70, 20, 100, 125, 175, 200, 250, 300, 150,
360 J). Note the 2013 set contains 8/15/30 but NOT 70/125/175/250/300/360,
so the current guide's defib energies may differ from 2013. Verify against
the current LEMSA PDF / Atlas detail pages before any joule goes in the app.

## 2. Cardioversion — conflict flagged, do not map yet
- Same 2013 page, printed note verbatim: "Cardioversion energy dosages are
  equal to first and second energy levels. Cardioversion in pediatric
  patients requires base hospital direction."
- That note CONFLICTS with the P7 protocol in the same manual:
  synchronized cardioversion 0.5–1 J/kg, repeat at 2 J/kg (i.e. about half
  the defib energies), and with the current Atlas cardioversion parse in
  `_WORKING_NOTES.md` (11 exact double pairs 5/10, 7/14, 9/18, 11/22,
  14/28, 18/36, 22/44, 30/60, 38/76, 40/80, 45/90 J — first values track
  ~1 J/kg × representative weight, second = 2× first).
- The 2013 note may be truncated/misread by OCR, or "first and second
  energy levels" may refer to something narrower than the defib table.
  Do NOT put cardioversion = defib energies in the app. Resolve against
  the current guide; the Atlas pair structure is a hypothesis to verify,
  not a conclusion. The "requires base hospital direction" line should be
  shown in the app if it survives into the current guide.

## 3. Dextrose 10% — 2013 table confirms a current-guide discrepancy
Same 2013 page, verbatim: concentration 0.1 g/ml, dose 0.5 g/kg IV.
Gray 2 g/20 ml; Pink 3.5/35; Red 4.5/45; Purple 5.5/55; Yellow 6.5/65;
White 8.5/85; Blue 11 g/110 ml; Orange 14 g/140 ml; Green 17 g/170 ml;
40 kg 20 g/200 ml; 45 kg 22.5 g/225 ml.
Current Atlas (per `_WORKING_NOTES.md`) shows only 7 values, ending at
Blue 10 g/100 ml* (* with no footnote shown) — NOT the 2013 Blue value
of 11 g. That suggests a 10 g cap (or other change) in the current guide.
Do NOT carry the 2013 Orange/Green/40/45 kg dextrose values forward;
Orange+ is unverified in the current guide.

## 4. NEMSIS XML log export — what the log must capture
Current standard is NEMSIS 3.5 (v3.5.0 data dictionary). Field set below
is from the NEMSIS 3.5 element lists (CT OEMS memo / MA MATRIS AR 5-403,
both reproducing the national dictionary):
- Per medication: eMedications.01 Date/Time Medication Administered;
  eMedications.03 Medication Administered (coded list, ~90 values);
  eMedications.04 Route; eMedications.05 Dosage; eMedications.06 Dosage
  Units; eMedications.09 Medication Crew ID; eMedications.10 Role/Type of
  Person Administering Medication.
- Per shock / procedure: eProcedures.01 Date/Time Procedure Performed;
  eProcedures.03 Procedure (coded list, 117 values); eProcedures.05 Number
  of Attempts; eProcedures.06 Procedure Successful; eProcedures.10
  Role/Type of Person Performing the Procedure.
- Context per call: patient weight band/color, eProtocols.01 Protocols Used.
- OPEN: NEMSIS has no obvious dedicated "joules delivered" element in the
  listed eProcedures fields — how a shock's energy is represented (procedure
  code + notes/comment, or a state custom element) must be confirmed with
  the ImageTrend admin. Do not design the export around a guessed field.
- Precedent that this path is real: OneDose–ImageTrend Elite integration
  (announced 2026-05-05, Firehouse) transfers NEMSIS-formatted structured
  data — patient weight, medications administered, dosage, therapeutic
  interventions, protocol references, event timestamps — from a clinical
  app straight into ImageTrend Elite. BUT that was a vendor integration,
  not a user uploading an XML file. Whether Contra Costa's ImageTrend
  Elite accepts a standalone app's XML import (vs. API/integration, vs.
  manual re-entry from a readable timeline) must be confirmed with the
  agency / ImageTrend admin before promising "import into ImageTrend PCR".
  Design should also offer a human-readable timeline/share fallback.

## 5. County-website theme — unresolved, needs one Kyle answer
- contracosta.ca.gov opened 2026-12-03: it is a CivicPlus site; the text
  fetch carries no palette, and no official county brand palette/hex codes
  turned up in search. Do not invent hex codes for it.
- Ambiguity to settle in Brainstorm: "based on the Contra Costa County
  website" could mean contracosta.ca.gov, ccHealth.org (where the LEMSA
  guide lives), or the ConFire livery Kyle already chose for the Morning
  Brief Dashboard (black upper cab / red body / gold lettering). Designer
  SPA needs Kyle to pick one before theming.

## 6. Still open (not attempted here — would duplicate or risk a block)
- Amiodarone absolute per-color doses: Atlas detail pages hit HTTP 429;
  `_WORKING_NOTES.md` says no Atlas retry in that run. Do not re-hit Atlas
  until the rate-limit window has passed; resume singly via
  https://emsprotocolatlas.com/drugs/amiodarone/CA outlinks 85–95.
- Yumpu 2013 full-table extraction (concentrations + mL as printed) was
  listed as a running subagent in `_WORKING_NOTES.md`; this file only adds
  the pp. 180–181 spread verified above.
- Build approach (native bundled vs. native + update check vs.
  cross-platform) is still awaiting Kyle's answer in the main chat
  (assistant asked 2026-12-03 21:23 UTC). This file does not re-ask it.
