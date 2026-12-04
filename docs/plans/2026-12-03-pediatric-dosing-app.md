# Implementation Plan — Pediatric Dosing App (PediTape, Contra Costa LEMSA)

**Goal (one sentence):** Build an offline-first iPhone/iPad SwiftUI app that puts the Contra Costa LEMSA pediatric dosing guide one tap away — PediTape color → medication → dose and mL — with a cardiac arrest view, a per-call intervention log, and NEMSIS XML export to ImageTrend.

**Design spec it implements:** `docs/design.md` (approved by Kyle 2026-12-03).

**Architecture summary:** Native SwiftUI, one codebase for iPhone and iPad. Three clean layers so the data can later port to Android: (1) **Data** — the dosing guide as a versioned JSON document, bundled with the app and replaceable by a downloaded update; models are pure `Codable` structs with no UI dependencies. (2) **Services** — guide loading/validation/update-check, per-call log persistence (Codable JSON files in Application Support), NEMSIS XML export. (3) **Views** — SwiftUI screens that read only from the services. All core function works offline; the network is touched only by the guide update check.

**Tech stack:** Swift, SwiftUI, XCTest/XCUITest, Foundation only (no third-party dependencies in v1). Persistence: Codable JSON files (no Core Data / SwiftData — keeps the log format inspectable and the export path simple).

## Project-wide constraints (exact values from the design)

