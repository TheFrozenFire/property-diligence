# Data Sources — the public record, in depth

> Deep-dive companion to the Methodology overview. What each source gives you,
> what it costs, what authentication it needs, how it's queried, and its
> gotchas. Most of this is free or low-cost and needs no licence to *retrieve* —
> interpreting it is where the licensed professional still matters.

## Quick map

| Source | Auth | Cost | Gives you |
|---|---|---|---|
| REW.ca / realtor.ca listing | none | free | price, MLS#, agent, specs, photos, description |
| REW GraphQL (portal) | session cookies + CSRF | free | assessment history, sold comps, nearby activity, schools |
| BC Assessment | session cookies | free | 10-yr assessed values, beds/baths, areas, lot, PID, legal description |
| DataBC WFS (ALR + ParcelMap) | none | free | ALR polygons, parcel boundary/area, PID, plan, neighbours |
| GWELLS | none (anonymous) | free | well depth, yield, aquifer, driller, construction date |
| Interior Health septic records | request | paid (~$50) | onsite sewerage filings (post-2005) |
| LTSA title (myLTSA) | account | ~$15 + ~$22/charge doc | owners, charges, covenants, easements, mortgages, legal notations |
| OneHome portal | buyer's Bearer token | free (buyer access) | full MLS fields: heating, foundation, construction, room dimensions |
| iGuide tour | none (HTML scrape) | free | laser-measured room dimensions, floor plans, openings |
| Municipal / regional-district records | none (manual) | free | zoning, bylaws, council/board minutes, permits, rezonings |
| Bank of Canada Valet API | none | free | historical mortgage / prime / bank-rate / bond-yield series |

---

## REW.ca listing page (no auth)
The fastest first read: asking price, MLS#, listing agent + brokerage, year built,
sqft, beds/baths, lot, property type, description, and the **CREA photo ID** (the
number in the image path `…/crea_ddf/<CREA-ID>/…`). Photos download at full
resolution by appending `?width=3000` (otherwise you get 1600×1200 thumbnails).
**Gotcha:** the CREA photo ID is *not* the REW internal listing ID needed for the
GraphQL portal — that comes from a network request.

## REW GraphQL portal (session cookies + CSRF)
The `/graphql/rew-portal` endpoint returns assessment history, sales history,
nearby sold comps, listing activity (counts, average/median), and nearby schools.
**Gotchas:** cookies expire in ~24h; never call it from browser JS (fragile/
blocked) — grab cookies and run `curl` from a shell; the `Listing` type uses
`listPrice` not `price` and errors on a `city` field; `SoldListing` uses `sid`.

## BC Assessment (session cookies, durable for days)
Address search → property info, nearby (9 neighbours), and similar sales (9
comps). Yields current + prior assessed value (land/building split), a 10-year
history embedded in JS arrays, year built, beds/baths, floor areas, lot size,
PID and legal description. **Gotcha:** BCA bed/bath counts routinely disagree with
the MLS listing — both are "right" in their own frame; document both. **Caveat:**
assessed value is a mass-appraisal estimate at a fixed valuation date and lags the
market ~18 months; it is weak on rural/acreage/manufactured stock. Treat
assessed-to-list ratios as a loose sanity check, never an anchor.

## DataBC WFS — ALR + ParcelMap (no auth)
Two layers on `openmaps.gov.bc.ca`:
- `WHSE_LEGAL_ADMIN_BOUNDARIES.OATS_ALR_POLYS` — Agricultural Land Reserve.
- `WHSE_CADASTRE.PMBC_PARCEL_FABRIC_POLY_SVW` — ParcelMap BC: boundary, area,
  perimeter, plan number, adjacent parcels.

**Method gotcha:** use a bounding-box query plus a *local* point-in-polygon test;
CQL `INTERSECTS` returns 0 features unreliably. **Interpretation caveat:** a
point-in-polygon hit is a *strong preliminary indication* of ALR status — not a
ruling. Boundary edges, partial inclusion, and non-adhering-use status must be
confirmed with the Agricultural Land Commission, and the published polygon can
lag recent ALC decisions.

