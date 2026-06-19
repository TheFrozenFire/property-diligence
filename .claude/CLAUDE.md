# Property Research Workflow

This document describes the process for populating a new property in this repo. Follow it consistently so every property ends up with equivalent data and the GitHub Pages site (`docs/index.html`) renders them uniformly. The data sources below are British Columbia–specific (REW.ca, BC Assessment, DataBC, LTSA); adapt them if you work in another jurisdiction.

> ⚠️ **Read the Publish boundary section below before committing anything.** The repo is private but the `docs/` tree is published to the public web. Seller-side / public research goes in `docs/`; buyer-side / negotiation content goes in `private/`.

---

## Start Here (Session Bootstrap)

Before touching a new property, do these four things:

1. **Read the gold-standard example.** If a fully-populated property folder exists under `docs/properties/`, skim its `README.md`, `listing.md`, `viewing-checklist.md`, and `photo-analysis.md` so you know what the final output should look like. (This shared template ships without example properties — create the first one by following this workflow.)

2. **Read the API reference memory files.** `MEMORY.md` is auto-loaded but the reference files it links to are not. Read them manually at session start:
   - `reference_rew_graphql.md` — REW GraphQL schema, field names, gotchas
   - `reference_bcassessment.md` — BC Assessment endpoints and data layout
   - `feedback_cookies.md` — don't call APIs from browser JS
   - `feedback_nearby_data.md` — save raw JSON artifacts

3. **Check recent commits for context.** Run `git log --oneline -30` to see what properties have been processed recently and what the commit style looks like.

4. **Confirm fresh auth is available.** REW cookies expire in ~24 hours. BC Assessment cookies last several days. **If you're about to fetch REW GraphQL data, your very first action should be to ask the user for a fresh curl command from the Network tab of a rew.ca GraphQL request.** Don't try to reuse stale cookies and burn time debugging 401s. OneHome requires a user-specific Bearer token from a portal link.

---

## The Cardinal Rule for PDS Reading

**If any building section of a PDS has fewer than 2 NO answers, re-read it before writing anything.** Real PDSes are mostly NOs. If your reading makes the house look unusually bad (or unusually good), you're probably misreading the columns. Flag ambiguous items to the user and ask for verification before committing them as fact. This rule exists because PDS reading is genuinely error-prone — the initials/checkmarks across YES/NO/Do Not Know/Does Not Apply columns look similar and it's easy to put marks in the wrong column.

---

## Repository Structure

```
property-diligence/
├── docs/                           # ← PUBLISHED to GitHub Pages (public web)
│   ├── index.html                  # Static tabbed site
│   ├── .nojekyll                   # Disables Jekyll
│   ├── properties/
│   │   └── <slug>/                 # Per-property folder (seller-side / public)
│   │       ├── README.md           # Viewing-ready summary (loads first in the UI)
│   │       ├── listing.md          # Full structured details
│   │       ├── viewing-checklist.md# Critical/High/Moderate inspection items
│   │       ├── photo-analysis.md   # Room-by-room findings
│   │       ├── mortgage-estimate.md# (Only when sales history + mortgage known)
│   │       ├── seller-position-analysis.md # factual leverage read (NO offer $)
│   │       ├── documents/          # PDFs: PDS, title, zoning, quotes
│   │       ├── photos/             # Listing photos, 01.jpg → NN.jpg (3000x2250)
│   │       ├── rew-data.json       # REW GraphQL response
│   │       ├── nearby-for-sale.json# REW nearby listings
│   │       ├── bca-nearby.html     # BC Assessment neighbours
│   │       ├── bca-similar-sales.html # BC Assessment comps
│   │       ├── onehome-listing-data.json # (if user provides OneHome link)
│   │       └── iguide-*.{json,jpg} # (if an iGuide virtual tour exists)
│   ├── bc-property-research-sources.md # Provincial/municipal data sources
│   ├── 1980-home-risks.md          # Era-specific risk guide
│   ├── insurance-considerations.md
│   ├── financial-modeling.md
│   ├── crime-and-safety.md
│   ├── internet-connectivity.md
│   ├── aerial-imagery-and-lot-analysis.md
│   └── neighbourhood-research.md
├── private/                        # ← NEVER published (committed, collaborator-only)
│   ├── README.md                   # explains the boundary
│   └── <slug>/                     # buyer-side per-property
│       ├── offer-log.md            # our offers/counters, target & walk-away prices
│       └── due-diligence.md        # subjects tracker (status, deadlines)
└── .claude/                        # tooling (agents, skills) — not published
```