- Devices: iPhone **and** iPad (`TARGETED_DEVICE_FAMILY = 1,2`).
- Deployment target: **iOS 17.0** (Planner's pick per design: current `NavigationStack`, `Observable`, and share-sheet APIs without compatibility shims).
- Bundle ID: **TBD — Kyle/Shipmaster decision.** Project setup uses the placeholder `com.example.pedidosing`; it must be replaced before any signing, TestFlight, or App Store step. No task in this plan signs or submits anything.
- Capabilities: **none** beyond outbound networking for the update check. No push notifications, no Sign in with Apple, no HealthKit, no location, no camera, no background modes.
- Accounts / sign-in: **none**. Permissions requested from the user: **none**.
- Naming: **"PediTape" only — the word "Broselow" must not appear** in code, UI copy, or file names.
- **No equipment sizes** anywhere (no ET tube / blade / IV size data or UI).
- **Cardiac arrest button position is a hard requirement:** after a color is selected, the red CARDIAC ARREST button is the **first element at the TOP of the medication list screen**, above every medication row. Kyle emphasized this twice. A UI test (Task 3.3) locks this in.
- Offline: every screen, the log, and the export must work with zero connectivity. The update check must never block, delay, or gate the dosing UI.
- Dosing data: comes **only** from `pedi-dosing-guide/` (LEMSA extraction, in progress). **No task in this plan invents, computes, rounds, or fills in a dose, concentration, volume, or joule value.** Development and tests use a clearly synthetic fixture (Task 1.2). Real data enters only through the Phase 7 verification gate.
- The app always displays the guide version/date of the data it is showing (design constraint).
- One-handed, gloved use: large tap targets (minimum 56 pt rows/buttons), high contrast, no navigation deeper than Home → Color → Medication.
- One log per call; past logs reviewable and deletable on-device; nothing leaves the device except via the user-initiated share sheet.

## Environment status — read before starting (Planner, 2026-12-03)

- This plan was written on a **Linux machine with no Xcode, no `xcodebuild`, no Swift toolchain**. Tasks tagged **[MAC]** run on a **cloud Mac** (Kyle's home Mac is unavailable until Sun Dec 6, 2026) — see "Build environment — cloud Mac" below. That includes **every** compile, test run, and simulator step.
- **The clean test baseline has NOT been run.** Per SPA rules, no feature building starts until Task 0.3 passes on a Mac. The baseline result must be recorded in this file (test count + date) when it runs.
- Repo and worktree are already set up (see "Workspace" at the end). The Xcode project itself does **not** exist yet — creating it is Task 0.1 [MAC].
- **Missing input — SPA Designer specs do not exist yet.** The design names contracosta.ca.gov as the theme source, but no palette/layout specs have been delivered, and `pedi-dosing-guide/defib-nemsis-crosscheck.md` §5 flags that "based on the Contra Costa County website" is ambiguous (contracosta.ca.gov vs ccHealth.org vs the ConFire livery used on Kyle's Morning Brief Dashboard) with no official hex palette found. Phase 6 is gated on Designer specs; do not invent hex codes.
- **Dosing data is incomplete and partly unverified** (see Phase 7 gates). Known blockers from `pedi-dosing-guide/_WORKING_NOTES.md`: current-guide (Oct 2026) defibrillation energies are scrambled/unmappable in the Atlas parse; amiodarone absolute per-color doses were not retrieved (rate-limited); dextrose values above Blue are not shown in the current guide parse; cardioversion values conflict between sources. **None of these may be resolved by inference in code or data.**

## File map (each file, one responsibility)

App target `PediDosing/`:

| File | Responsibility |
|---|---|
| `App/PediDosingApp.swift` | App entry point; constructs stores and injects them into the environment. Nothing else. |
| `Models/GuideModels.swift` | `Codable` types for the guide document: `GuideDocument`, `ColorBand`, `Medication`, `MedicationDose`, `DefibSettings`. No logic beyond decoding helpers. |
| `Models/LogModels.swift` | `Codable` types for the log: `CallLog`, `InterventionRecord`. |
| `Data/GuideStore.swift` | Owns the currently active `GuideDocument`: loads bundled guide at launch, swaps in a validated downloaded guide, exposes `guideVersion` for display. |
| `Data/GuideValidator.swift` | Validates a decoded guide (structure and internal consistency only — never clinical plausibility): every dose references a known color; every color has a weight range; version/date present. |
| `Data/GuideUpdateService.swift` | Checks the guide source for a newer version when online; downloads, validates, and hands off to `GuideStore`. Never blocks UI. |
| `Services/LogStore.swift` | Creates, loads, appends to, lists, and deletes per-call logs as JSON files in Application Support. |
| `Services/NEMSISExporter.swift` | Builds the NEMSIS 3.5 XML document for one `CallLog`. |
| `Services/TimelineExporter.swift` | Builds the human-readable plain-text timeline of one `CallLog` (share fallback — see Task 5.3 flag). |
| `Views/HomeColorListView.swift` | First screen: all PediTape colors with weight ranges, smallest → largest. |
| `Views/ColorDetailView.swift` | One color: CARDIAC ARREST button pinned at top, then the medication list for that color. |
| `Views/MedicationDetailView.swift` | One medication for one color: dose, concentration, mL to draw up, guide notes verbatim, record button. |
| `Views/CardiacArrestView.swift` | One color: arrest medications and defibrillation joule settings for that color, each with a record button. |
| `Views/CallLogView.swift` | The active call's recorded interventions, in time order, with export actions. |
| `Views/PastLogsView.swift` | List of past call logs; open, export, or delete each. |
| `Views/Theme.swift` | Color/typography tokens. Populated only from SPA Designer specs (Phase 6); before that, system colors only. |
| `Resources/guide-bundled.json` | The bundled guide document. Until Phase 7 this holds the synthetic fixture structure with **no clinical values** (see Task 1.2). |

Test targets:

| File | Responsibility |
|---|---|
| `PediDosingTests/GuideValidatorTests.swift` | Validator accept/reject cases on synthetic fixtures. |
| `PediDosingTests/GuideStoreTests.swift` | Bundled load, validated-swap, corrupt-update rejection (keeps last known). |
| `PediDosingTests/GuideUpdateServiceTests.swift` | Update check with a stubbed source: newer/same/unreachable/malformed. |
| `PediDosingTests/LogStoreTests.swift` | Create/append/list/delete logs; one log per call. |
| `PediDosingTests/NEMSISExporterTests.swift` | XML structure and field mapping for a synthetic log. |
| `PediDosingUITests/FlowUITests.swift` | End-to-end: color → arrest button is first element → record → appears in log. |

---

## Build environment — cloud Mac (decided 2026-12-03)

Kyle has a Mac at home but cannot access it until **Sunday Dec 6, 2026**. Until then, **every [MAC] step in this plan runs on a cloud Mac**. Nothing below is signed up for or paid for by this plan — choosing and provisioning one is Kyle's call, handed to SPA Shipmaster when the build starts.

| Option | What it would need | Notes |
|---|---|---|
| **GitHub Actions, macOS runners** | A GitHub repo (private is fine) holding this project; a workflow file that runs `xcodebuild test`. Free minutes cover public repos; private-repo macOS minutes are billed per minute. | Headless: unit + UI tests run on a simulator without a desktop. No code signing needed until distribution. Fastest path to the Task 0.3 baseline. |
| **Xcode Cloud** | Apple Developer Program membership ($99/yr, under Kyle's Apple ID); the Xcode project connected to a Git repo Xcode Cloud can read. Includes a monthly compute allowance with membership. | Apple's own CI; good fit once the Developer account exists (needed for the App Store anyway). Setup happens inside Xcode on a Mac or via App Store Connect. |
| **Rented cloud Mac** (e.g. MacinCloud, MacStadium, AWS EC2 Mac) | A paid rental/subscription (Kyle's payment decision); remote-desktop or SSH access; Xcode installed on the instance. | Full interactive Xcode — best for simulator work and debugging UI. Monthly cost while rented; nothing to buy for a one-off baseline if GitHub Actions suffices. |
| **Kyle's home Mac** (from Sun Dec 6, 2026) | Kyle at the machine, or remote access he sets up. | Zero cost; the natural home for signing/TestFlight later. Cloud is only the bridge until Dec 6. |

Planner's recommendation (Kyle decides): **GitHub Actions for the baseline and all test runs now**; revisit Xcode Cloud when the Apple Developer account exists.

---

## Phase 0 — Project setup and clean baseline [MAC — cloud]

### Task 0.1: Create the Xcode project
- **Files:** create `PediDosing/PediDosing.xcodeproj`, `PediDosing/App/PediDosingApp.swift` (default template), `PediDosingTests/`, `PediDosingUITests/` (default templates), all inside the worktree (see Workspace).
- **Interfaces:** app target `PediDosing`; test targets `PediDosingTests`, `PediDosingUITests`.
- [ ] In Xcode: New Project → App, Product Name `PediDosing`, Interface **SwiftUI**, Language **Swift**, storage **None**; include unit + UI tests.
- [ ] Confirm the template app builds and runs in the simulator (`xcodebuild build` succeeds).
- [ ] Commit: `PediDosing/PediDosing.xcodeproj`, `PediDosing/App/PediDosingApp.swift`, template test files — message `chore: create Xcode project (SwiftUI, iOS 17)`.

### Task 0.2: Configure project settings to the design constraints
- **Files:** modify `PediDosing/PediDosing.xcodeproj/project.pbxproj` (via Xcode settings UI, not by hand).
- **Exact values:** `IPHONEOS_DEPLOYMENT_TARGET = 17.0`; `TARGETED_DEVICE_FAMILY = 1,2`; `PRODUCT_BUNDLE_IDENTIFIER = com.example.pedidosing` (**placeholder — replace before signing**); capabilities: **none** enabled; no background modes; no entitlements file.
- [ ] Apply the values above in Xcode.
- [ ] Verify: `xcodebuild -showBuildSettings` shows the three values exactly.
- [ ] Commit: `PediDosing/PediDosing.xcodeproj/project.pbxproj` — message `chore: set iOS 17, iPhone+iPad, placeholder bundle ID, no capabilities`.

### Task 0.3: Establish and record the clean test baseline — GATE
- **Files:** modify this plan (record result below); no code changes.
- [ ] Run `xcodebuild test` (cloud Mac) on the unmodified template project.
- [ ] Record here: date, runner (which cloud Mac option), test count, pass/fail. **Baseline result: NOT RUN YET (no Mac available at planning time).**
- **Status update 2026-12-03 (SPA iOS Builder):** Kyle chose the free route — GitHub Actions macOS runners. Tasks 0.1 and 0.2 are complete: the Xcode project was authored as text on the Linux planning machine (no compile possible there) and the plan's exact settings are in `project.pbxproj`. The workflow `.github/workflows/ios-tests.yml` runs this task's `xcodebuild test` on a `macos-15` runner on every push. **The baseline itself is still NOT RUN** — it executes on the first push once Kyle connects this repo to GitHub (his account, his step; nothing was signed up for or pushed by the Builder). Record the real result here when that first run completes. **Phase 1 remains gated until it passes.**
- **Status update 2026-12-03 (Kyle's direction):** CI auto-runs PAUSED — at Kyle's direction the workflow trigger is now manual-only (`workflow_dispatch`), so pushes no longer queue Actions runs. No run ever executed: all 20 runs died in GitHub's free macOS runner queue, so the baseline is still NOT RUN. Local refinement continues in the meantime; testing resumes on Kyle's Mac on Sunday Dec 6, 2026, where the baseline will be run and recorded here. To resume cloud CI, restore the `push`/`pull_request` triggers in `.github/workflows/ios-tests.yml`.
- [ ] If the baseline fails: stop, report failures to Muse, do not start Phase 1.
- [ ] Commit: this plan file — message `docs: record clean test baseline`.

**No Phase 1+ task starts until Task 0.3 shows a passing baseline.**

> **Gate waiver (Kyle, 2026-12-03):** The Task 0.3 baseline gate is **waived for starting Phase 1 only**. CI (GitHub Actions) has repeatedly failed to acquire a free macOS runner — capacity and runner-configuration failures on GitHub's side, with zero steps executed — so Phase 1 building proceeds on Kyle's instruction and CI verifies when a runner frees up. The gate itself is **not** removed: the clean baseline must still pass before anything ships, and Phase 7 remains gated on verified data + Kyle's sign-off exactly as written.

---

## Phase 1 — Dosing data model and bundled loader

### Task 1.1: Guide data models
- **Files:** create `PediDosing/Models/GuideModels.swift`; create `PediDosingTests/GuideValidatorTests.swift` (decoding cases live here until Task 1.3).
- **Interfaces:**
  - `struct GuideDocument: Codable, Equatable { let guideVersion: String; let guideDate: String; let colors: [ColorBand]; let medications: [Medication] }`
  - `struct ColorBand: Codable, Equatable { let colorName: String; let minWeightKg: Double; let maxWeightKg: Double; let representativeWeightKg: Double }`
  - `struct Medication: Codable, Equatable { let name: String; let indication: String; let concentration: String; let doses: [MedicationDose]; let notes: String? }`
  - `struct MedicationDose: Codable, Equatable { let colorName: String; let doseText: String; let volumeText: String?; let isCardiacArrest: Bool }` — dose and volume are **display text copied verbatim from the verified guide data**, never numbers the app computes.
  - `struct DefibSettings: Codable, Equatable { let colorName: String; let firstShockText: String; let subsequentShockText: String }` — held on `GuideDocument` as `defib: [DefibSettings]`; populated **only** from verified data (Phase 7).
- [ ] Write failing test `testGuideDocumentDecodesFixture` (decodes the Task 1.2 fixture; asserts color count and field values of the synthetic fixture).
- [ ] Run test — expect failure (types don't exist). [MAC]
- [ ] Implement the structs above.
- [ ] Run test — expect pass. [MAC]
- [ ] Commit: both files — message `feat: guide data models`.

### Task 1.2: Synthetic test fixture (NO clinical values)
- **Files:** create `PediDosing/Resources/guide-bundled.json`; add a copy to `PediDosingTests/Fixtures/guide-fixture.json`.
- **Rule:** fixture colors/medications are **invented placeholders** (e.g. color "Testcolor", medication "Testmed") with round fake numbers, so no test or screenshot can ever be mistaken for real dosing data. Real guide data arrives only in Phase 7.
- [ ] Write the fixture JSON matching the Task 1.1 schema, with `guideVersion: "FIXTURE-0"` and `guideDate: "1970-01-01"`.
- [ ] Verify: JSON parses (`python3 -m json.tool` or Xcode decode test from Task 1.1).
- [ ] Commit: both files — message `test: synthetic guide fixture (no clinical values)`.

### Task 1.3: Guide validator
- **Files:** create `PediDosing/Data/GuideValidator.swift`; extend `PediDosingTests/GuideValidatorTests.swift`.
- **Interfaces:** `enum GuideValidationError: Error, Equatable { case emptyColors, missingVersion, unknownColor(String), duplicateColor(String) }`; `struct GuideValidator { func validate(_ guide: GuideDocument) throws }`.
- **Checks (structure only, never clinical):** colors non-empty; version and date non-empty; every `MedicationDose.colorName` and `DefibSettings.colorName` exists in `colors`; no duplicate color names; colors sorted by `representativeWeightKg` ascending.
- [ ] Write failing tests: `testValidatorRejectsUnknownColor`, `testValidatorRejectsMissingVersion`, `testValidatorAcceptsFixture`.
- [ ] Run — expect failures. [MAC] Implement `GuideValidator`. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: guide structural validator`.

### Task 1.4: Guide store (bundled load + safe swap)
- **Files:** create `PediDosing/Data/GuideStore.swift`; create `PediDosingTests/GuideStoreTests.swift`.
- **Interfaces:** `@Observable final class GuideStore { private(set) var current: GuideDocument; var guideVersion: String { current.guideVersion }; var guideDate: String { current.guideDate }; init(bundle: Bundle = .main, storageURL: URL); func loadBundled() throws; func replaceIfValid(_ candidate: GuideDocument) -> Bool }` — `replaceIfValid` validates, persists the candidate to `storageURL`, and swaps `current` only on success; on any failure it returns `false` and keeps the last known guide.
- [ ] Write failing tests: `testLoadsBundledFixture`, `testReplaceIfValidSwapsGuide`, `testReplaceIfValidRejectsInvalidAndKeepsCurrent`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: guide store with validated swap`.

---

## Phase 2 — Guide update check (network only here)

### Task 2.1: Decide how a new LEMSA guide version is detected — investigation, no code
- **Files:** create `docs/guide-update-source.md` (findings + decision).
- **Known risk (design):** LEMSA may publish only a PDF with no machine-readable feed or version marker; the readable parse currently comes via EMS Protocol Atlas / Acid Remap (see `pedi-dosing-guide/_WORKING_NOTES.md`).
- [ ] Check, in order: (a) does the LEMSA/Acid Remap source expose a version or revision date the app can poll? (b) if not, can the app poll a small hosted JSON (maintained by us) that carries `guideVersion` + the guide document?
- [ ] Write the chosen mechanism, the exact URL(s), and the fallback into `docs/guide-update-source.md`. **If neither works, stop and report to Muse — do not invent a mechanism.**
- [ ] Commit: `docs/guide-update-source.md` — message `docs: guide update detection decision`.

### Task 2.2: Update service against a stubbed source
- **Files:** create `PediDosing/Data/GuideUpdateService.swift`; create `PediDosingTests/GuideUpdateServiceTests.swift`.
- **Interfaces:** `protocol GuideSource { func fetchLatest() async throws -> GuideDocument }`; `struct GuideUpdateService { let source: GuideSource; let store: GuideStore; func checkForUpdate() async -> UpdateOutcome }`; `enum UpdateOutcome: Equatable { case upToDate, updated(toVersion: String), unavailable, invalidData }`.
- [ ] Write failing tests with a stub `GuideSource`: `testNewerVersionUpdates`, `testSameVersionIsUpToDate`, `testUnreachableSourceIsUnavailable`, `testMalformedUpdateIsInvalidDataAndKeepsCurrent`.
- [ ] Run — expect failures. [MAC] Implement (real source conforms to `GuideSource` per Task 2.1's decision; tests use the stub only). Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: guide update service`.

### Task 2.3: Update check never blocks the app
- **Files:** modify `PediDosing/App/PediDosingApp.swift`; extend `PediDosingTests/GuideUpdateServiceTests.swift`.
- [ ] Write failing test `testCheckForUpdateCompletesWithHangingSource` (stub source that never returns within a test timeout → outcome `.unavailable`, `store.current` unchanged).
- [ ] Run — expect failure. [MAC] Implement: fire the check in a detached `Task` at launch; UI reads only `GuideStore`. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: launch-time update check, non-blocking`.

### Task 2.4: Load the persisted guide at launch (ADDED 2026-12-03, after Phase 2)
- **Why:** flagged during Phase 2 — `GuideStore` had no load-persisted-guide path, so a downloaded guide update would not survive an app relaunch (`PediDosingApp` always started from `loadBundled()`). Approved to ride along with Phase 3.
- **Files:** modify `PediDosing/Data/GuideStore.swift`; modify `PediDosing/App/PediDosingApp.swift`; extend `PediDosingTests/GuideStoreTests.swift`.
- **Interfaces:** `func loadInitialGuide()` on `GuideStore` — if a persisted guide exists at `storageURL` and validates, it becomes `current`; on any problem (no file, undecodable, invalid) it falls back to `loadBundled()`; it never throws and never leaves an empty guide when a bundled guide exists. Launch calls `loadInitialGuide()` instead of `loadBundled()`.
- [ ] Write failing tests: `testLoadInitialGuideUsesPersistedGuideWhenValid`, `testLoadInitialGuideFallsBackToBundledWhenPersistedInvalid`, `testLoadInitialGuideFallsBackToBundledWhenNoPersistedFile`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all three files — message `feat: load persisted guide at launch`.

---

## Phase 3 — Core UI (fixture data only until Phase 7)

### Task 3.1: App shell, navigation, guide version footer
- **Files:** modify `PediDosing/App/PediDosingApp.swift`; create `PediDosing/Views/HomeColorListView.swift` (placeholder body in this task).
- **Interfaces:** `WindowGroup { HomeColorListView().environment(guideStore).environment(logStore) }` — `logStore` is created in Task 4.1; until then inject `GuideStore` only and add `LogStore` in Task 4.1's commit.
- [ ] Write failing UI test `testAppLaunchesToColorList` in `PediDosingUITests/FlowUITests.swift` (app launches; a list exists). [MAC]
- [ ] Run — expect failure. [MAC] Implement shell: `NavigationStack` rooted at `HomeColorListView`; footer text `Guide: \(guideStore.guideVersion) — \(guideStore.guideDate)` visible on the home screen. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: app shell with guide version footer`.

### Task 3.2: Home — PediTape color list
- **Files:** modify `PediDosing/Views/HomeColorListView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Behavior:** one row per `ColorBand`, sorted smallest → largest by `representativeWeightKg`; row shows color name and weight range text `"\(Int(min))–\(Int(max)) kg"`; row background tinted with the band's color (system color mapping by name; exact theme waits for Phase 6); minimum row height 56 pt; tapping a row navigates to `ColorDetailView(color:)`.
- [ ] Write failing UI test `testColorsListedSmallestToLargest` (fixture has ≥3 colors; assert first row is the smallest fixture color).
- [ ] Run — expect failure. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: home PediTape color list`.

### Task 3.3: Color detail — CARDIAC ARREST button at the TOP, then medications
- **Files:** create `PediDosing/Views/ColorDetailView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Interfaces:** `struct ColorDetailView: View { let color: ColorBand; @Environment(GuideStore.self) private var guideStore }`.
- **Behavior (hard requirement):** the **first element** in the view is a full-width red button labeled `CARDIAC ARREST` (accessibility identifier `cardiacArrestButton`), navigating to `CardiacArrestView(color:)`. **Below it**, the medication list: every `Medication` that has a `MedicationDose` for this color, in guide order; tapping navigates to `MedicationDetailView(medication:color:)`.
- [ ] Write failing UI test `testCardiacArrestButtonIsFirstElementOnColorScreen`: open the first fixture color; assert `cardiacArrestButton` exists and its frame's `minY` is above the first medication row's `minY`.
- [ ] Run — expect failure. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: color detail with cardiac arrest button at top`.

**Amendment (Kyle, 2026-12-03):** the CARDIAC ARREST button sits below the color band header — this refines Task 3.3's "button is the first element" placement. Kyle: "When you select the color on the next page have the cardiac arrest button be below the color band that's already there." `ColorDetailView` now opens with a band header — a full-width banner in the band's own color (`Theme.bandColor` / `Theme.onBandColor`, spec §3.2) carrying the band name and weight range, accessibility identifier `colorBandHeader` — and the CARDIAC ARREST button renders directly below it, still pinned above the medication list and still the first element of the medication-list area; its identifier (`cardiacArrestButton`), styling, and navigation are unchanged, and it still precedes every medication row. `testCardiacArrestButtonIsFirstElementOnColorScreen` is renamed `testCardiacArrestButtonIsBelowBandHeaderOnColorScreen` and now asserts the order band header → arrest button → first medication; Task 6.2's `testArrestButtonFirstAtLargestTextSize` is likewise renamed `testArrestButtonBelowBandHeaderAtLargestTextSize` and asserts the same order at the largest text size. The Designer spec's "first element on the screen" wording for the arrest button (§6.1, §7.2, §9.2) is stale after this amendment and is flagged for a Designer follow-up, the same as the Task 4.4 amendment's spec flags.

### Task 3.4: Medication detail — dose, mL, notes, record button
- **Files:** create `PediDosing/Views/MedicationDetailView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Interfaces:** `struct MedicationDetailView: View { let medication: Medication; let color: ColorBand }`.
- **Behavior:** shows, for this color's `MedicationDose`: dose text (largest font on screen), volume text ("draw up …") when present, `medication.concentration`, and `medication.notes` verbatim when present. A `RECORD` button (identifier `recordDoseButton`) — wired in Task 4.2; in this task it renders disabled.
- [ ] Write failing UI test `testMedicationDetailShowsDoseAndVolume` (fixture values appear).
- [ ] Run — expect failure. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: medication detail (dose, volume, notes)`.

**Amendment (Kyle, 2026-12-03):** the Medication detail header carries the band's color. Kyle: "When you select the medication and it gets the medication page, the header that shows the medication and what band it is, I want the background to be the color of the band." `MedicationDetailView` now opens with a header block — the medication name (`screenTitle`) over the band line (band name + weight range, `secondary`) — on a full-width background of `Theme.bandColor` with `Theme.onBandColor` text (spec §3.2), the same pairing and treatment as the Color detail band header (Task 3.3 amendment), accessibility identifier `medicationDetailHeader` with the combined label "<Medication>, <Band>, <min> to <max> kilograms". The header is pinned above the scrolling column; the §7.3 column below it — draw-up volume hero, dose, concentration, guide notes, RECORD button — is unchanged, as is the navigation title. New UI test `testMedicationDetailHeaderShowsMedicationAndBand` asserts the header exists with its combined accessibility label and renders above the draw-up volume. Spec staleness flagged for a Designer follow-up, not edited here: §7.3's layout line describes the screen as a single scrolling column beginning with the volume hero and does not mention this header block, and §9.3's VoiceOver label table has no entry for `medicationDetailHeader` — the same kind of flag as the Task 3.3 and Task 4.4 amendments.

### Task 3.5: Cardiac arrest view — arrest meds + defib joules for the color
- **Files:** create `PediDosing/Views/CardiacArrestView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Interfaces:** `struct CardiacArrestView: View { let color: ColorBand; @Environment(GuideStore.self) private var guideStore }`.
- **Behavior:** lists every `MedicationDose` with `isCardiacArrest == true` for this color (dose + volume, same typography as Task 3.4), each with a record button (wired in Task 4.2). Below the medications, a **Defibrillation** section showing this color's `DefibSettings` (first shock, subsequent shocks) with a record button per shock (Task 4.4). **If `guide.defib` has no entry for the color, the Defibrillation section is omitted entirely — never show placeholder joules.**
- [ ] Write failing UI tests: `testArrestViewShowsOnlyArrestMedications`, `testArrestViewOmitsDefibSectionWhenNoVerifiedData`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: cardiac arrest view (meds + defib when verified)`.

---

## Phase 4 — Per-call intervention log

### Task 4.1: Log models and store
- **Files:** create `PediDosing/Models/LogModels.swift`; create `PediDosing/Services/LogStore.swift`; create `PediDosingTests/LogStoreTests.swift`.
- **Interfaces:**
  - `struct InterventionRecord: Codable, Equatable, Identifiable { let id: UUID; let timestamp: Date; let kind: Kind; let colorName: String; let medicationName: String?; let doseText: String; let volumeText: String?; let joulesText: String? }`; `enum Kind: String, Codable { case medication, defibrillation }`.
  - `struct CallLog: Codable, Equatable, Identifiable { let id: UUID; let startedAt: Date; var records: [InterventionRecord] }`.
  - `@Observable final class LogStore { private(set) var currentLog: CallLog?; init(directory: URL); func startNewCall() -> CallLog; func append(_ record: InterventionRecord) throws; func allLogs() throws -> [CallLog]; func deleteLog(id: UUID) throws }` — one JSON file per log in `directory`; `append` writes through to disk immediately (a crash mid-call must not lose recorded interventions).
- [ ] Write failing tests: `testStartNewCallCreatesEmptyLog`, `testAppendPersistsRecord`, `testDeleteRemovesLog`, `testLogsAreSeparatePerCall`.
- [ ] Run — expect failures. [MAC] Implement; also inject `LogStore` in `PediDosingApp.swift` (deferred from Task 3.1). Run — expect pass. [MAC]
- [ ] Commit: all four files — message `feat: per-call intervention log store`.

### Task 4.2: Record buttons record dose + exact time
- **Files:** modify `PediDosing/Views/MedicationDetailView.swift`; modify `PediDosing/Views/CardiacArrestView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Behavior:** tapping `recordDoseButton` appends an `InterventionRecord(kind: .medication, timestamp: Date(), dose/volume copied from the displayed `MedicationDose`)` to the current log — starting a new call log first if none is active — and shows a brief confirmation with the recorded time. One tap = one record; repeated taps record repeated doses (e.g. repeat epinephrine) — **no deduplication, no confirmation dialog** (gloves, under pressure).
- [ ] Write failing UI test `testRecordButtonAddsRecordToCurrentLog`.
- [ ] Run — expect failure. [MAC] Implement in both views. Run — expect pass. [MAC]
- [ ] Commit: all three files — message `feat: one-tap dose recording with timestamp`.

### Task 4.3: View current log, past logs, start new call, delete
- **Files:** create `PediDosing/Views/CallLogView.swift`; create `PediDosing/Views/PastLogsView.swift`; modify `PediDosing/Views/HomeColorListView.swift` (toolbar links); extend `PediDosingUITests/FlowUITests.swift`.
- **Behavior:** home toolbar: `Current Call` (record count badge) → `CallLogView` (records in time order: time, medication/shock, dose, volume/joules); `Past Calls` → `PastLogsView`. `CallLogView` has `Start New Call` (ends the current log; it remains in past logs) and each past log can be deleted (swipe-to-delete with confirmation — deletion is the only destructive action and the only one that confirms).
- [ ] Write failing UI tests: `testRecordedDoseAppearsInCurrentCallLog`, `testStartNewCallKeepsOldLogInPastCalls`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all four files — message `feat: call log views and log management`.

### Task 4.4: Record defibrillation shocks
- **Files:** modify `PediDosing/Views/CardiacArrestView.swift`; modify `PediDosing/Views/CallLogView.swift`; extend `PediDosingUITests/FlowUITests.swift`.
- **Behavior:** each defib record button appends `InterventionRecord(kind: .defibrillation, joulesText: <the displayed shock text>)` with the exact tap time; `CallLogView` renders defib records distinctly (⚡ + joules + time). Buttons exist only where verified `DefibSettings` are displayed (Task 3.5 rule — no data, no button).
- [ ] Write failing UI test `testRecordShockAddsDefibRecord` (uses fixture defib data).
- [ ] Run — expect failure. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all three files — message `feat: record defibrillation shocks in call log`.

**Amendment (Kyle, 2026-12-03):** the defibrillation record buttons are removed — this supersedes Task 4.4's shock-recording wiring. Kyle: "You can delete the record button for all defibrillation sections and cardioversion, those are automatically recorder on the heart monitor." Shocks are automatically recorded on the heart monitor, so the app must not offer to record them. The `recordFirstShockButton` / `recordSubsequentShockButton` buttons and the `recordShock` wiring are deleted from `CardiacArrestView`; the Defibrillation section itself, with its joules, is unchanged, and medication record buttons are untouched. (The app has no cardioversion UI — the design is defib-only — so there is nothing to remove for cardioversion.) `testRecordShockAddsDefibRecord` is replaced by `testDefibrillationSectionHasNoRecordButtons`, and the Task 6.2 tap-height test no longer asserts a shock button. Deliberately left in place: `LogStore`'s `.defibrillation` record kind, `CallLogView`'s defib rendering, and the NEMSIS exporter's eProcedures path — the model and exporter are untouched; only the buttons and their wiring go. (This also supersedes the Phase 6 amendment's "record buttons unchanged" clause as it applied to the shock buttons.) The Designer spec's shock-button mentions (§6.4, §7, §9.3) are stale after this amendment and are flagged for a Designer follow-up.

### Task 4.5: Restore the in-progress call log at launch (ADDED 2026-12-03, after Phase 4)
- **Why:** flagged during Phase 4 — `LogStore` kept the active-call pointer in memory only, so an app relaunch mid-call left `currentLog` nil even though the in-progress log's file (with every recorded intervention) was safe on disk; the next record tap would silently start a fresh call instead of continuing the interrupted one. Records were never lost — `allLogs()` still listed the interrupted log — but the call did not resume as current. Approved to ride along with Phase 5.
- **Files:** modify `PediDosing/Services/LogStore.swift`; modify `PediDosing/App/PediDosingApp.swift`; extend `PediDosingTests/LogStoreTests.swift`.
- **Interfaces:** `func restoreCurrentLog()` on `LogStore` — sets `currentLog` to the most recently started log on disk (the in-progress call), or leaves it nil when no log exists on disk; never throws; a log file that fails to decode is skipped by `allLogs()` and so cannot block the restore. Launch calls it right after constructing the store.
- [ ] Write failing tests: `testRestoreCurrentLogResumesInProgressCall`, `testRestoreCurrentLogPrefersMostRecentCall`, `testRestoreCurrentLogLeavesNilWhenNoLogsExist`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all three files — message `feat: restore in-progress call log at launch`.

---

## Phase 5 — NEMSIS XML export for ImageTrend

### Task 5.1: NEMSIS 3.5 XML exporter
- **Files:** create `PediDosing/Services/NEMSISExporter.swift`; create `PediDosingTests/NEMSISExporterTests.swift`.
- **Interfaces:** `struct NEMSISExporter { func xml(for log: CallLog) -> String }`.
- **Field mapping** (from `pedi-dosing-guide/defib-nemsis-crosscheck.md` §4, NEMSIS 3.5): per medication record → `eMedications.01` timestamp, `eMedications.03` medication (coded value — mapping from guide medication names to the NEMSIS coded list is a lookup table in this file, filled only for medications in the verified guide), `eMedications.05` dosage, `eMedications.06` dosage units; per defib record → `eProcedures.01` timestamp, `eProcedures.03` procedure code. Log context: color/weight band and `eProtocols.01` as in the crosscheck. **Joules representation is NOT decided** (crosscheck §4: no obvious dedicated element) — the exporter takes a `joulesEncoding` parameter set by Task 5.2's outcome; until then it emits joules in the procedure comment field and the test asserts exactly that, so the open question is visible in code, not hidden.
- [ ] Write failing tests: `testExporterEmitsWellFormedXML` (parses with `XMLParser`), `testMedicationRecordMapsToEMedications`, `testDefibRecordMapsToEProcedures`, `testTimestampsAreISO8601WithTimezone`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: both files — message `feat: NEMSIS 3.5 XML exporter`.

### Task 5.2: Verify the export against ImageTrend — external gate, no code
- **Files:** create `docs/imagetrend-import-verification.md`.
- [ ] With the agency / ImageTrend admin, confirm: (a) Contra Costa's ImageTrend Elite accepts a standalone NEMSIS XML import from an app (vs. vendor API integration or manual entry only); (b) what incident context the file must carry to attach to a PCR; (c) how defibrillation joules are represented. Record answers verbatim in the file.
- [ ] If standalone import is **not** accepted: stop, report to Muse with the admin's answer — Task 5.3's fallback becomes the primary export and the design needs Kyle's decision before more export work.
- [ ] Commit: the verification file — message `docs: ImageTrend import verification`.

### Task 5.3: Share-sheet export (+ readable timeline fallback)
- **Files:** create `PediDosing/Services/TimelineExporter.swift`; modify `PediDosing/Views/CallLogView.swift`; modify `PediDosing/Views/PastLogsView.swift`; create `PediDosingTests/TimelineExporterTests.swift`.
- **Interfaces:** `struct TimelineExporter { func text(for log: CallLog) -> String }` — one line per record: `HH:mm:ss — <medication> <dose> (<volume>)` / `HH:mm:ss — Defibrillation <joules>`.
- **Behavior:** `Export NEMSIS XML` and `Export Timeline` buttons on both log views, each writing a temp file and presenting the iOS share sheet (`ShareLink`). Fully offline. *Flag: the timeline fallback comes from the crosscheck recommendation, not the design doc — it is cheap insurance if Task 5.2 fails, and Kyle can cut it at plan review.*
- [ ] Write failing tests: `testTimelineTextFormatsRecordsInOrder` + UI test `testExportButtonsPresentOnLogView`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all five files — message `feat: share-sheet export (NEMSIS XML + timeline)`.

---

## Phase 6 — Theme and accessibility — GATED on SPA Designer specs

**Gate:** Phase 6 does not start until SPA Designer delivers specs (layouts, palette with exact values, typography). The theme source ambiguity (contracosta.ca.gov vs ccHealth.org vs ConFire livery — crosscheck §5) must be resolved by Kyle/Designer first. **Do not invent hex codes.**

**Gate resolved (2026-12-03):** Kyle chose the **ConFire livery** (the palette of his Morning Brief Dashboard and the app preview). SPA Designer specs delivered at `docs/designer-specs.md` — every hex transcribed from the preview stylesheet, branding per Kyle's direction on the preview (header "CONTRA COSTA FIRE" / "Pediatric Dosing Guide"). Two recorded deviations from the task text below: `Views/Theme.swift` does not exist yet, so Task 6.1 creates it; and Task 6.2's arrest-button test runs at the largest accessibility text size (spec §9.2), which covers the ".accessibility3" check stated below.

**Amendment (Kyle, 2026-12-03):** the medication flow's presentation changes. (1) On Color detail, medications are presented as **large selectable buttons** leading to each medication's page (spec §6.7) — this supersedes the plain-row treatment built in Tasks 3.2–3.3 for the medication list. (2) On Medication detail, the **draw-up volume (mL) is the highlighted, most prominent element, ahead of the dose**, and the LEMSA guide notes are prominent, set apart, and shown in full (spec §7.3) — this supersedes Task 3.4's "dose text (largest font on screen)" ordering. (3) The medication buttons show the guide entry's **name only** — no dose, no mL, no concentration/indication on the color screen; dose and mL appear only on Medication detail (spec §6.7). The Cardiac arrest view keeps its doses, joules, and record buttons unchanged. (4) **Back navigation:** a left-to-right swipe goes back up one layer on every pushed screen, via NavigationStack's native interactive pop — confirmed in the Phase 6 audit that nothing in the app disables it (no hidden back buttons, no competing custom gestures; spec §2). All changes are implemented in Phase 6 (Tasks 6.1–6.2) against the amended spec; no dosing content changes.

### Task 6.1: Theme tokens from Designer specs
- **Files:** modify `PediDosing/Views/Theme.swift`; modify the five view files to consume tokens.
- [ ] Transcribe the spec's colors/fonts into `Theme` tokens verbatim (cite spec section in a comment per token).
- [ ] Verify: build + UI tests still pass [MAC]; screenshot pass on iPhone + iPad simulators against the spec.
- [ ] Commit: all modified files — message `feat: apply Designer theme`.

### Task 6.2: Accessibility and gloved-use pass
- **Files:** modify view files as needed; extend `PediDosingUITests/FlowUITests.swift`.
- **Checks:** every interactive element ≥ 56 pt; Dynamic Type up to `.accessibility3` without truncation of dose/volume text; contrast of dose text against its background meets WCAG AA for large text; VoiceOver labels on `cardiacArrestButton`, `recordDoseButton`, and every color row; the arrest button remains first at all text sizes.
- [ ] Write failing UI test `testArrestButtonFirstAtLargestTextSize`.
- [ ] Run — expect failure where the layout breaks. [MAC] Fix. Run — expect pass. [MAC]
- [ ] Commit: modified files — message `feat: accessibility and gloved-use pass`.

---

## Phase 7 — Verified LEMSA data drop-in and ship readiness — GATED on data verification

**Gates (all three required):** (1) the extraction in `pedi-dosing-guide/` is complete — final markdown + JSON delivered; (2) every value in it is verified against the **current (Oct 2026)** LEMSA guide — 2013-manual values are historical only and never ship as current; (3) Kyle has reviewed the final data (design constraint). Known open items that must be closed before this phase: current-guide defibrillation energies mapped per color; amiodarone absolute per-color doses; dextrose values above Blue; cardioversion (in the design? — design says defibrillation only; cardioversion is **out** unless Kyle adds it).

### Task 7.1: Replace the fixture with the verified guide JSON
- **Files:** replace `PediDosing/Resources/guide-bundled.json` with the verified document (same schema as Task 1.1); keep the fixture only under `PediDosingTests/Fixtures/`.
- [ ] Run `GuideValidator` against the real document (unit test with the real file) — must pass. [MAC]
- [ ] Spot-check in the simulator: every color from the guide appears on Home in order; guide version/date footer matches the source document.
- [ ] Commit: `PediDosing/Resources/guide-bundled.json` — message `data: verified LEMSA pediatric dosing guide (Oct 2026)`.

### Task 7.2: Kyle's clinical data review — sign-off gate, no code
- **Files:** create `docs/data-review-signoff.md`.
- [ ] Walk Kyle through the in-app data color by color against the LEMSA source; record his sign-off (or corrections) in the file. Corrections go back to `pedi-dosing-guide/`, never edited in the app JSON directly.
- [ ] Commit: the sign-off file — message `docs: Kyle data review sign-off`.

### Task 7.3: Full regression and offline end-to-end
- **Files:** none (test runs + this plan's record).
- [ ] Full `xcodebuild test` on the cloud Mac — all suites pass; record count here. [MAC]
- [ ] Simulator in airplane mode (network link condition = offline): launch → color → arrest view → record med + shock → export both formats — all succeed with no connectivity.
- [ ] After Dec 6, repeat the offline pass on a physical iPhone and iPad on Kyle's home Mac before any TestFlight step (Shipmaster).
- [ ] Commit: this plan file — message `docs: record final regression results`.

---

## Amendment — Arrest timer with voice announcements (Kyle, 2026-12-03)

**Amendment (Kyle, 2026-12-03):** the cardiac arrest view gains a running timer that voices "Charge monitor" over the device speaker at set intervals. Kyle: "Start the first 'charge monitor' at 1:45 then every 2 minutes from there" — the first announcement lands at 1:45 elapsed, then every 2 minutes (3:45, 5:45, …), i.e. 15 seconds before each 2-minute rhythm check, for as long as the timer runs. App-only (Kyle's ruling): the web preview does not get the timer.

### Task 8.1: Arrest timer with "Charge monitor" announcements
- **Files:** create `PediDosing/Services/ArrestTimer.swift`; modify `PediDosing/Views/CardiacArrestView.swift`; create `PediDosingTests/ArrestTimerTests.swift`; extend `PediDosingUITests/FlowUITests.swift`; modify `PediDosing/PediDosing.xcodeproj/project.pbxproj`.
- **Behavior:** `CardiacArrestView` opens with an Arrest Timer section — the elapsed readout (`arrestTimerDisplay`, "M:SS") and a Start control (`arrestTimerStartButton`) that swaps to Stop (`arrestTimerStopButton`) while running. Stopping freezes the elapsed display and ends announcements; a fresh Start after a stop resets the timer to zero and restarts the schedule (the simpler behavior, chosen at build time). Announcements speak exactly "Charge monitor" at 105 s, then every 120 s, via `ArrestAnnouncementSchedule` (pure arithmetic) and the `ArrestSpeaker` seam; `ArrestTimer` computes elapsed from an injected clock, so throttled ticks cannot drift the schedule, and multiple announcements coming due between ticks collapse into one.
- **Audio:** `SpeechAnnouncer` (AVSpeechSynthesizer) configures `AVAudioSession` for `.playback` with `.duckOthers` — announcements play through the speaker even with the mute switch on and duck other audio rather than stopping it. This supersedes Phase 0's zero-capabilities for exactly one item: the project now declares the **Audio background mode** (`INFOPLIST_KEY_UIBackgroundModes = audio` on the app target, Debug + Release), and the session stays active while the timer runs, so announcements continue with the screen locked.
- [ ] Write failing tests: `ArrestTimerTests` — schedule produces 105, 225, 345, … and nothing before 105 s; the fake speaker receives exactly "Charge monitor" at each scheduled time (fake clock); stop freezes elapsed and ends announcements; start-after-stop resets — plus UI test `testArrestViewShowsTimerAndStartControl`.
- [ ] Run — expect failures. [MAC] Implement. Run — expect pass. [MAC]
- [ ] Commit: all five files — message `feat: arrest timer with Charge monitor voice announcements`.

**Amendment (Kyle, 2026-12-03):** the arrest timer starts automatically when the cardiac arrest view opens — no Start tap. Kyle: "Have it automatically start the clock when you select cardiac arrest." `CardiacArrestView` now calls `arrestTimer.start()` from `.onAppear`; each entry builds a fresh timer, so re-entering the view restarts the clock at 0:00. Control design: the Stop control (`arrestTimerStopButton`) shows while the timer runs; the Start control (`arrestTimerStartButton`) is kept but is now only reached after a manual stop, where it restarts the timer from zero under Task 8.1's existing start-after-stop semantics — it is no longer the entry point. The announcement schedule (exactly "Charge monitor" at 105 s, then every 120 s), the `ArrestTimer` / `ArrestAnnouncementSchedule` / `ArrestSpeaker` API, and the audio behavior (`.playback` + `.duckOthers`, Audio background mode) are unchanged, so `ArrestTimerTests` needs no changes. The UI test `testArrestViewShowsTimerAndStartControl` is renamed `testArrestViewAutoStartsTimerWhenOpened` and now asserts the timer display and the Stop control are present on arrival with no Start control anywhere, then taps Stop and asserts Start appears; the old test's exact "0:00" label assertion is dropped because the auto-started clock is already running when the assertion would run.

**Amendment (Kyle, 2026-12-03) — refinement of the auto-start amendment above:** on re-entering the cardiac arrest view, the timer RESUMES from the elapsed time it had when the view was left — leaving pauses the clock — matching the preview copies' behavior; this supersedes the auto-start amendment's restart-from-zero-on-re-entry clause. A fresh 0:00 start happens only when the timer has never been started or after an explicit stop (a stop remains a reset point, not a pause). Implementation: `ArrestTimer` gains `pause()` / `resume()` and an `isPaused` state — `pause()` freezes the elapsed display and ends announcements while preserving the elapsed time and the announcement count; `resume()` restarts the clock from the preserved elapsed, so the announcement schedule continues at its original elapsed times (105 s, 225 s, … of elapsed time, not of time since the resume). `CardiacArrestView` calls `pause()` from `.onDisappear` and, from `.onAppear`, resumes when paused and starts only when neither running nor paused. The announcement schedule, the audio behavior, and the Start/Stop controls are unchanged. `ArrestTimerTests` gains pause/resume cases (pause freezes elapsed and ends announcements; resume continues elapsed and schedule across time spent away; start-after-pause resets; pause/resume are no-ops when not applicable); the UI test is unchanged, since the pause/resume path is exercised at the timer level.

**Amendment (Kyle, 2026-12-03):** the arrest timer's Stop and reset controls require a one-second press-and-hold to activate, so a stray touch mid-arrest can't stop or reset the clock. Kyle: "For the stop and reset buttons on the timer make it a one second hold to activate those to avoid accidental stoppages or resets." The app has no separate Reset button — the Start control reached after a manual stop is the reset-equivalent (it restarts the clock from zero) — so the hold covers both timer controls: Stop (`arrestTimerStopButton`) and Start/restart (`arrestTimerStartButton`); a quick tap on either does nothing. (This change landed in both preview copies first, per Kyle's preview-first workflow rule.) Implementation: both controls become a shared `HoldToActivateButton` in `CardiacArrestView.swift` — the §6.2 treatment (maroon fill, white `recordButton` label, corner radius 10, 56 pt minimum) driven by a one-second long-press gesture instead of a `Button` tap; while the hold is in progress a `red` fill (the §6.2 pressed color) sweeps across the control over the hold second, and releasing early sweeps it back with nothing fired. The accessibility identifiers and labels are unchanged. VoiceOver users activate through the standard accessibility path: the control is a button-trait element with an explicit accessibility action, so VoiceOver double-tap fires the action directly — no hold is required there, because VoiceOver activation is deliberate by nature — and the accessibility hint states the touch-and-hold path. The `ArrestTimer` API, the announcement schedule, the audio behavior, and the auto-start / pause / resume semantics are unchanged, so `ArrestTimerTests` needs no changes. UI tests: `testArrestViewAutoStartsTimerWhenOpened` now asserts a quick tap on Stop does NOT stop the timer (Stop stays, Start never appears) and stops the timer with `press(forDuration: 1.2)`; a new `testArrestTimerQuickTapOnStartDoesNotRestartTimer` covers Start the same way — quick tap leaves Start up and Stop absent, a one-second hold restarts the clock.

**Amendment (Kyle, 2026-12-03):** the "Charge monitor" announcements are pinned to maximum volume. Kyle: "Make sure it forces max volume for the charge monitor no matter what the volume is set at." Every cue utterance carries volume 1.0 — the AVSpeechUtterance maximum — set at the single point where cue utterances are created (`SpeechAnnouncer.speak`), so no cue, including any collapsed catch-up cue, can go out quieter. The volume travels through the `ArrestSpeaker` seam from a single constant (`ArrestAnnouncementSchedule.announcementVolume = 1.0`), so the fake speaker in `ArrestTimerTests` captures it and the tests assert every spoken cue carries 1.0 (multi-cue run, collapsed cue after throttled ticks, and cue after pause/resume). Platform caveat, recorded at Kyle's direction: an app cannot override the iPhone's hardware volume — utterance volume is relative to the device setting, so 1.0 is the loudest the API allows; with the hardware volume turned down, the cue is proportionally quieter. The announcement schedule, the audio session (`.playback` + `.duckOthers`, Audio background mode), and the auto-start / pause / resume / hold-to-activate behavior are unchanged. (This change landed in both preview copies first, per Kyle's preview-first workflow rule.)

**Amendment (Kyle, 2026-12-03):** every "Charge monitor" cue is preceded by a beep-beep alert. Kyle: "When it activates the voice alert for charge monitor can you give it a beep beep alert just before it says charge monitor?" The bundled clip `PediDosing/Resources/beep-beep.mp3` (0.72 s: two 1 kHz beeps, then a short tail of silence) is wired into the app target's Resources in `project.pbxproj` and plays through the same `.playback` session via `AVAudioPlayer`; the spoken utterance starts when the player reports the beeps finished, so the phrase lands immediately after the beeps. (This change landed in both preview copies first, per Kyle's preview-first workflow rule.) Implementation: the sequencing sits behind the `ArrestSpeaker` seam — the protocol gains `playAlertBeeps(completion:)`, whose completion must fire exactly once, always; `ArrestTimer.tick()` requests the beeps and speaks from their completion, so every cue path (normal cues, the collapsed catch-up cue after throttled ticks, and cues after pause/resume) gets the beeps in the same order. The beep is fail-safe: a missing clip, a player that cannot be created, a decode error, or a refused `play()` all fire the completion immediately, so the spoken cue is never delayed or blocked; `endAnnouncements` drops a pending beep completion before stopping the player, so a cue stopped mid-beep is never spoken after the fact. The beep player is pinned to volume 1.0, matching the utterance pin; the spoken text ("Charge monitor"), the volume pin (1.0), the announcement schedule, the audio session, and the timer controls are unchanged. `ArrestTimerTests`' fake speaker now records an ordered event log ("beep" / "beepMissing" / "speak") and gains cases asserting beep-then-speak for a normal cue, a collapsed catch-up cue, and a post-resume cue, plus the fail-safe case: a missing beep clip still speaks the cue on time at volume 1.0.

---

## Phase 9 — Adult section (Kyle, 2026-12-04)

The adult section, built preview-first through 2026-12-03 (both preview copies landed and were refined by Kyle all evening) and now followed through into the Swift app, per Kyle's preview-first rule. This phase is independent of Phase 7, which remains gated on Kyle's sign-off on the pediatric numbers. All tasks below are implemented; their tests are written and await the Mac baseline (Sunday Dec 6, 2026) like every other phase — nothing has been compiled locally, and CI is manual-only (Kyle, 2026-12-03) and was not triggered.

- [x] **Task 9.1 — Adult guide data drop-in.** `adult-dosing-guide.json` (44 medication entries after Kyle's deletions — no auto-injector, acetaminophen, aspirin, buprenorphine, fluids, oxygen, or normal saline groups — plus the arrest object) is bundled as-is at `PediDosing/Resources/adult-guide-bundled.json` (byte-identical to the source file). Modeled like the pediatric guide: `AdultGuideModels.swift` (Codable document/entry/arrest types plus the presentation catalog), `AdultGuideValidator.swift` (structural validation only — never clinical), `AdultGuideStore.swift` (validated load at launch; groups and the arrest plan are built once at load). The JSON's cardioversion object, FP09 script, and no-dose protocol list are present in the file but deliberately not modeled or shown (Kyle deleted cardioversion and the script from the adult arrest view, 2026-12-03).
- [x] **Task 9.2 — Presentation catalog (Kyle's orders).** `AdultMedicationCatalog` groups entries by base medication name (listed once, A–Z — 21 medications) and builds one section per protocol from the source lines. Section orders: Atropine — Bradycardia first, then Overdose / Toxic Ingestion; Albuterol — Shortness of Breath, Allergic Reaction / Anaphylaxis, Hyperkalemia, Crush Injury; Midazolam — Seizure, Behavioral, then a combined "Synchronized Cardioversion" section containing Bradycardia then Tachycardia (each with its own source label, dose block, notes, and record button), Airway last. Adult Adenosine gains a derived 12 mg "2nd dose" block with its own record button alongside the printed 6 mg "1st dose" block (grounded in the AC06 note "May repeat 12 mg IV/IO"). The arrest plan is Epinephrine → Amiodarone (two recordable options, 300 mg "1st dose" and 150 mg "2nd dose", logging separately) → Defibrillation (the printed flat 360J, no record button) → Calcium Chloride → Sodium Bicarbonate.
- [x] **Task 9.3 — Notes cleanup (Kyle's rule, 2026-12-03).** `AdultNotesSanitizer` removes note text stating no concentration is on the sheet — the whole note when that is its only content, clause-trimmed otherwise — applied at load to every adult notes field (33 notes changed; verified against the real data). Notes stating an actual concentration are kept. The bundled JSON itself is untouched.
- [x] **Task 9.4 — Landing page and adult UI.** The app root is `LandingView`: the branding header, then PEDIATRIC and ADULT buttons with no subtitle text (Kyle, 2026-12-03); it owns the NavigationStack (HomeColorListView no longer wraps its own). The adult page (`AdultMedicationListView`) mirrors a color page — steel ADULT header block, the red CARDIAC ARREST button directly below it (the shared `CardiacArrestButtonLabel`, identical to the color page's), then the A–Z medication buttons. `AdultMedicationDetailView` shows one labeled section per protocol: source header, dose as printed, the mL hero only when the entry's volume is non-null, routes only (no line when no route is stated), full notes, and a RECORD button per block logging under band "Adult". `AdultCardiacArrestView` runs the shared arrest timer section, then the arrest plan from Task 9.2 — no cardioversion section, no FP09 script section. The timer section and `HoldToActivateButton` were extracted from `CardiacArrestView` into `ArrestTimerSection.swift`, behavior unchanged (one palette-driven exception: the hold sweep fill is now `arrestRedDark`, because the unified red made the old `red` sweep invisible against the button's base fill). Each arrest view owns its own timer instance, as in the previews.
- [x] **Task 9.5 — Branding and Epinephrine labels.** The header subline is "Medication Dosing Guide" (Kyle, 2026-12-03, changed from "Pediatric Dosing Guide" when the adult section joined). `MedicationDisplayName` appends Kyle's ratio labels — "Epinephrine (0.1 mg/ml) 1:10,000" and "Epinephrine (1 mg/ml) 1:1,000", covering both the adult parenthesized spellings and the pediatric ones — and is applied wherever names are shown or recorded in both sections.
- [x] **Task 9.6 — Palette reconciliation.** `Theme.swift` is reconciled to the unified in-app preview palette the two preview copies were unified on (Kyle, 2026-12-03): red `#B5121B` / dark `#D8232F`, red-dark `#8C0E15` / `#B5121B`, gold `#B98A1C` / `#C99B27`, gold-bright `#E3B83C`, background `#F4F2EE` / `#131416`, ink `#17181A` / `#F2F0EA`, the artifact's 11 band background/foreground pairs (the 40 kg and 45 kg rows take the White treatment), the `.volhero` draw-up panel, and the gold-bordered notes panel — superseding the Phase 6 palette transcribed from the file preview's old stylesheet. Token names are unchanged. `docs/designer-specs.md` §3 records the new table; `ThemeTests` is re-pinned to the unified values; AccentColor follows the unified red.
- Tests: `AdultGuideTests` (dataset pins — 44 entries, the exact 21-name A–Z list, deletions absent, section orders, Adenosine blocks, the arrest plan, sanitizer cases, Epinephrine labels) and `AdultFlowUITests` (landing → adult page layout, alphabetical list, adult arrest layout, Adenosine dose blocks, Midazolam section order, adult recording); `FlowUITests` now enters the pediatric section through the landing page. All await the Sunday Mac baseline.

## Workspace (set up by SPA Planner, 2026-12-03)

- Repo root: `~/workspace/spa-ios-app/` (git, branch `main`) — holds `SPA-OUTLINE.md`, `docs/` (design + this plan), `pedi-dosing-guide/` (data extraction in progress).
- Feature branch: `feature/pedi-dosing-app`; linked worktree: `~/workspace/spa-ios-app/.worktrees/pedi-dosing-app` (`.worktrees/` is in `.gitignore`). **All build work happens in the worktree.**
- Xcode project: **not created** (no Xcode on this machine) — Task 0.1 creates it in the worktree on the cloud Mac.
- Test baseline: **not run** — Task 0.3, gated.
- Bundle ID: placeholder `com.example.pedidosing` (Task 0.2); real bundle ID is a Kyle/Shipmaster decision.
- Deployment target: iOS 17.0. Devices: iPhone + iPad. Capabilities: none.

## Handoff

- **To Muse:** this plan is ready for review. Decisions needed from Kyle before building: (1) cloud Mac option (recommendation: GitHub Actions); (2) theme source for SPA Designer (contracosta.ca.gov vs ccHealth.org vs ConFire livery); (3) timeline-export fallback — keep or cut (Task 5.3 flag); (4) real bundle ID (can wait until Shipmaster).
- **To SPA iOS Builder (after plan approval + Task 0.3 baseline passes):** work in the worktree above, tasks in order, no task out of order, no dosing values from anywhere except `pedi-dosing-guide/` via Phase 7.
