# SPA Outline — iOS App to the App Store

Based on obra/superpowers (https://github.com/obra/superpowers): a skills-based
methodology — brainstorm intent, approve a design, write a bite-sized plan,
dispatch subagents per task with review, TDD throughout, verify before
declaring done. Each SPA below is one focused subagent with its own playbook,
dispatched and coordinated by Muse. Kyle approves the design and the ship
steps; everything else runs through the plan.

## Phase 1 — Design
1. **SPA Brainstorm** (superpowers: brainstorming) — Draws out what the app
   is, who it's for, and what it must do. Plays the understanding back for
   correction. Produces a written design doc for Kyle to approve. No code
   until the design is signed off.
2. **SPA Designer** (iOS-specific) — SwiftUI screens, Apple Human Interface
   Guidelines, accessibility (VoiceOver, Dynamic Type), app icon, launch
   screen, and App Store screenshots.

## Phase 2 — Plan
3. **SPA Planner** (superpowers: writing-plans) — Turns the approved design
   into bite-sized tasks (a few minutes each), each with exact file paths,
   complete code, and verification steps. Sets up the Xcode project and git
   branch/worktree first (superpowers: using-git-worktrees) and verifies a
   clean test baseline.

## Phase 3 — Build
4. **SPA iOS Builder** (superpowers: subagent-driven-development /
   executing-plans) — Implements one plan task at a time in Swift/SwiftUI:
   project structure, data layer, networking, navigation, state. One fresh
   subagent per task, reviewed after each.
5. **SPA Tester** (superpowers: test-driven-development) — RED-GREEN-REFACTOR
   only: failing XCTest/XCUITest first, minimal code to pass, commit. Deletes
   code written before tests.

## Phase 4 — Review & Fix
6. **SPA Reviewer** (superpowers: requesting-code-review /
   receiving-code-review) — Reviews each task against the plan, reports
   issues by severity. Critical issues block progress.
7. **SPA Debugger** (superpowers: systematic-debugging,
   verification-before-completion) — 4-phase root-cause process when
   something breaks. Verifies the fix is actually fixed before declaring
   done. No "probably fixed."

## Phase 5 — Ship
8. **SPA Shipmaster** (iOS-specific) — App Store Connect, bundle ID, signing
   (certificates, provisioning profiles), TestFlight beta, privacy labels,
   store metadata and screenshots, App Store Review Guidelines compliance,
   submission, and handling review feedback/rejection.
9. **SPA Finisher** (superpowers: finishing-a-development-branch) — Verifies
   the full test suite, presents merge/PR/keep/discard, cleans up the
   worktree.

## How it runs
- Muse coordinates: dispatches SPAs, reviews their output, and brings
  decisions to Kyle.
- Kyle decides: the app idea and design approval (Brainstorm), and anything
  that touches his Apple Developer account (Shipmaster).
- Needs from Kyle before shipping: an Apple Developer Program membership
  ($99/year) under his Apple ID — required to distribute on the App Store.

## Next step
Approve this lineup (or change it), and the SPAs get built as playbooks.
Then SPA Brainstorm starts by asking what the app should be.