**Slug convention:** `<house-number>-<abbreviated-street>` — e.g. `123-main-st`, `45-9th-ave`, `678-lake-rd`. Strip ordinals, abbreviate street types, keep it short and URL-safe.

---

## Publish boundary (READ THIS)

The repo is intended to be kept **private** (only your collaborators see the source), but **GitHub Pages publishes the entire `docs/` tree to the public web** at `https://thefrozenfire.github.io/property-diligence/`. Pages deploys from `master:/docs` with `.nojekyll`, so **every file under `docs/` is fetchable by anyone at its path** — not just what `index.html` references.

**The rule:**
- **`docs/` = seller-side, public, and publicly-derivable information.** Listings, BC Assessment / REW data, viewing notes, photos, PDS summaries, well/septic/subdivision research, zoning, the factual seller-position read — all fair game. **Analysis that is derivable from public records is also fine to publish**, even though it informs our position: comparable-sales valuations and comp grids, value ranges, $/sqft work, and observations about a seller's public price-drop history. The site is a *semi-private* GitHub Pages page; the concern is not obscurity, it's not tipping our actual hand.
- **`private/` = your *actual* negotiation position and transaction documents.** Specifically: the specific open / target / walk-away dollar numbers **you decide on**; negotiation strategy and tactics that are *your actual plan*; and **actual transaction documents** — draft offer contracts, counters, e-signature packages — plus subject-removal tracking. Committed (so your collaborators see it in the private repo) but **never under `docs/`, so never published**.
- The dividing line: *publicly-derivable analysis* (anyone with the public data could reproduce it) → `docs/`. *Our actual chosen numbers, tactics, and signed/draft paperwork* → `private/`.
- When a document mixes both (e.g. a comp valuation that ends in "so we open at $X, walk away at $Y"), **split it**: the factual + publicly-derivable analysis → `docs/`; the specific dollar targets we choose and our actual tactics → `private/<slug>/offer-log.md`.
- If genuinely unsure whether something reveals a number or tactic we did *not* derive purely from public data, keep it private or ask.

To change what's published, edit `docs/index.html`'s `ALL_PROPERTIES` / `GUIDES` arrays. Doc `path:` values there are relative to `index.html` (which lives in `docs/`), so they read `properties/<slug>/…` with **no** `docs/` prefix.

---

## Data Sources Overview

| Source | Auth | What it gives you |
|---|---|---|
| **REW.ca listing page** | None | Price, MLS#, agent, basic specs, photo URLs |
| **REW GraphQL** (`/graphql/rew-portal`) | Session cookies + CSRF | Assessments, sales history, nearby comps, schools, activity |
| **BC Assessment** (`bcassessment.ca`) | Session cookies | 10-year assessment history, beds/baths, floor areas, lot size, PID, legal description, 9 neighbours, 9 similar sales |
| **DataBC WFS** (`openmaps.gov.bc.ca`) | None | ALR polygons, ParcelMap BC boundaries, adjacent parcels |
| **OneHome portal** | Bearer token (user-specific) | Full MLS fields: room dimensions, heating, construction, foundation, flooring |
| **iGuide virtual tour** (`youriguide.com/...`) | None (HTML scrape) | Laser-measured room dimensions, all openings, floor plans |
| **Municipal / regional district** | None (manual search) | Council minutes, permit PDFs — context, not searchable API (URLs vary by jurisdiction) |
| **LTSA myLTSA** | Account, paid | Title search (~$15), document images (~$22 each) — user does this |
| **City Property File Search** | Email, fee varies | Permit history, occupancy permits, violations — user does this |

See `bc-property-research-sources.md` for the full catalogue and costs.

---

## The Process (Step by Step)

### 0. When the user adds documents

The user drops PDFs (PDS, title, zoning, quotes) into the property folder. They may dump them at the top of `docs/properties/` (or the repo root) rather than in a subfolder. **Always move PDFs into `docs/properties/<slug>/documents/`** before processing. Create the directory if needed.

### 1. Read the PDS first

PDS is the highest-information-density document. Extract:

