---
name: new-property
description: >
  Scaffold a new property research folder for this repo from a street
  address. Use when adding a property to track — invoked by a human ("add 123
  Main St") or by the property-issue-agent. Runs the no-authentication-required
  research pass (REW listing, realtor.ca/aggregators, DataBC ALR + ParcelMap,
  GWELLS wells), writes README.md + listing.md + a research checklist, and marks
  every auth-gated step (REW GraphQL, BC Assessment, OneHome, PDS) as PENDING.
argument-hint: "<street address, e.g. 123 Main St>"
arguments: address
allowed-tools: Bash, Read, Write, Edit, Glob, Grep, WebFetch, WebSearch
---

Scaffold and research the property at: **$ARGUMENTS**

This skill implements the **no-auth first pass** of the full workflow in
`.claude/CLAUDE.md`. Read that file for the complete process and conventions.
This skill deliberately stops where interactive authentication is required,
leaving a clear checklist for a human to finish.

> **Publish boundary:** property folders live under `docs/` (the GitHub Pages
> publish root) and are therefore public. Only write seller-side / public
> research here. Buyer-side / negotiation content goes in `private/` (never
> published). See `.claude/CLAUDE.md` § Publish boundary.

## 1. Derive the slug and create the folder

Slug = `<house-number>-<abbreviated-street>`, URL-safe, ordinals stripped:
e.g. `123 Main St` → `123-main-st`, `45 9th Ave NW` → `45-9th-ave`.
Create `docs/properties/<slug>/` and `docs/properties/<slug>/documents/`.

## 2. No-auth research (do these in parallel)

- **REW.ca listing** — find and `WebFetch` the listing page. URL pattern:
  `https://www.rew.ca/properties/<num>-<dir>-<street-word>-<suffix>-<city>-bc`
  (try direction variants: `nw`, `123-nw-44-avenue-...`, etc.). Extract price,
  MLS#, agent + brokerage + phone, year built, sqft, bed/bath, lot size,
  property type, description, features, and the CREA photo ID (number after
  `crea_ddf/` in image URLs). Photos can be downloaded later at `?width=3000`.
- **realtor.ca + aggregators** — `WebSearch` the address; capture price, MLS#,
  specs, description, and any sales history / assessed value shown publicly
  (zealty, honestdoor, zolo, point2). Cite each source URL.
- **DataBC WFS (ALR + ParcelMap)** — no auth. Use BBOX + local point-in-polygon
  (NOT CQL INTERSECTS — it returns 0 features unreliably; see the DataBC WFS
  memory). Layers: `WHSE_LEGAL_ADMIN_BOUNDARIES.OATS_ALR_POLYS` (ALR) and
  `WHSE_CADASTRE.PMBC_PARCEL_FABRIC_POLY_SVW` (lot boundary, area, PID, plan,
  adjacent parcels). Save raw JSON as `parcelmap-wfs.json` / `alr-check.json`.
- **GWELLS** — anonymous. Search for wells at/near the address; capture tag #,
  depth, yield, aquifer, driller. The API base is
  `https://apps.nrs.gov.bc.ca/gwells/api/v1/wells/<tag>`. Save raw JSON.

Never fabricate. Only record values you actually retrieved, each with a source.

## 3. Write the files

Follow the structures in `.claude/CLAUDE.md` (steps 13–16). At minimum:

- **`README.md`** — viewing-ready summary. MUST include a "Title & Ownership"
  section (state "title not yet pulled" if so), a "Criteria Match" table
  (your own search criteria — see the search-criteria memory file you maintain),
  and a "Research Checklist" marking PENDING items.
- **`listing.md`** — full structured details with whatever was found; every
  unknown field left as a clear `PENDING (needs <source>)` marker.
- **`research-checklist.md`** *(this pass's deliverable)* — explicit list of the
  auth-gated steps still to do, so a human can finish:
  - [ ] REW GraphQL (assessments, sales history, nearby comps, schools) — needs fresh rew.ca cookies + CSRF
  - [ ] BC Assessment (10-yr history, beds/baths, lot, PID, legal) — needs session cookies
  - [ ] Download photos at `?width=3000` (CREA ID: `<id or unknown>`)
  - [ ] OneHome full MLS fields — needs portal Bearer token from the listing agent
  - [ ] PDS / Title / zoning docs — request from the listing agent
  - [ ] Photo-analysis pass once photos are downloaded
  - [ ] Seller financial-position analysis (use the seller-position-analysis skill once sales/title data is in)

## 4. Report

Output a concise structured summary of what was gathered (with sources) and the
PENDING list, so the caller (human or property-issue-agent) can wire the folder
into `docs/index.html` and open a PR. Do not modify `docs/index.html` yourself
unless the caller asks — the agent handles site wiring and the PR.
