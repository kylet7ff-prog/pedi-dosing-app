# Designer Specs — Pediatric Dosing App (PediTape)

**Author:** SPA Designer, 2026-12-03.
**Implements:** `docs/design.md` (approved by Kyle 2026-12-03).
**Consumed by:** plan Phase 6 (`docs/plans/2026-12-03-pediatric-dosing-app.md`, Tasks 6.1–6.2). Task 6.1 transcribes §3–§6 into `PediDosing/Views/Theme.swift` and the view files; Task 6.2 implements §9.
**Theme source — RESOLVED:** the plan's Phase 6 gate left the theme source open (contracosta.ca.gov vs ccHealth.org vs ConFire livery). Kyle resolved it: **ConFire colors** — the engine-livery palette already used in his Morning Brief Dashboard and in the app preview (`~/workspace/spa-ios-app/preview/index.html`). Every hex in §3 is transcribed from that preview's stylesheet; no hex in this spec is invented. Where the preview defines only a light appearance, §3 derives the dark-appearance value from another color the preview itself uses on dark surfaces (each such token says so).
**Branding — Kyle's direction (2026-12-03, given on the preview):** the header reads **CONTRA COSTA FIRE**, with the line under it exactly **Medication Dosing Guide** (§5) — Kyle changed the subline from "Pediatric Dosing Guide" on 2026-12-03 when the adult section joined the app.
**Amendment — Kyle's direction (2026-12-03, during Phase 6):** on Color detail, the medications are presented as **large selectable buttons** that lead to each medication's page (§6.7, §7.2). On Medication detail, the **draw-up volume (mL) is the highlighted, most prominent element — ahead of the dose** — because the mL is what the paramedic acts on; the guide notes get prominent, set-apart treatment and are **shown in full** (§7.3). This supersedes the dose-first hierarchy the screen was originally built with (plan Task 3.4's "dose text, largest font on screen"); the plan records the same amendment under Phase 6.

---

## 1. Screen list

| # | Screen | SwiftUI view | Purpose (one sentence) |
|---|---|---|---|
| 1 | Home — PediTape colors | `HomeColorListView` | First screen on open: every PediTape color with its weight range, smallest to largest, one tap from the dosing data. |
| 2 | Color detail — medications | `ColorDetailView` | One color: the CARDIAC ARREST button first, then every medication the guide doses for that color. |
| 3 | Medication detail | `MedicationDetailView` | One medication for one color: dose, mL to draw up, concentration, guide notes verbatim, and the RECORD button. |
| 4 | Cardiac arrest | `CardiacArrestView` | One color: its arrest medications and — only when the guide carries them — its defibrillation joule settings, each recordable. |
| 5 | Current call log | `CallLogView` (no argument) | The active call's recorded interventions in time order, with Start New Call and both exports. |
| 6 | Past calls | `PastLogsView` | Ended call logs, most recent first; open, export, or delete each. |
| 7 | Past call log | `CallLogView(log:)` | One ended call's records with both exports (same view as #5, fixed log). |

## 2. Navigation map

Navigation pattern: a single `NavigationStack` rooted at Home (design: no navigation deeper than Home → Color → Medication). No tab bar — the app has one job and one stack.

- **Home** → tap a color row → **Color detail**. Back returns to Home.
- **Home** → toolbar `Current Call` → **Current call log**. Back returns to Home.
- **Home** → toolbar `Past Calls` → **Past calls** → tap a log → **Past call log**. Back returns step by step.
- **Color detail** → tap CARDIAC ARREST → **Cardiac arrest**. Back returns to Color detail.
- **Color detail** → tap a medication row → **Medication detail**. Back returns to Color detail.
- No modals except: the iOS share sheet (exports, screens #5/#7 and the Past calls context menu) and the delete confirmation dialog (screen #6) — the app's only confirmation, because deletion is its only destructive action.
- **Going back (Kyle's direction, 2026-12-03):** every pushed screen goes back up one layer two ways — the system back button, and the **native left-to-right edge swipe** (NavigationStack's interactive pop gesture): medication → its color screen, color screen → Home, arrest view → its color screen. This is a requirement, not a default to take for granted: no screen may hide the back button, install a custom gesture that competes with the edge swipe, or otherwise disable the interactive pop. (Confirmed in the Phase 6 audit: no view in the app does any of these.)

## 3. Palette tokens

**Superseded in Phase 9 (Kyle, 2026-12-04):** the tables below now carry the **unified preview palette** — the values both preview copies were unified on at Kyle's direction on 2026-12-03 (the in-app preview's colors), which the app follows as the single source of truth. The original transcription below came from the file preview's old stylesheet (the maroon `#6D0D0D` family); those values no longer apply anywhere. Token names are unchanged.

Transcribed from the unified preview stylesheet (`:root` custom properties, the dark `:root`, and the BAND_COLORS table). Token names below are the names `Theme.swift` uses. "Dynamic" tokens carry a light and a dark value.

### 3.1 Core tokens

| Token | Light | Dark | Preview source | Role |
|---|---|---|---|---|
| `black` | `#101114` | `#0B0C0E` | `--black` | Branding header background; defib panel background. |
| `maroon` | `#B5121B` | `#D8232F` | `--red` | Primary action fill (RECORD buttons). (Token name retained from Phase 6; the value is the unified red, not the old maroon.) |
| `red` | `#B5121B` | `#D8232F` | `--red` | Chevron stripe (with `gold`); pressed states. |
| `arrestRed` | `#B5121B` | `#D8232F` | `--red` | CARDIAC ARREST button fill; record-count badge fill. |
| `arrestRedDark` | `#8C0E15` | `#B5121B` | `--red-dark` | CARDIAC ARREST button border and bottom edge. |
| `gold` | `#B98A1C` | `#C99B27` | `--gold` | Chevron stripe (with `red`); guide-notes panel border. |
| `goldLight` | `#E3B83C` | same | `--gold-bright` | Accent text on `black` (defib headings, defib row labels). |
| `goldPale` | `#FDF3D7` | same | Phase 6 status highlight | Highlight fill behind status text; never a text color. (No longer the draw-up hero fill — see `volumeHeroBackground`.) |
| `steel` | `#33383F` | same | adult header / landing button color | ADULT header block; ADULT landing button. |
| `paper` | `#F4F2EE` | `#131416` | `--bg` | Screen background. |
| `card` | `#FFFFFF` | `#1D1F23` | `--surface` | Row and card background. |
| `surface2` | `#ECEAE4` | `#26282D` | `--surface2` | Lower-emphasis surface. |
| `ink` | `#17181A` | `#F2F0EA` | `--ink` | Primary text, including all dose and volume text. |
| `muted` | `#4C4F55` | `#B6B9BF` | `--ink2` | Secondary text (weight ranges, routes, timestamps' supporting text, footer). |
| `line` | `#D8D4C9` | `#3A3D44` | `--line` | Row borders and dividers. |
| `headerSubtle` | `#CFC7AE` | same | header subline color | The "Medication Dosing Guide" line and supporting text on the `black` branding header. |
| `accentText` | `#B5121B` | `#E3B83C` | `--red`; dark = `--gold-bright` | Section titles and emphasized labels that sit directly on the screen background. |
| `notesBackground` | `#FFFFFF` | `#1D1F23` (= dark `card`) | `--surface` | Guide-notes panel fill on medication detail (with a 1.5 pt `gold` border). |
| `volumeHeroBackground` | `#FDF0F0` | `#2A1517` | `.volhero` | Draw-up volume hero fill on medication detail (with a 2 pt unified-red border). |

The asset-catalog **AccentColor** is the unified red `#B5121B`, so system-tinted controls (toolbar items, links) match the RECORD buttons.

### 3.2 PediTape band colors

From the unified preview's BAND_COLORS table (background + paired foreground). A band color is **identification, never the only carrier of meaning** — the band's name and weight range are always shown as text beside it (§9.5).

| Band | Hex | Paired text color |
|---|---|---|
| Gray | `#8A8D8F` | white |
| Pink | `#D6336C` | white |
| Red | `#C1272D` | white |
| Purple | `#6C3483` | white |
| Yellow | `#F2C200` | `#1C1A05` |
| White | `#F4F4F2` | `#17181A` |
| Blue | `#1F6FB2` | white |
| Orange | `#E67E22` | white |
| Green | `#2E8B57` | white |
| 40 kg / 45 kg | `#F4F4F2` | `#17181A` |

In the app, Home rows use the band color as a **25%-opacity row tint** over `card` (the treatment built in Task 3.2), with the band name in `ink` and the weight range in `muted`. Unknown/future band names fall back to Gray `#8A8D8F`. Matching is by name substring, as built (the synthetic fixture's Testred/Testblue/Testgreen resolve to Red/Blue/Green); names containing "kg" resolve to the White treatment (the 40 kg / 45 kg rows).

### 3.3 Contrast (WCAG, computed from the hex values above)

Every text/background pair the design uses meets WCAG AA (≥ 4.5:1 for normal text, ≥ 3:1 for large text):

> **Phase 9 note (2026-12-04):** the ratios in this table were computed for the superseded Phase 6 palette and are retained as its record. The unified palette's pairs were recomputed at reconciliation and are pinned by `ThemeTests` (ink on paper/card ≥ 4.5:1 in both appearances; muted on paper ≥ 4.5:1; white on the unified red ≥ 4.5:1 light / ≥ 5:1 dark; header pairs on `black` ≥ 4.5:1; ink and red on the volume-hero fill ≥ 4.5:1 in both appearances).

| Pair | Ratio |
|---|---|
| `ink` on `paper` (light) | 16.29:1 |
| `ink` on `card` (light) — dose/volume text | 17.40:1 |
| `muted` on `paper` (light) | 6.82:1 |
| `maroon` on `paper` (light) — section titles | 11.47:1 |
| white on `arrestRed` — CARDIAC ARREST label (large) | 6.48:1 |
| white on `maroon` — RECORD label | 12.25:1 |
| white on `red` — RECORD pressed state | 6.57:1 |
| `goldLight` on `black` — defib headings | 11.32:1 |
| `headerSubtle` on `black` — header subtitle | 11.18:1 |
| black on `gold` — record-count badge text (preview treatment) | 8.68:1 |
| `ink` on `goldPale` — status text | 15.73:1 |
| `ink` (white) on dark `card` `#262626` | 15.13:1 |
| dark `muted` `#CFC7AE` on dark `paper` `#1A1A1A` | 10.30:1 |

## 4. Typography tokens

System font only; **Dynamic Type text styles only — no fixed point sizes anywhere** (spec or code), so every screen scales to the largest accessibility sizes (§9.2).

| Token | Text style | Weight | Used for |
|---|---|---|---|
| `volumeHero` | `.largeTitle` | black | The draw-up volume on Medication detail — the highlighted, most prominent text on the screen (Kyle's amendment; §7.3). |
| `dose` | `.title` | bold | The dose text on Medication detail — second in the hierarchy, directly under the draw-up volume (§7.3). |
| `volume` | `.title2` | semibold | Dose and joule values on Cardiac arrest rows; "Draw up …" lines outside Medication detail. |
| `screenTitle` | `.title3` | bold | Branding header line 1 (§5). |
| `rowTitle` | `.headline` | (system) | Color names, medication names, log record names, shock labels. |
| `body` | `.body` | (system) | Guide notes, concentration supporting text, log dose lines. |
| `secondary` | `.subheadline` | (system) | Weight ranges, record counts, supporting lines. |
| `footer` | `.footnote` | (system) | Guide version/date footer. |
| `arrestButton` | `.title2` | black (heavy) | CARDIAC ARREST button label. |
| `recordButton` | `.title3` | bold | RECORD button labels. |
| `medicationButton` | `.title3` | bold | Medication names on Color detail's selectable medication buttons (§6.7). |
| `sectionTitle` | `.headline` | bold, uppercase rendering | Section headers ("Cardiac Arrest Medications", "Defibrillation"). |

## 5. Branding

Applies to the **Home screen header** (the app's front door, matching the preview's page header) and the launch screen (§11). Other screens keep their navigation titles — branding does not repeat inside the stack.

- A full-width header band at the top of Home, above the color list, background `black`:
  - Line 1: **CONTRA COSTA FIRE** — `screenTitle` token, white, letter-spaced slightly (preview: weight 800, the agency accent in `goldLight`; in the app the whole line is white with the chevron carrying the gold).
  - Line 2, directly under it, exactly: **Medication Dosing Guide** — `.subheadline`, color `headerSubtle`.
- Directly under the band, the **chevron stripe**: 10 pt tall, full width, diagonal stripes alternating `red` and `gold` (the ConFire chevron from the rigs, the dashboard, and the preview).
- VoiceOver: the two lines are one accessibility element labeled "Contra Costa Fire. Medication Dosing Guide." (§9.3).
- Exact copy is Kyle's: line 1 is `CONTRA COSTA FIRE`, line 2 is `Medication Dosing Guide` — no other wording, no "LEMSA" in the header.

## 6. Component specs

### 6.1 CARDIAC ARREST button (Color detail)
- Full width, first element on the screen, pinned above the medication list so it never scrolls away (built in Task 3.3; do not restructure).
- Fill `arrestRed`, 3 pt border `arrestRedDark`, corner radius 14, label `CARDIAC ARREST` in `arrestButton` type, white.
- Minimum height **72 pt** (preview's arrest button; above the 56 pt floor in §9.1).
- Accessibility identifier `cardiacArrestButton` (existing). VoiceOver per §9.3.

### 6.2 RECORD buttons (Medication detail, Cardiac arrest)
- Fill `maroon`, label `RECORD` in `recordButton` type, white, corner radius 10. Pressed state fill `red`.
- Minimum height **56 pt**, and on Medication detail and on each Cardiac arrest row the button spans the full content width — a gloved thumb should not have to aim (the arrest-view buttons built in Phase 3 are small text buttons; Task 6.2 brings them to this spec).
- One tap records; no confirmation dialog, ever (§9.4). A successful record shows the "Recorded HH:mm:ss" confirmation text (`recordConfirmation`).

### 6.3 Rows (Home colors, medication list, log records, past calls)
- Minimum height **56 pt** (built; keep). Home rows: band tint per §3.2, name `rowTitle`/`ink`, weight range `secondary`/`muted`.
- Log defibrillation records render distinctly: ⚡ symbol **plus** the word "Defibrillation" plus joules (symbol is decoration; the word carries the meaning, §9.5).

### 6.4 Defibrillation panel (Cardiac arrest)
- The preview treats defib as a dark panel; in the app's list, the Defibrillation section's rows sit on `black`: section label and shock labels in `goldLight`, joule values in white `volume` type, each shock's RECORD button per §6.2.
- The section exists **only** when the guide carries defib settings for the color (Task 3.5 rule — no data, no section, no placeholder joules).

### 6.5 Guide version footer (Home)
- Below the color list: `Guide: <version> — <date>` in `footer` type, `muted` (built in Task 3.1; keep exact format — the design requires the displayed data's version/date to always be visible).

### 6.6 Record-count badge (Home toolbar)
- On the `Current Call` toolbar item when the active call has records: count in black text on a `gold` capsule (preview's log-button badge treatment).

### 6.7 Medication buttons (Color detail) — Kyle's amendment
- Each medication on Color detail is a **large selectable button**, not a plain list row: full-width `card` fill, 2 pt `line` border, corner radius 12, minimum height **64 pt**, the medication name in `medicationButton` type with a trailing chevron — it must read as a button you tap, because under pressure nobody should have to guess what is tappable.
- The buttons sit in the list below the CARDIAC ARREST button with row separators hidden and spacing between them; navigation is unchanged (tap → Medication detail).
- **Name only (Kyle's refinement, 2026-12-03):** a medication button shows the guide entry's **name and nothing else** — no dose, no mL, no concentration or indication lines on the color screen. Dose and volume live only on the medication's own page (§7.3). This loses no information: the guide's entry names already carry their distinguishing context (e.g. the two Epinephrine concentrations and the two Midazolam indications are separate named entries).

---

## 7. Screen-by-screen specs

Layout language is SwiftUI. All screens: content clear of the status bar and home indicator via the system safe area (NavigationStack/List defaults — no custom insets), background `paper`, text `ink` unless a token says otherwise.

### 7.1 Home — `HomeColorListView`
- **Layout:** vertical stack: branding header (§5) → color `List` → guide footer (§6.5). Navigation title `PediTape Colors`.
- **Rows:** one per color, sorted smallest → largest by representative weight (built). Row content: color name (leading) + weight range `"<min>–<max> kg"` (trailing), tint per §3.2, min height 56.
- **Toolbar:** leading `Current Call` (with §6.6 badge; identifier `currentCallButton`), trailing `Past Calls` (identifier `pastCallsButton`).
- **States:** loaded (the list). Empty cannot occur — the validator guarantees ≥ 1 color and the store always holds a guide (bundled fallback). Loading/error states: none; the store loads synchronously at launch from on-device data.
- **Controls:** color row → Color detail; toolbar items per §2.

### 7.2 Color detail — `ColorDetailView`
- **Layout:** vertical stack: CARDIAC ARREST button (§6.1) pinned at top → medication `List`. Navigation title = the color's name.
- **Rows:** the medications are §6.7 selectable buttons — name in `medicationButton` type, min height 64, in guide order; only medications with a dose for this color (built).
- **States:** a color always has ≥ 1 medication in a valid guide; no empty state is specified (the fixture and the real guide both dose every band for at least one medication — if a future guide broke that, the list would simply be shorter; no placeholder rows).
- **Controls:** arrest button → Cardiac arrest; medication row → Medication detail.

### 7.3 Medication detail — `MedicationDetailView`
- **Layout:** single scrolling column (content must scroll rather than clip at the largest text sizes, §9.2): draw-up volume hero → dose → concentration → guide notes panel → recorded confirmation (when present) → RECORD button (§6.2).
- **Hierarchy (Kyle's amendment — the mL is the point of this screen):** the **draw-up volume is first and most prominent**: a highlight panel (`goldPale` fill, corner radius 14) carrying a `DRAW UP` caption (`sectionTitle` type, `maroon`) over the volume text verbatim from the guide in `volumeHero` type. Because the panel is a fixed light highlight in both appearances, its text uses the fixed dark tokens (`black` for the volume, `maroon` for the caption) — never the dynamic `ink`, which is white in dark appearance. The **dose** follows directly under the panel in `dose` type — prominent, but second. Concentration under that (`body`, `muted`).
- **Fallback:** when the guide gives no volume for the dose, there is no panel and the dose text itself takes the `volumeHero` treatment — the screen's hero is always the number the paramedic acts on.
- **Guide notes — prominent and complete:** the notes sit in their own set-apart panel (`notesBackground` fill, `line` border, corner radius 12) headed `Guide notes` (`sectionTitle` type, `accentText`), with the guide's text **verbatim and in full — never truncated, never summarized** (the screen scrolls to fit them). Notes absent → panel omitted.
- **States:** no dose for the color cannot occur (the list only links medications that have one). Notes absent → panel omitted. After a record: the confirmation line appears with the exact recorded time.
- **Controls:** RECORD (identifier `recordDoseButton`) per §6.2/§9.4.

### 7.4 Cardiac arrest — `CardiacArrestView`
- **Layout:** `List` with sections: recorded-confirmation section (only after a record), `Cardiac Arrest Medications`, then `Defibrillation` (§6.4) only when data exists. Navigation title `Cardiac Arrest`.
- **Medication rows:** name (`rowTitle`), dose (`volume` type, bold), `Draw up <volume>` when present, RECORD button (§6.2, full width).
- **Defib rows:** `First shock` / `Subsequent shocks` label + the guide's joule text (`volume` type) + RECORD button (`recordFirstShockButton` / `recordSubsequentShockButton`).
- **States:** no arrest medications for a color → the medications section is empty (valid guides dose arrest meds per band; no placeholder). No defib entry → section omitted entirely (§6.4).
- **Controls:** each RECORD per §9.4.

### 7.5 Current call log — `CallLogView`
- **Layout:** `List`: record rows in time order → export section. Navigation title `Current Call`. Toolbar: `Start New Call` (identifier `startNewCallButton`).
- **Record rows:** time (`rowTitle`, monospaced digits), then name + dose + volume for medications; ⚡ + "Defibrillation" + joules for shocks (§6.3). Min height 56.
- **Export section:** `Export NEMSIS XML` (identifier `exportNEMSISButton`) and `Export Timeline` (identifier `exportTimelineButton`), each a share link with a 56 pt row.
- **States:** no active call → "No active call" (`muted`). Active call, no records → "No interventions recorded yet" (`muted`, identifier `noRecordsText`).
- **Controls:** Start New Call ends the current log (it moves to Past calls) and starts an empty one — no confirmation (the old log is kept; nothing is destroyed).

### 7.6 Past calls — `PastLogsView`
- **Layout:** `List` of ended logs, most recent first. Navigation title `Past Calls`.
- **Rows:** start date/time (`rowTitle`) + `"<n> record(s)"` (`secondary`, `muted`); min height 56. Tap → Past call log (§7.7).
- **Controls:** swipe-to-delete → confirmation dialog (the app's only one): title `Delete this call log?`, message `This permanently removes the log from this device.`, buttons `Delete` (destructive) / `Cancel`. Context menu: both exports (§7.5).
- **States:** no past calls → "No past calls" (`muted`).

### 7.7 Past call log — `CallLogView(log:)`
- Same layout as §7.5 minus Start New Call; navigation title `Call Log`. Exports present. Records are read-only (no RECORD buttons — recording happens on the dosing screens).

## 8. iPad layout rules

- Same single `NavigationStack` and the same screens — no split view in v1 (one flow, learned once, identical on both devices; the design's depth limit matters more than using the wide canvas).
- Home: the color list stays **single column** — the smallest → largest reading order is the content, and a grid would scramble it. Rows stretch full width; min height 56 still applies.
- Detail screens: **Medication detail's** text column is capped at **800 pt** wide and centered, so the hero volume, dose, and notes stay in a comfortable reading measure in landscape. The list-based screens (Cardiac arrest, call logs) keep full-width rows on iPad — their content is short label/value rows and full-width RECORD controls, not long-form text. (Designer refinement of this section's first draft, 2026-12-03.)
- The branding header (§5) and chevron span the full width on iPad too.
- All orientations the project already supports stay supported; nothing in the theme assumes portrait.

## 9. Accessibility spec (implemented by Task 6.2)

Accessibility is a design requirement of this app, not polish: it is used on scene, with gloves, under stress, sometimes read aloud by VoiceOver.

### 9.1 Tap targets
- Every interactive element — rows, buttons, toolbar items, share links — has a tappable area of **at least 56 × 56 pt** (the plan's gloved-use floor; above Apple's 44 pt minimum). CARDIAC ARREST is 72 pt tall (§6.1). RECORD buttons are full-width (§6.2).

### 9.2 Dynamic Type
- Text styles only (§4) — everything scales. Layouts are checked at **every** size up to the largest accessibility size (`.accessibility5` / Accessibility XXXL):
  - No dose, volume, or joule text truncates or clips at any size. Medication detail scrolls instead of clipping (§7.3).
  - The CARDIAC ARREST button remains the **first element** on Color detail at the largest size (pinned outside the scrolling list — structural, re-tested by Task 6.2's `testArrestButtonFirstAtLargestTextSize`).
  - Rows grow with their text; nothing essential is hidden behind another element at large sizes.

### 9.3 VoiceOver — exact labels
Reading order follows the visual order on every screen. Labels (set with `.accessibilityLabel` unless the control's visible text already reads exactly as the label):

| Element | Identifier | VoiceOver label |
|---|---|---|
| Branding header (both lines, one element) | — | `Contra Costa Fire. Medication Dosing Guide.` |
| Color row (Home) | — | `<ColorName>, <min> to <max> kilograms` (e.g. "Red, 8 to 9 kilograms") |
| Current Call toolbar item | `currentCallButton` | `Current call`, with value `<n> records` when n > 0 |
| Past Calls toolbar item | `pastCallsButton` | `Past calls` |
| CARDIAC ARREST button | `cardiacArrestButton` | `Cardiac Arrest`, hint `Shows arrest medications and defibrillation for this color` |
| Medication row (Color detail) | — | the medication's name (visible text) |
| RECORD (Medication detail) | `recordDoseButton` | `Record <MedicationName>` |
| RECORD (arrest medication row) | `recordDoseButton` | `Record <MedicationName>` |
| RECORD first shock | `recordFirstShockButton` | `Record first shock` |
| RECORD subsequent shock | `recordSubsequentShockButton` | `Record subsequent shock` |
| Recorded confirmation | `recordConfirmation` | `Recorded <time>` (its visible text) |
| Export NEMSIS XML | `exportNEMSISButton` | `Export NEMSIS XML` |
| Export Timeline | `exportTimelineButton` | `Export timeline` |
| Start New Call | `startNewCallButton` | `Start new call` |
| Delete (swipe, Past calls) | — | `Delete` (system) |

Dose, volume, and joule values are plain text and are read as displayed — the guide's own words, never re-worded for speech.

### 9.4 Recording semantics
- One tap = one record, with the exact time. No confirmation dialog, no undo prompt, no deduplication — repeat doses (e.g. repeat epinephrine) record repeatedly. The only feedback is the "Recorded HH:mm:ss" line. This is deliberate: mid-call, a dialog is a hazard.

### 9.5 Color independence
- Meaning never depends on color alone: every band shows its name and weights as text; defib records pair ⚡ with the word "Defibrillation"; the arrest button's meaning is its text label, not its red fill.

### 9.6 Contrast
- §3.3's table is the requirement: dose/volume/joule text pairs ≥ 4.5:1 (they are 15:1+); large-text pairs (arrest label) ≥ 3:1 (they are 6.48:1). Any future token change must re-run the §3.3 computation before it ships.

## 10. App icon spec (spec only — asset production is not in plan Tasks 6.1–6.2)

- One 1024 × 1024 px square, no transparency, no rounded corners (iOS masks it).
- Design: `black` field; a white medical cross centered in the upper two-thirds, sized to stay readable at 60 px; the red-and-gold chevron stripe (two diagonal bands, `red` then `gold`) across the lower third — the same chevron as §5. No text (illegible at small sizes, and the name lives under the icon).
- Variants: the design is appearance-neutral (dark field by design), so a single appearance serves light and dark; a tinted variant renders the cross and chevron in white/grayscale-safe shapes — both shapes are solid silhouettes, so tinting needs no separate artwork decisions.
- Production of the PNG and its installation in `AppIcon.appiconset` is flagged in §13.

## 11. Launch screen spec (spec only — configuration is not in plan Tasks 6.1–6.2)

- A simplified version of Home's top: `black` background, centered line 1 `CONTRA COSTA FIRE` (white, bold) over line 2 `Medication Dosing Guide` (`headerSubtle`), chevron stripe under the text. No other branding, no animation, no loading indicators, nothing else.
- Configuration is flagged in §13 (the project currently generates its Info.plist with an empty `UILaunchStoryboardName`).

## 12. Screenshot plan (for Shipmaster, at listing time)

- Size: 6.9″ iPhone, 1320 × 2868 px, portrait, PNG, no transparency. Add the 6.5″ set (1242 × 2688) only if App Store Connect asks for it. iPad set: 13″ iPad, 2064 × 2752 px, portrait.
- **Data rule: screenshots use the verified real guide (Phase 7 data) or the clearly fake fixture — never unverified values.** Taken after Phase 7, on the simulator, in this order (first three = core value):
  1. **Home** — "Every PediTape color, one tap away." (color list + branding header)
  2. **Color detail** — "Cardiac arrest first. Always." (arrest button above the medication list)
  3. **Medication detail** — "Dose and mL, big enough to read at arm's length." (dose + draw-up volume + RECORD)
  4. **Cardiac arrest view** — "Arrest meds and joules for the color you picked."
  5. **Call log** — "Every intervention, timed. Exported for ImageTrend." (log + export actions)
- 5 screenshots per localization; en-US only for v1.

## 13. Open items and flags for Muse / SPA Planner

1. **App icon asset (§10) and launch screen configuration (§11) are specified here but are not covered by plan Tasks 6.1–6.2** (whose file lists are `Theme.swift` + the view files, and view/test files). They need their own scheduled task before Shipmaster steps; nothing in Phase 6 blocks on them.
2. **Plan file-map note:** `Views/Theme.swift` is listed in the plan's file map but does not exist yet — Task 6.1 creates it.
3. **Plan Task 6.1 says "the five view files"**; six view files exist (PastLogsView was added in Phase 4). The theme applies to all six for consistency.
4. **Task 6.2's plan text checks Dynamic Type "up to `.accessibility3`"**; §9.2 of this spec requires the layout to hold at the **largest** accessibility size, and the arrest-button test is written at that size — passing there covers `.accessibility3`.
5. No new capability is required by anything in this spec (no camera, location, notifications, or motion). No design element lacks a reason in the approved design document.
