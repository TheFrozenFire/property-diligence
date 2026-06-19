# Property Diligence — an AI-assisted property research framework

A small, reproducible system for researching residential property purchases from
public records — built around a documented agent workflow, a set of helper
scripts, and a published dashboard. Point it at a street address and it turns
that address into a structured due-diligence dossier: listing facts, assessment
and sales history, parcel/zoning/ALR status, well and septic records, photo
analysis, a seller-position read, and a viewing checklist.

It is **British Columbia–focused** — the data sources (REW.ca, BC Assessment,
DataBC/ParcelMap, the ALR, GWELLS, LTSA) are BC-specific — but the method
(documented workflow + tools + guardrails + human sign-off) transfers to any
jurisdiction if you swap the sources.

> This is a **template**, extracted and genericized from a working private repo.
> It ships with the framework and guides but **no example properties** — you add
> those as you research. Personal details, candidate addresses, and any
> buyer-side negotiation content have been removed.

---

## What's in here

| Place | What it is |
|---|---|
| `docs/` | The **published website** (GitHub Pages serves this whole tree publicly). |
| `docs/properties/<slug>/` | Per-property research (you create these): summary, full details, viewing checklist, photos, well/septic, seller position. |
| `docs/*.md` | **General research guides** — BC data sources, 1980-era home risks, insurance, financial modeling, crime & safety, internet, aerial/lot, neighbourhood. |
| `docs/methodology/` | A longer write-up of the approach, data sources, guardrails, and the BC regulatory landscape. |
| `private/` | **Buyer-side material** (your offers, target prices, negotiation notes) — committed so collaborators see it, but **never published** (outside `docs/`). |
| `.claude/` | The agent's instructions (`CLAUDE.md`), skills (`new-property`, `seller-position-analysis`, `issue-monitor`), and the `property-issue-agent`. |
| `scripts/` | Helper scripts: `rew_pull.sh` (REW listing/photos), `bca_pull.sh` (BC Assessment), `build_agent_index.py` (regenerates the agent/crawler index). |
| `.github/workflows/` | GitHub Pages deploy + PR preview. |

---

## How it works

The workflow lives in [`.claude/CLAUDE.md`](.claude/CLAUDE.md) — read it first.
The short version:

1. **Add an address.** Either invoke the `new-property` skill directly (e.g.
   *"add 123 Main St"*), or — if you wire up the optional issue automation — open
   a GitHub Issue with the address as the title and let the `property-issue-agent`
   pick it up.
2. **The agent does the no-auth research pass** (listing, parcel/ALR, wells) and
   scaffolds the property folder, clearly marking auth-gated steps (BC Assessment,
   REW GraphQL, OneHome, PDS) as PENDING for a human to finish.
3. **You finish the auth-gated bits** and the deeper analysis (PDS reading,
   seller-position, photo analysis) following the workflow.
4. **The site renders it.** `docs/index.html` is a small client-side app that
   reads the Markdown files; every doc is also fetchable as plain Markdown for
   agents/crawlers (`/llms.txt`, `/sitemap.xml`).

It never fabricates data — anything it couldn't retrieve is marked PENDING.

---

## ⚠️ Public vs. private boundary

Keep the repo **private**, but remember **GitHub Pages publishes the entire
`docs/` tree to the public web**. So:

- ✅ **Seller-side & publicly-derivable info → `docs/`**: listings, assessments,
  property condition, PDS summaries, well records, zoning, photos, comparable-sales
  analysis.
- 🔒 **Buyer-side info → `private/`**: your offer amounts, target/walk-away prices,
  and negotiation strategy. These stay off the public web.

When in doubt, treat it as buyer-side. Full rules: [`.claude/CLAUDE.md`](.claude/CLAUDE.md)
→ "Publish boundary", and [`private/README.md`](private/README.md).

---

## Setup (if you fork this)

This canonical copy is wired for `TheFrozenFire/property-diligence`. To run your
own:

1. **Fork / create a repo** and enable **GitHub Pages** to deploy from
   `master` → `/docs`.
2. **Replace the owner/URL** throughout with your own:
   - `TheFrozenFire/property-diligence` → `<your-user>/<your-repo>` and
     `thefrozenfire.github.io/property-diligence` → your Pages host. They appear
     in `scripts/build_agent_index.py` (`BASE`), `docs/index.html`, the workflows,
     and `.claude/`. Then re-run `python3 scripts/build_agent_index.py`.
   - In the helper scripts, set your area/city: `REW_AREA` in `scripts/rew_pull.sh`
     and `BCA_CITY` (or `DEFAULT_CITY`) in `scripts/bca_pull.sh`.
3. **Add your own memory files** for the agent (who you are, your search
   criteria, your realtor) — see the "Memory System" section of `.claude/CLAUDE.md`.
4. **Add your first property** and run `python3 scripts/build_agent_index.py`
   after any change under `docs/`.

---

## Disclaimer

This is a **personal research method**, not professional advice — not an
appraisal, title search, inspection, or real estate service. AI-assisted research
can be confidently wrong (this framework has misread property disclosures more
than once), so every interpretive conclusion is an *advisory input* that needs
human sign-off. Anyone reproducing it assumes all risk.
