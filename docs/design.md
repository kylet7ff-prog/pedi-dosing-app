# Design Document — Pediatric Dosing App (working title)

Status: Approved by Kyle 2026-12-03. Handed to SPA Planner.
Date: 2026-12-03

## The idea in one paragraph

An iPhone and iPad app for Contra Costa County paramedics running high-pressure pediatric calls, such as a cardiac arrest. The county LEMSA pediatric dosing guide exists on the agency website but is too hard to navigate under pressure, so the app puts it one tap away: open the app and the first thing you see is every PediTape color with its approximate weight, smallest to largest; tap a color, pick a medication, and it shows the dose and the mL to draw up — plus any notes tied to that medication in the guide. A red cardiac arrest button on the medication list shows all arrest medications and defibrillation joule settings for that color. Every intervention has a button that records the dose given and the exact time, and the log exports as NEMSIS XML for import into ImageTrend PCR. The app works fully offline and checks the LEMSA source for guide updates whenever it is online.

## Who it is for

- Contra Costa County paramedics on pediatric calls. (EMTs on the same crew may also read it, but paramedics giving the drugs are the audience.)
- Used mid-call, under pressure, often with no cell signal.

## The problem it solves

On a pediatric cardiac arrest, the crew needs the right drug, the right dose, and the right volume to draw up in seconds. The LEMSA pediatric dosing guide has all of it, but finding it on the agency website mid-call is slow and error-prone. The app makes the guide as fast as the PediTape itself.

## What success looks like

A paramedic opens the app mid-arrest, taps the color, taps the drug, and reads the dose and mL in seconds — no signal, no login, no searching. After the call, the intervention log exports cleanly into ImageTrend and the doses and times match what happened.

## Core features

1. **Home — PediTape colors.** All colors from the PediTape with approximate weights, smallest to largest. This is the first screen on open.
2. **Color detail — medication list.** Every medication for that color from the LEMSA pediatric dosing guide. Tapping one shows dose, concentration, mL to draw up, and any notes associated with that medication in the guide.
3. **Cardiac arrest view.** A red button at the top of the medication list. Opens all cardiac arrest medications and defibrillation joule settings for that color's patient.
4. **Record an intervention.** A button on every intervention — every medication and every defib shock, on both the regular list and the arrest view — records the dose given and the exact time it was given, into an on-device log for the call.
5. **NEMSIS XML export.** The call log exports as NEMSIS XML through the iOS share sheet, for import into ImageTrend PCR.
6. **Guide updates.** The app checks the LEMSA source for guide updates when it has a connection, so the dosing data stays current when LEMSA revises the guide. Offline, it always works from the last-known data, and the dosing data bundled with the app is the fallback.
7. **Theme.** ConFire colors — the engine-livery palette (black upper cab, red lower body, gold lettering, red-and-gold chevron), the same palette as Kyle's Morning Brief Dashboard. Decided by Kyle Dec 3, 2026.

## What the app is not (non-goals / anti-goals)

- Not adult dosing. Pediatric only, per the LEMSA guide.
- Not a charting app. The only record it keeps is the intervention log for ImageTrend import.
- Not a replacement for LEMSA protocols. It is a faster way to read them; the guide remains the authority.
- No sign-in, no accounts, no patient data stored in the cloud. The log lives on the device until exported.
- No equipment sizes (ET tube, laryngoscope blade, IV size). Confirmed by Kyle: dosing only.
- Nothing that requires a connection to work on scene. Every core function works offline.

## Target devices

- iPhone and iPad. Minimum iOS version: builder's call (Planner to pick, based on the SwiftUI features needed).
- Fully offline capable. Network is used only for guide update checks.

## Data, accounts, permissions

- **Data:** the LEMSA pediatric dosing guide — colors, weights, medications, doses, concentrations, mL volumes, medication notes, arrest medications, defib joule settings. Source data is being pulled from the LEMSA website into `~/workspace/spa-ios-app/pedi-dosing-guide/` (markdown + JSON) and must be verified against the source before it ships.
- **Accounts:** none. No sign-in.
- **Permissions:** none. No location, camera, notifications, or Health data. Network access only for update checks.

## Constraints

- Dosing data must be exact. A wrong dose is the failure mode that matters, so the data is verified against the LEMSA source and reviewed by Kyle before shipping, and the app shows the guide version/date it is displaying.
- The app must be usable one-handed, with gloves, under stress: big targets, high contrast, no deep navigation.
- **Update-check risk:** LEMSA may publish the guide only as a PDF with no machine-readable feed or version marker. How the app detects a new guide version is a Planner/Builder decision; if no reliable check exists, the fallback is a hosted copy of the guide data that the app checks, updated when LEMSA revises the guide.
- **NEMSIS import risk:** the export must be tested against ImageTrend import before shipping. A standalone intervention-only NEMSIS file may need incident context to import cleanly; Planner/Builder to verify what ImageTrend accepts.

## Approaches considered

1. **Native SwiftUI, data bundled in the app.** Simplest and fastest; guide revisions ship through App Store updates.
2. **Native SwiftUI, data bundled, plus an update check against the LEMSA source when online.** Same offline behavior on scene; revisions reach crews without waiting on App Store review. **Picked by Kyle.**
3. **Cross-platform, one codebase for iOS and Android.** Deferred. Slower, less native, and the SPAs are set up for iOS.

Why option 2: the dosing data is the whole point of the app, and if LEMSA changes a dose the crews need the new number without waiting on an App Store release.

## Android later

Yes. Building iOS first does not block Android. The dosing data (JSON) and the NEMSIS export format are platform-neutral and carry over as-is. The iOS user interface would be rebuilt natively for Android when the time comes — a second build, not a free one. Keeping the data layer separate from the UI now is what keeps that port cheap.

## Decisions Kyle made

- Fully offline on iPhone and iPad.
- Dosing guide plus medication notes; everything from the pediatric dosing guide.
- Red cardiac arrest button at the top of the medication list; arrest view shows arrest meds + defib joules for that color.
- Record button on every intervention (meds and defib, both views); log records dose given + exact time.
- NEMSIS XML export for ImageTrend PCR.
- Theme: ConFire colors (engine livery), decided Dec 3, 2026.
- Plain-text timeline export kept as a fallback alongside the NEMSIS XML export, decided Dec 3, 2026.
- Approach 2: bundled data + update check against LEMSA.
- Equipment sizes excluded — dosing only.
- Naming: the county uses "PediTape" (not Broselow). The app uses PediTape naming throughout.
- One log per call; old logs can be reviewed and deleted on-device.

## Left to the builder (Planner / Designer / Builder)

- Exact screen layouts and navigation details, within the flow above.
- Minimum iOS version.
- How the update check detects a new LEMSA guide version (see constraint above).
- How a new call's log starts and how logs are managed on-device (new-call button vs. automatic).
- Exact NEMSIS XML structure, verified against ImageTrend import.
- App name and App Store listing details.
- How the in-app guide version/date is displayed.

## Open questions

None. All resolved 2026-12-03 (equipment sizes excluded; PediTape naming; one log per call).

## Next step

On Kyle's approval, hand this document to SPA Planner, which plans the Xcode project, git worktree, and bite-sized build tasks.
