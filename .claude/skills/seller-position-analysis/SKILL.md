---
name: seller-position-analysis
description: >
  Produce a deep, evidence-based analysis of a seller's likely financial
  position and sell-pressure for a property. Use when title/sales data is in
  hand and you want to understand negotiation leverage — when did they buy, what
  did they likely pay, what was their mortgage rate at origination and renewal,
  how much equity, and how motivated are they. Pulls real historical lending
  rates from the Bank of Canada Valet API (stable, free, no auth) rather than
  guessing. Writes seller-position-analysis.md.
argument-hint: "<property slug, e.g. 123-main-st>"
arguments: slug
allowed-tools: Bash, Read, Write, Edit, Glob, Grep, WebSearch
---

Analyze the seller's financial position for: **docs/properties/$ARGUMENTS/**

> **Publish boundary.** The *factual / qualitative* seller-position read
> (tenure, mortgage status, equity estimate, pressure score) is seller-side
> research and is published to `docs/`. But **specific buyer-side numbers — our
> target open, walk-up, and walk-away prices — must NOT go in the published
> doc.** Put those in `private/<slug>/offer-log.md` (never published). See
> `.claude/CLAUDE.md` § Publish boundary.

Goal: a well-researched read on **sell pressure and negotiation leverage**,
grounded in real lending-rate history — not vibes. See `docs/financial-modeling.md`
for the modeling approach; if an earlier property already has a
`seller-position-analysis.md` / `mortgage-estimate.md`, use it as a quality bar.

## 1. Gather the inputs (from the property folder)

Read whatever exists: `listing.md`, title PDF/notes in `documents/`,
`rew-data.json` (sales + assessment history), BC Assessment data. Extract:
- **Purchase date + declared/purchase price** (title declared value or sales history)
- **Mortgage(s) on title** — lender, registration date, amount if shown, and
  whether any are cancelled (a cancelled-only / no mortgage = mortgage-free)
- **Owner mailing address** (primary residence vs investment/second home)
- **Tenure, life-stage cues** (MLS show remarks, "estate sale", etc.)
- **Charges/liens** — MIC/private lenders, judgments, bridge financing (see the
  title-signals memory for how to read these as motivation cues)

## 2. Pull real historical rates — Bank of Canada Valet API (the stable source)

The **Bank of Canada Valet API** is the canonical, free, no-auth, stable source
for Canadian historical lending rates. Base: `https://www.bankofcanada.ca/valet`.
JSON observations endpoint:
`https://www.bankofcanada.ca/valet/observations/<SERIES>/json?start_date=YYYY-MM-DD&end_date=YYYY-MM-DD`

Verified series (confirmed working — data goes back many years):

| Series | What it is | Use for |
|---|---|---|
| `V80691335` | **5-year conventional mortgage rate** (posted, weekly) | rate at origination & at each ~5-yr renewal |
| `V80691311` | **Prime rate** (weekly) | variable-rate mortgages, HELOCs |
| `V39079` | **Bank rate** (target overnight + 0.25%) | policy-rate context / variable trajectory |
| `BD.CDN.5YR.DQ.YLD` | **GoC 5-year benchmark bond yield** (daily) | leading indicator of fixed-rate moves |

Example — the posted 5-yr rate the week they likely originated:
```bash
curl -s 'https://www.bankofcanada.ca/valet/observations/V80691335/json?start_date=2017-01-01&end_date=2017-02-15' \
  | python3 -m json.tool
```
Posted rates run above contract/discounted rates; note that a typical
discounted 5-yr is roughly posted minus ~1.5–2.0 pts in tight markets — state
your assumption explicitly. For private/MIC lenders (e.g. Amur, Alpine), rates
are far above bank posted; use the lender's known range and say so.

If the Valet API is unreachable, fall back to `WebSearch` for the historical
posted 5-year rate for the relevant month, and cite the source.

## 3. Model and analyze

- Estimate the original mortgage balance, payments, and remaining balance now,
  using the origination rate, a standard 25-yr amortization, and renewal at the
  prevailing rate from the series above (5-yr terms). CMHC premium if <20% down.
- Estimate current **equity** = (current assessed/market value) − (est. balance).
- Translate into **sell pressure**: mortgage-free + long tenure = low financial
  pressure; recent high-rate renewal, MIC/bridge lender, or short tenure with
  little equity = higher pressure. Separate *financial* pressure from *timing*
  pressure (life-stage, relocation, adjacent development, market window).

## 4. Write the outputs (mind the publish boundary)

**Published** → `docs/properties/$ARGUMENTS/seller-position-analysis.md`:
TL;DR, ownership/mortgage facts (with sources), a rate-history table (with the
exact Valet series values you pulled and the dates), the equity estimate with
assumptions stated, and a pressure-score table (financial vs timing). This is
seller-side research published on the public site. Be explicit about
every assumption — never present an estimate as a known fact.

**Private** → `private/$ARGUMENTS/offer-log.md` (created if absent, never
published): the buyer-side conclusions — recommended open / walk-up / walk-away
prices and negotiation posture. Keep specific target dollar figures out of the
published doc; reference that the strategy lives in `private/`.
