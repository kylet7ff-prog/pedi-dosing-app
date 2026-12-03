# Guide update detection — investigation and decision (Task 2.1)

**Question:** how does the app learn that LEMSA has published a newer
pediatric dosing guide, given the design requires the app to check for
guide updates when online and to work fully offline otherwise?

**Sources:** the verified extraction notes in
`pedi-dosing-guide/pediatric-dosing-guide.md` (guide identity correction
and update-detection notes, from the live Acid Remap portal reads of
2026-12-03, verification passes 3–4). No new research was needed; the
portal's publication shape is established there.

## What the LEMSA source actually exposes

The current guide is **not a single document**. It is a folder of
separate 1-page PDF sheets inside the Acid Remap portal
("Contra Costa County Protocols",
https://portal.acidremap.com/sites/ContraCostaCountyEMS/290), listed in
the Treatment Guideline Index under Section 9 Reference. There is no
"PTG2A" code, no single guide version string, and no revision date for
the guide as a whole.

Change signals that exist:

- the portal index's **"Last updated" date** (11/24/2026 at the last
  verified read);
- each sheet's **footer Effective date** (they differ per sheet,
  Jan. 2020 – Jun. 2026) and its **filename version suffix** (v2/v3/v4);
- the **Compendium of Changes** and the **Treatment Guideline Index**,
  which list changed guidelines.

## (a) Can the app poll the LEMSA / Acid Remap source directly? — No

- The portal is a JavaScript viewer. Plain HTTP fetches cannot read it:
  during verification it returned HTTP 404 to text-fetch tools, and the
  values could only be read in a live browser session.
- Each sheet PDF is served from a **signed, expiring URL** — there is no
  stable per-sheet URL for the app to poll.
- There is **no API, feed, or machine-readable version endpoint**.

Building the app to scrape the portal would be inventing a mechanism the
source does not support. The signals above are real, but they are only
readable by a person (or a browser session) looking at the portal — they
are **maintainer-side** detection signals, not app-side ones.

## (b) Can the app poll a small hosted JSON we maintain? — Yes. CHOSEN.

The app polls **one hosted JSON document** (the "mirror") over HTTPS.
The mirror document is exactly the app's existing `GuideDocument` schema
(`guideVersion`, `guideDate`, `colors`, `medications`, `defib`), so the
Phase 1 path — decode → `GuideValidator` → `GuideStore.replaceIfValid` —
applies unchanged. Any failure (offline, unreachable, malformed,
timeout) leaves the current guide untouched and is silent in the UI.

### How a mirror update gets published (maintainer workflow)

1. Re-read the portal and compare, against the values recorded when the
   current mirror was published: (a) the portal "Last updated" date,
   (b) every sheet's footer Effective date and filename version suffix,
   (c) the Compendium of Changes / Treatment Guideline Index.
2. If nothing changed, stop — the mirror already matches the source.
3. If a sheet changed, re-extract it and run the same verification and
   Kyle sign-off gates as Phase 7 (clinical content never publishes
   unverified).
4. Publish the new mirror document with:
   - `guideDate` = the portal "Last updated" date of that read, in
     `yyyy-MM-dd` form;
   - `guideVersion` = a new maintainer-assigned version string (bumped
     on every publish, including a corrected re-publish under the same
     portal date).

### App-side update semantics (implemented in Task 2.2)

- Same `guideVersion` **and** `guideDate` as the active guide →
  up to date; nothing is written.
- Strictly older `guideDate` → ignored (never downgrade); reported as
  up to date.
- Anything else → validate, then swap via `GuideStore.replaceIfValid`.
  Validation failure → the update is rejected as invalid data and the
  last known guide stays active.

### Exact URL

- The app polls the single constant `GuideUpdateEndpoint.url` in
  `PediDosing/Data/GuideUpdateService.swift`.
- **Hosting is not provisioned yet** (Kyle / SPA Shipmaster decision,
  like the cloud-Mac choice). Until it is, the constant is the
  RFC 2606 placeholder `https://guide.pedidosing.invalid/guide.json`.
  The `.invalid` TLD never resolves, so until provisioning replaces this
  one constant, every launch check ends as `.unavailable` and the
  bundled guide stays active — safe by construction, no other code
  change needed when the real mirror URL is known.

## Fallback

The mirror is itself the fallback for the unreadable portal. In-app, the
fallback chain is: last validated downloaded guide → bundled guide.
There is no third level and no in-app scraping of LEMSA, ever.