- Sellers' full names
- Address + postal code
- Date of disclosure
- **Water + sewer type** (municipal / septic / well — septic is a major factor)
- Walls/ceiling insulated
- Asbestos, roof age, final building inspection
- Fireplace/wood stove approval status (WETT-certified?)
- Unauthorized accommodation (YES = illegal suite)
- Electrical/plumbing/HVAC/structural/moisture/roof leakage
- **Additional comments** (handwritten — always valuable)

**PDS reading — be careful with initials/checkbox columns.** The columns are YES / NO / Do Not Know / Does Not Apply. Handwritten initials can look similar across columns. If a reading surprises you (e.g. "roof leaking YES" on an otherwise clean house) — **verify with the user before writing it as fact**. Common real-world failure modes:
- Misreading a moisture/structural item as YES when it's actually NO (adjacent checkbox columns).
- Misreading a handwritten roof age (e.g. "2011" read as "20 years").
- Reading several items as YES from faint e-signature initials when they're all NO.

**Rule: if fewer than 2 items are NO on a building section, re-check. Real PDSes have mostly NO answers.**

### 2. Find the REW listing

The listing URL pattern is `https://www.rew.ca/properties/<house-number>-<se|sw|ne|nw>-<street-word>-<street-suffix>-<city>-bc`.

- Example shape: `123-se-5-avenue-<city>-bc`, `45-nw-9th-street-<city>-bc`
- If the address in the PDS doesn't obviously map, WebSearch or WebFetch the REW search page