## GWELLS — groundwater wells (anonymous, free)
The province's well registry: well tag #, construction date, depth, yield (often
the driller's *initial* test, not sustained yield), aquifer ID, and driller. The
v1 API (`apps.nrs.gov.bc.ca/gwells/api/v1/wells/<tag>`) returns owner, driller,
and company. **Gotcha:** many wells — especially older ones — are **unregistered**,
so absence of a record is not absence of a well. A marginal initial yield (~1
USGPM) warrants a real flow test, not a conclusion.

## Interior Health septic records (paid request, ~$50)
A **records search** (not a "filing" — that's what an installer submits). Returns
onsite sewerage system filings. **Gotcha:** the modern filing regime dates to mid-
2005; pre-2005 systems frequently have **no filing on record**, so a request may
return nothing.

## LTSA title — myLTSA (account; ~$15 title, ~$22 per charge document)
A title search gives registered owners (+ occupations, mailing address), PID,
legal description, **legal notations** (e.g. "may be affected by the Agricultural
Land Commission Act" = in the ALR), and every **charge, lien, and interest**
(mortgages, Section 219 covenants, rights-of-way, easements), including cancelled
ones. The **owner mailing address** signals whether it's a primary residence vs.
an investment/second home — a negotiation cue. **The title also reveals whether a
property is mortgage-free** (a huge negotiation fact). **Cost gotcha:** the ~$15
buys the title; the underlying covenant/charge *documents* are ordered separately
(~$22 each). **Interpretation caveat:** locating and quoting a charge is not
interpreting its legal effect — that's a lawyer's job (a Development Variance
Permit varies a *zoning bylaw*, not a registered covenant).

## OneHome portal (buyer's own Bearer token)
When the buyer's agent shares a OneHome link, it carries a user-specific Bearer
token. The `ListingById` GraphQL operation returns structured MLS fields the
public listing omits — heating type, cooling, foundation, construction materials,
roof, flooring, exact room dimensions. **Gotcha:** several `customProperty`
fields error (`SqFtMain`, `SqFtLower`, etc.); use the `property` object fields.
Note: this access typically comes *through the realtor* — the agent accelerates
the reading, not the access.

## iGuide virtual tours (no auth, HTML scrape)
iGuide pages embed a `viewerParams` object with a `fullSummary` of laser-measured
dimensions for every room and opening — gold for floor plans, window/door counts,
and egress/suite-legality checks (e.g. a "bedroom" with no window).

## Municipal & regional-district records (manual, free)
Council/board agendas, minutes, staff reports, bylaws, and permit PDFs. Not a
searchable API, but the highest-value *context* source — this is where a
neighbour's rezoning, a subdivision application, or a development variance lives.
Reading these well is what surfaced the family-subdivision and well-interference
findings in the overview.

## Bank of Canada Valet API (no auth, free, stable)
Historical Canadian rate series in JSON
(`bankofcanada.ca/valet/observations/<SERIES>/json`). Verified series:
`V80691335` 5-year **posted** conventional mortgage (weekly), `V80691311` prime,
`V39079` bank rate, `BD.CDN.5YR.DQ.YLD` GoC 5-year benchmark yield. **Critical
caveat:** the conventional-mortgage series is the **posted** rate — historically
1–2 points above the **discounted contract** rate borrowers actually received. A
seller-position model that uses posted rates as the seller's real origination
rate **overstates their interest cost and understates their equity**; always
state the posted→contract discount as an explicit assumption.

## Paid records the buyer (not the AI) orders
- **LTSA title + charge documents** (above).
- **City/municipal Property File Search** (~$50) — permit history, occupancy
  permits, violations.
These need a human; the agent does the reading once they're in hand.
