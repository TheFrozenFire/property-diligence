# The Already-Informed Client

### How AI and public data are changing home-buying research — and what that means for the professionals who guide it

> **Executive summary.** Deeper detail lives in the sub-tabs above:
> **Data Sources · Workflow & Architecture · Expert Contributions · Guardrails & Limits · Regulatory Landscape · Conduct → AI Mapping.**
>
> This is a personal research method for a personal property search — **not** professional
> advice, an appraisal, a title search, an inspection, or real estate services,
> and not to be relied on by others as such. Anyone reproducing it assumes all
> risk; the safeguards described reduce, but do not eliminate, confident-but-wrong
> output. Prepared as a discussion piece for a realtors' association panel.

---

## Start with a story

On one rural property, the listing was clean. But reading the regional
district's public records, the agent worked through a stack of subdivision
bylaws and staff reports for a development proposed on the parcel *next door*,
reconstructed its approval timeline — and surfaced that the people applying to
subdivide appeared to be **family of the seller**. It also noticed that the
property's well and the developer's test well drew from the *same* thin bedrock
aquifer at about the same marginal yield — a possible water-interference risk
worth raising before removing conditions.

The honest part: **most buyers' agents wouldn't have caught either** — not for
lack of skill, but because nobody has the hours to read a neighbour's rezoning
file for every showing. That's the shift. And notice it didn't make anyone
redundant; it gave the people advising the buyer *sharper questions to chase.*

## The shift in one sentence

For a century, the information needed to evaluate a home — worth, condition,
legal constraints, financing — was *specialized*, held by professionals through
licensed access. Much of that **information-gathering** is now directly reachable
by a motivated buyer, and AI can gather and cross-check it at a depth never
economic for a single deal. But information-gathering was always the smaller share
of the work. **Judgment, representation, and accountability are the larger share —
and they don't commoditize.** The professional's value moves toward them.

This describes maybe the most-prepared few percent of buyers today — but that
group is growing, and they walk into agents' and lenders' offices already
informed. The floor of buyer preparation just rose.

## What we built

A small, reproducible system: a **version-controlled folder** as the single
source of truth (one per property); a **published dashboard** that renders the
research for the people who need it (household, collaborators, your realtor); an
**AI agent** with a written procedure that turns
an address into a research dossier; and an intake **queue on GitHub Issues** —
drop an address or a PDF and the agent researches it, each issue a living
per-property thread. The differentiator isn't budget or proprietary data — it's
*method and discipline.* (Details: **Workflow & Architecture** tab.)

## What it can and can't do

**Can:** retrieve and cross-check public records (listings, assessments, parcel
& ALR, title charges, wells, septic, zoning, historical rates), reconstruct
listing history, model financing, triage photos, surface adverse facts a busy
human might miss. (Details: **Data Sources** and **Expert Contributions** tabs.)

**Can't:** give legal advice, certify value, inspect a house, read seller
*motivation*, reach off-market inventory, or carry accountability. It also gets
things wrong — we have misread a property disclosure more than once. Every
consequential, interpretive conclusion is an *advisory input* requiring human
sign-off. (Details: **Guardrails & Limits** tab.)

## What it means for the room

- **Realtors** — you're often the one supplying the gated access (MLS feed,
  disclosures, title) *and* the one who catches the confident-but-wrong AI read.
  Your judgment and representation become the product.
- **Lenders** — better-prepared borrowers, and the rural/manufactured-home edge
  cases that kill deals late (CSA-Z240, well/septic, ALR, appraisal risk) surface
  *before* the offer.
- **Regulators** — the method retrieves and frames public records; it does not
  render professional opinions. The conduct failures behind BC's real-estate
  scandals map cleanly onto where AI tooling helps and where it creates new
  risks. (Details: **Regulatory Landscape** and **Conduct → AI Mapping** tabs.)

## The takeaway

The information-gathering that once required a team of experts is now largely a
matter of method — public sources, queried correctly, read skeptically, cited,
with humans on every decision. The **judgment, representation, and
accountability** those experts provide is not a matter of method, and it was
always the larger share of the work. The empowered buyer doesn't arrive without a
team. They arrive ready to use that team better.

---

*Drafted with AI assistance and stress-tested by adversarial AI reviewers
role-playing skeptical realtors, regulators, and lenders. It will still contain
mistakes — tell us where.*