Use `WebFetch` to extract basic listing details (price, MLS#, agent, year built, sqft, bed/bath, description).

### 3. Extract photo URLs and listing ID

```bash
curl -s 'https://www.rew.ca/properties/<slug>' \
  -H 'user-agent: Mozilla/5.0 ...' | \
  grep -oP 'assets-listings\.rew\.ca/listing/crea_ddf/\d+/00_[a-f0-9]+\.jpg' | sort -u > /tmp/<slug>_photos.txt
```

The number after `crea_ddf/` is the **CREA ID** (e.g. `29504909`). This is NOT the REW listing ID — REW's internal ID is different and is required for GraphQL queries. You typically cannot scrape the REW listing ID from the page source; you get it from a network request (see step 5).

### 4. Download photos at full resolution

```bash
DIR=docs/properties/<slug>/photos
i=0
while IFS= read -r url; do
  i=$((i+1))
  num=$(printf "%02d" $i)
  curl -s -o "$DIR/${num}.jpg" "https://${url}?width=3000" &
  if [ $((i % 15)) -eq 0 ]; then wait; fi
done < /tmp/<slug>_photos.txt
wait
```

**Always append `?width=3000`** to get full resolution. Without it, REW serves 1600x1200 thumbnails. Full-res is 3000x2250, ~1MB each. Throttle to 15 concurrent to avoid rate limits.

If photos fail on the first pass, check for hash truncation in whatever you pasted. Re-download failed ones from the original URL list.

### 5. REW GraphQL

**Preferred — the script (no browser at all).** REW GraphQL is anonymous; the
rew.ca homepage hands out the `session` cookie + CSRF token to anyone, so plain
curl does the whole job. Use the committed helper:

```bash
scripts/rew_pull.sh resolve 123                                   # find the slug (by house number)
scripts/rew_pull.sh property <slug> docs/properties/<our-slug>    # rew-data.json + photos/
scripts/rew_pull.sh data <listingId>                              # just the GraphQL JSON
```

It bootstraps cookies/CSRF itself, quotes the `ID`, runs each query separately
(tolerates the intermittent assessment/sales 502s), and downloads photos at
`?width=3000`. Only if Cloudflare ever starts challenging curl do you need the
browser — harvest cookies+CSRF from a tab and pass `REW_CSRF=... REW_COOKIEJAR=...`.

**Browser fallback (claude-in-chrome MCP)** — same anonymous approach by hand:
1. `navigate` a spare tab to the **light** `https://www.rew.ca/` homepage (NOT a
   listing page — the heavy listing renderer freezes `Runtime.evaluate` at 45s).
2. Read CSRF from `meta[name="csrf-token"]`; the anonymous httpOnly `session`
   cookie auto-attaches to same-origin `fetch(..., {credentials:'include'})`.
3. **`listingId` is an `ID` — pass it QUOTED** (`listingId:"7203769"`). A bare int
   makes the resolver 502/hang.
4. **Fire-and-forget + poll:** `await fetch` inside an eval times out; instead set
   `window.__r=...; fetch().then(...→window.__r)` (wrap in an async IIFE), return
   `'fired'`, then poll `window.__r` in separate quick evals. Parse JSON in-browser
   and return only `.data` (raw blobs can trip a content filter).
5. Slug = `<num>-<dir>-<street>-<city>-bc` (direction AFTER number, e.g.
   `123-nw-44-avenue`); find via `/properties/areas/<city>-bc[/page/N]`.
   listingId is in the listing HTML (`data-listing-id`); photos are `00_<hash>.jpg`
   in document order. Full detail in the `rew-graphql-api` memory.
   `assessmentHistory`/`salesHistory` can 502 intermittently or return land-only —
   fall back to BC Assessment + LTSA title.

**Fallback (manual cookies)** — if the autonomous path is blocked, REW cookies
expire daily, so:

1. User keeps a REW tab open in Chrome (`rew.ca/properties/...`)
2. Grab CSRF token from the page: `document.querySelector('meta[name="csrf-token"]')?.content`
3. Ask the user for a fresh curl command from the Network tab of a GraphQL request — this gives you the cookies AND the REW listing ID in one shot
4. **Never make the GraphQL call from browser JS.** See the feedback memory — it's fragile. Use curl from the shell.

Cookies to preserve from the curl command: `session`, `cf_clearance`, `__cf_bm`, `_rew_portal_session`. CSRF header: `x-csrf-token`.

**Working template** (replace `$LID`, `$SLUG`, cookies, CSRF):

```bash
curl -s 'https://www.rew.ca/graphql/rew-portal' \
  -H 'content-type: application/json' \
  -b 'session=...; cf_clearance=...; __cf_bm=...; _rew_portal_session=...' \
  -H 'origin: https://www.rew.ca' \
  -H "referer: https://www.rew.ca/properties/$SLUG" \
  -H 'user-agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36' \
  -H "x-csrf-token: $CSRF" \
  --data-raw "{\"query\":\"<query here>\"}" | python3 -m json.tool
```

**One-shot multi-query to run:**
```graphql
{
  assessments: assessmentHistory(listingId: $LID) {
    value valuePercentChange landValue buildingValue valuationDate
  }
  sales: salesHistory(listingId: $LID) {
    value valuePercentChange valuationDate
  }
  sold: nearbySoldListings(listingId: $LID) {
    sid address listPrice numBedrooms numBathrooms totalFloorArea propertyTypeLabel path soldDate
  }
  activity: listingActivity(listingId: $LID) {
    countListings countRecentListings priceAverage priceMedian
  }
  schools: nearbySchools(listingId: $LID) {
    name category grade address
  }
}
```

Save the result as `rew-data.json`.

**Separately** fetch nearby-for-sale (large response, keep it as a raw artifact per the feedback memory — don't summarize only):
```graphql
{ nearbyListingsForSale(listingId: $LID) {
    id address listPrice numBedrooms numBathrooms totalFloorArea propertyTypeLabel path
  } }
```

Save as `nearby-for-sale.json`.

**Do NOT request the `city` field** on the `Listing` type — it causes a server error. The Listing type also has `listPrice` not `price`. The SoldListing type has `sid` not `id`. See `reference_rew_graphql.md` in the memory system for the full schema notes.

### 6. BC Assessment — address-sensitive

**Preferred — the script (no browser).** bcassessment.ca works anonymously over
curl (GET homepage for a session cookie, then the AJAX endpoints). Use the helper:

```bash
scripts/bca_pull.sh resolve "123 main st"                          # list label|OID matches
scripts/bca_pull.sh property "123 main st" docs/properties/<slug>  # bca-propertyinfo.html + bca-summary.json
```

It bootstraps the session, disambiguates by city (set `DEFAULT_CITY` in the script), fetches
PropertyInformation, and parses the 10-yr `y10value` array + land/building split +
fields (year, beds/baths, floor areas, lot, PID, legal) into `bca-summary.json`.
Only if a WAF challenges curl do you need a browser-harvested jar (`BCA_COOKIEJAR=...`).

Address format matters and is finicky (the script's `resolve` shows what matched):
- **Strip ordinals** ("5th" → "5", "10th" → "10", "15th" → "15")
- **Abbreviate street types** where possible ("Avenue" → "ave", "Street" → "st", "Road" → "rd")
- **Omit directional suffixes** on first try ("SE" can be left off)
- **Use street name + number only**, no city

Examples of the normalized form that works:
- `123 5 ave` (not `123 5th ave se` — ordinal stripped, no direction)
- `456 main st`
- `678 old auto rd`
- `123%205%20ave` (URL-encoded form for curl)

```bash
# 1. Find the property ID
curl -s 'https://www.bcassessment.ca/Property/Search/GetByAddress?addr=<URL-encoded-address>' \
  -H 'X-Requested-With: XMLHttpRequest' \
  -b '<session cookies>'
# Returns: [{"label":"...","value":"<base64-OID>","gid":null}]

# 2. Fetch property info, nearby, and similar sales in parallel
OID='<base64-from-step-1>'
for endpoint in PropertyInformation Nearby SimilarSales; do
  curl -s "https://www.bcassessment.ca/Property/$endpoint" \
    -H 'Content-Type: application/x-www-form-urlencoded; charset=UTF-8' \
    -b '<session cookies>' \
    -H "Referer: https://www.bcassessment.ca/Property/Info/$OID" \
    -H 'X-Requested-With: XMLHttpRequest' \
    --data-raw "oid=${OID}%3D%3D" > "bca_$(echo $endpoint | tr A-Z a-z).html" &
done
wait
```

BC Assessment session cookies have been surprisingly durable across days — try the existing ones first. If they fail, the user can grab fresh ones the same way as REW.

**Save the HTML** as `bca-nearby.html` and `bca-similar-sales.html` (not just a summary — it's a raw artifact).

Parse PropertyInformation for:
- Current + previous year assessed value (land + building split)
- 10-year history from the `y10value` / `y10proppct` / `y10jurpct` JS arrays embedded in the HTML
- Year built, bedrooms, baths, first floor area, basement finish area, lot size
- Carport/garage letters (`C` / `G`)
- PID and legal description

**Note the discrepancy:** BC Assessment often lists different bed/bath counts than the MLS listing. Not a data error — BCA counts rooms that could be bedrooms; MLS counts what's advertised. Document both.

### 7. Title (PDF from user)

When the user pulls a title via LTSA and drops it in, extract:

- Title number + "from" title number
- Application received/entered dates
- **Registered owners** (full names, occupations, mailing address)
- Tax authority
- PID + legal description
- **Legal notations** (e.g. "This title may be affected by the Agricultural Land Commission Act" = in the ALR)
- **Charges, liens, and interests** — every row, including Cancelled ones. Note cancellation date if present.
- Transfers, pending applications
- Declared value (what they paid — may differ from reported sale price)

**The title tells you if the property is mortgage-free.** A cancelled-only mortgage or no mortgage = mortgage-free. This is huge for negotiation.

**Owner mailing address** reveals if the property is their primary residence. An out-of-town mailing address for the subject property = investment/second home = different negotiation dynamics.

### 8. ALR + ParcelMap checks (DataBC WFS)

Run as a general-purpose Agent. Prompt template:

> Check two things for PID `<PID>` at `<address>` (coordinates ~`<lat>`, `<lng>`):
>
> 1. ALR check via `WHSE_LEGAL_ADMIN_BOUNDARIES.OATS_ALR_POLYS` on `openmaps.gov.bc.ca` WFS. Point-in-polygon test, not bounding box.
>
> 2. ParcelMap BC lot boundaries via `WHSE_CADASTRE.PMBC_PARCEL_FABRIC_POLY_SVW`. Return: lot area, perimeter, boundary coordinates, plan number, adjacent parcels, what borders the property.

**Don't skip ALR for urban lots** — ALR polygons can sit right inside city limits. **Definitely check ALR for anything over ~0.5 acres** — rural acreages frequently fall in the ALR.

### 9. OneHome (if user provides a link)

The user sometimes sends a OneHome portal link. It uses a Bearer token embedded in the URL. Extract the query parameters from the URL, note the token, and hit the GraphQL endpoint:

```bash
curl -s 'https://services.onehome.com/graphql?ListingById' \
  -H 'authorization: Bearer <token>' \
  -H 'content-type: application/json' \
  -H 'origin: https://portal.onehome.com' \
  -H 'referer: https://portal.onehome.com/' \
  --data-raw '<ListingById query>'
```

The `ListingById` operation gives you structured MLS fields the REW page doesn't expose — heating type, cooling, foundation, construction materials, roof, flooring, exact room dimensions. Save as `onehome-listing-data.json`.

**Avoid these invalid `customProperty` fields** (they'll error): `SqFtMain`, `SqFtLower`, `SqFtBasement`, `SqFtOther`, `DenFlexYN`. Use the `property` object fields instead.

### 10. iGuide virtual tour (if one exists)

iGuide pages embed a `viewerParams` JavaScript object with a `fullSummary` containing laser-measured dimensions for every room and opening. Scrape it:

```bash
curl -s '<iguide URL>' > /tmp/iguide.html
# Then extract the fullSummary JSON block with balanced-brace parsing
```

Save the parsed result as `iguide-measurements.json` in the property folder. It's gold for floor plans, window/door counts, and egress compliance checks.

**iGuide will also reveal if a "bedroom" has no windows** — critical for suite legality questions.

### 11. Council minutes search (low priority, do in parallel)

Dispatch as an Agent. Prompt it to search the local municipality's council-agenda portal (e.g. an `AgendaCenter` or eScribe meetings site) for the address and street. Look for:
- Development permits, variance permits, rezoning on this address or adjacent
- SSMUH bylaw impacts (R-1 → R-10/R-17 rezonings affect many properties)
- RCMP reports mentioning the street

Rarely returns a direct hit, but the area context (e.g. "86-unit townhouse approved one block over") is useful.

### 12. Photo analysis — dispatch as parallel Agents

Split photos into batches of ~20-25 and dispatch general-purpose Agents in parallel. Each agent prompt should include:

- Full property context (year built, specs, price, features)
- **The photo range to read** (e.g. "01.jpg through 25.jpg in `docs/properties/<slug>/photos/`" — give the agent an absolute path on your machine)
- Specific things to look for, tailored to the era and listing claims:
  - **Plumbing visible?** (Poly-B grey, galvanized silver, copper, PEX)
  - **Electrical panel?** (Federal Pacific/Stab-Lok = known hazard; fuse box; amperage)
  - **Asbestos indicators** (9x9 tiles, textured ceilings, pipe wrap, vermiculite)
  - **Wood stove/fireplace** condition and venting
  - **Windows** (original single-pane vs replacement double-pane, seal failure)
  - **Roof** from exterior/aerial shots
  - **Foundation** cracks, efflorescence, moisture
  - **Smoking/pet evidence**
  - **Lot borders** — trees, fencing, neighbours, what backs onto the property
  - **Era-specific risks** (see `1980-home-risks.md` — analogous risks for 1960s and 1970s builds)

Watch for **photos from the wrong property** — MLS systems sometimes cross-contaminate listings, so a couple of photos in a set can belong to a different home.

Watch for **missing critical areas**: if the listing has no photo of the electrical panel, plumbing, basement mechanicals, or suite bedrooms, note it as a red flag. Sellers tend to omit photos of things that are deficient.

Watch for **floor plan images** (often embedded as one of the photos — iGuide-style). Extract the room dimensions and sqft numbers from those.

### 13. Write `listing.md`

Structure:

```markdown
# <Full address>

## Listing
Price, MLS#, agent, URL, REW listing ID, days on market

## Property Details
Type, year built, bed/bath, floor areas, lot size, taxes, heating,
cooling, parking, foundation, construction, roof, flooring, basement,
water, sewer, coordinates

Description (from the listing)

### Room Dimensions (iGuide or OneHome or MLS)

## Title & Land
PID, title #, zoning, legal description, ownership

### Zoning Summary
Max units, height, coverage, setbacks, permitted uses

## Title — Charges, Liens and Interests
Table of every charge

## Property Disclosure Statement (PDS) — <date>
Sellers, key findings (positive + items of note), seller comments

## BC Assessment Data
Current assessed value (land + building), 10-year history table

### Sales History
From REW GraphQL

### Neighbouring Properties (BC Assessment)
Table of 9 neighbours with values and specs

### BC Assessment Similar Sales
Table of 9 comps with sale prices and dates

## Nearby Market Activity (REW)
Active count, average, median, nearby sold comps table

## Nearby Schools
Table from REW GraphQL

## Research Checklist
Free/online, paid records, area research, seller/agent requests
(checkboxes, with completed items marked [x] and a note about what was found)

## Assessment Against Criteria
Table: location, budget, family home, forest, wood stove
```

### 14. Write `README.md`

This is what the user sees first on the site. Keep it skimmable. **Every property's README must include a "Title & Ownership" section** (even if the title PDF hasn't been pulled yet — say so).

```markdown
# <Address> — $<price>

<One-line spec summary>
<Construction summary>
MLS <#> | Agent: <name> (<phone>)

## At a Glance
Price, assessed, taxes, zoning, key features, equity position

## Title & Ownership
| Title # | ... |
| PID | ... |
| Owners | ... |
| Mortgage | ... |
| Legal Notations | ... |
| Charges | ... |

## Criteria Match
Table of 5 criteria with ✓/✗/?

## Key Concerns — Verify at Viewing
Numbered list, ~5-8 items, each with a paragraph and bullet checklist

## PDS Highlights
(If PDS processed — a brief summary of what was disclosed)

## Seller Position
Buy date, buy price, mortgage status, equity, negotiation implications

## Comparison to Other Properties
(Optional but useful — table comparing to the other properties)

## Questions for the Agent
Specific to this property

## Viewing Tasks
Specific to this property (e.g. "find survey pins", "check the RV garage")

## Offer Conditions to Include (if proceeding)

## Detailed Documents
Table linking to listing.md, viewing-checklist.md, photo-analysis.md, photos/, documents/
```

### 15. Write `viewing-checklist.md`

Organized by priority tier: **CRITICAL / HIGH PRIORITY / MODERATE / QUESTIONS FOR AGENT / SMELL & SENSE CHECK**.

Tailor to the specific property's disclosures and age. A 1960 home gets very different checks than a 1980 home (see `1980-home-risks.md` for the framework; extrapolate backward for older builds).

Every property's viewing checklist **must include**:
- Electrical panel brand + amperage
- Plumbing material (under sinks, mechanical closet, hot water tank)
- Attic access — insulation type, sheathing condition
- Foundation — cracks, moisture, efflorescence
- Water heater age
- Furnace age and fuel type
- Roof type and age
- Smell check — mold, smoke, pets, damp

### 16. Write `photo-analysis.md`

Structured summary of what the photo-analysis Agents found:

- Key findings (positives and concerns)
- Major gaps (what's NOT shown)
- Floor plan data from any iGuide/embedded plan photos
- Room-by-room or area-by-area index mapping photo numbers to rooms
- Property features visible (pool, workshop, outbuildings)
- Flagged items for the viewing checklist

### 17. Mortgage estimate (only if we have purchase data)

Only write `mortgage-estimate.md` if sales history gives us a purchase date and price close enough to be meaningful (last ~10 years). For older purchases (30+ years), just note in the README that the seller is mortgage-free.

For recent purchases, build a Python model (the `seller-position-analysis` skill and `docs/financial-modeling.md` describe the approach). Uses historical rates at origination, rate at renewal (typically 5-year terms), amortization, CMHC premiums. Scenarios for 5/10/15/20% down.

### 18. Update `docs/index.html`

Add the new property to the `PROPERTIES` array:

```javascript
{
  id: '<slug>',
  label: '<Short address>',
  price: '$<asking>',
  docs: [
    { id: 'readme', label: 'Summary', path: 'properties/<slug>/README.md' },
    { id: 'listing', label: 'Full Details', path: 'properties/<slug>/listing.md' },
    { id: 'viewing', label: 'Viewing Checklist', path: 'properties/<slug>/viewing-checklist.md' },
    { id: 'photos', label: 'Photo Analysis', path: 'properties/<slug>/photo-analysis.md' },
    // Optional:
    { id: 'mortgage', label: 'Mortgage Est.', path: 'properties/<slug>/mortgage-estimate.md' },
  ]
},
```

Don't forget to add every markdown file you created — a missing tab in `index.html` is the most common cause of a doc that "won't show up" on the site.

### 18b. Regenerate the agent index

After editing `docs/index.html` (or adding/removing any `docs/**.md`), run:

```
python3 scripts/build_agent_index.py
```

This regenerates `docs/llms.txt`, `docs/llms-full.txt`, `docs/sitemap.xml`,
`docs/robots.txt`, and the no-JS fallback link index inside `docs/index.html`
(between the `AGENT-INDEX` markers) — keeping the site fetchable by agents/
crawlers that don't run JavaScript. It walks `docs/` only, so `private/` is never
indexed. Stage the regenerated files in the same commit.

### 19. Commit and push

Single commit per "pass" on a property. Commit message format:

```
<Verb> <address> <action summary>

<Key findings bullet list>
```

Example shapes:
- `Add <address> property documents and listing summary`
- `Add REW listing data, assessments, sales history, and nearby comps for <address>`
- `Populate <address> with listing data, PDS analysis, and research`
- `Add <address> — $<price>, <lot size>, <septic/municipal>, <year> <style>`

---

## Parallelization Strategy

When populating a fresh property, run these **in parallel** as independent Agent or Bash calls:

**Batch 1 (no auth required):**
- Download photos (Bash background, 15 concurrent)
- BC Assessment fetch (Bash, 3 endpoints in parallel)
- WebFetch REW listing page for basic details
- ALR + ParcelMap Agent
- Council minutes search Agent

**Batch 2 (needs fresh REW cookies):**
- REW GraphQL main query (assessments, sales, sold, activity, schools)
- REW GraphQL nearby-for-sale query

**Batch 3 (after photos download):**
- Photo analysis Agents (split into 3 batches of ~20-25 photos)

**Batch 4 (after all data collected):**
- Write listing.md, README.md, viewing-checklist.md, photo-analysis.md

**Batch 5:**
- Update docs/index.html, commit, push

Total time from PDS drop to committed full data: ~15-25 minutes depending on property photo count.

---

## Hard-Won Lessons

1. **Don't make API calls from browser JavaScript.** Grab cookies/tokens from the browser, do the actual calls with curl. Browser JS fetch is fragile, blocked, or truncated unpredictably. (See feedback memory.)

2. **Save nearby listings as raw JSON artifacts**, not just summaries. They're useful for broader area analysis later. (See feedback memory.)

3. **PDS reading is error-prone.** Initials in checkbox columns are small. If your reading makes the property look unusually bad (or unusually good), double-check before committing. Flag ambiguous ones to the user.

4. **Handwritten numbers can be misread.** "2011" as "20 years". "20//" as "20 years". Always interpret dates and ages with suspicion.

5. **Watch for wrong-property photos.** MLS photo mixups happen. Flag them; don't incorporate them into the analysis.

6. **Property files appear at the repo root.** The user sometimes dumps PDFs at the repo root or `docs/properties/`. Move them into `docs/properties/<slug>/documents/` before processing.

7. **REW cookies expire in ~24 hours.** BC Assessment cookies last longer (days). DataBC WFS and REW photo CDN need no auth at all.

8. **Full-resolution photos require `?width=3000`.** Without it you get 1600x1200 thumbnails, which are too small for detail analysis.

9. **Always use `crea_ddf/<CREA-ID>`** for photo URLs. That ID is NOT the same as the REW internal listing ID you need for GraphQL queries. Get the REW listing ID from a network request.

10. **BC Assessment + MLS bed/bath counts often disagree.** Both are correct in their own way. Document both.

11. **ALR status is binary but consequential.** Check it for every property, not just rural ones. The legal notation on title is the definitive signal ("This title may be affected by the Agricultural Land Commission Act").

12. **Owner mailing address reveals intent.** An out-of-town owner selling the subject property = investment/second home. Different negotiation dynamics than a family selling their primary home.

13. **Auth-gated material comes through the listing agent.** OneHome portal links, PDS documents, title searches, etc. typically arrive via the buyer's realtor — note who that is in your own memory files, not here.

14. **GitHub Pages is public.** Keep the repo private, but remember the rendered `docs/` site is on the public web. Never put buyer-side numbers or tactics under `docs/`.

15. **Site rendering issues are almost always missing tabs in index.html**, not failed fetches. The `.md` files serve fine; check the `PROPERTIES` array has all the docs referenced.

---

## Memory System

User-level memory for this project lives in your Claude Code project memory directory. Create these entries for your own search (they ship empty in this template):

- `user_profile.md`, `user_profile_details.md` — who you are, household, your realtor
- `project_search_criteria.md` — your budget, target area, must-haves (used for the ✓/✗ "Criteria Match" on each property)
- `reference_rew_graphql.md` — REW GraphQL schema notes and gotchas
- `reference_bcassessment.md` — BC Assessment API notes
- `feedback_cookies.md` — don't call APIs from browser JS; grab cookies, use curl
- `feedback_nearby_data.md` — save nearby listings as raw JSON artifacts

Update these when new gotchas emerge. Add new `feedback_*.md` files when the user gives guidance that should persist.
