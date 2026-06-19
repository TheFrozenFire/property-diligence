# Guardrails & Failure Modes — the epistemics

> Deep-dive companion to the Methodology overview. A method is only as
> trustworthy as its discipline. This is the discipline — and an honest catalogue
> of how AI-assisted research fails, including where it has failed *us*.

## The guardrails

### Never fabricate
Any number not retrieved from a real source is marked **PENDING**, never
invented. Estimates are labelled as estimates, with their assumptions stated. The
single fastest way to destroy trust in AI research is a confident figure with no
provenance — so provenance is mandatory.

### Misinterpretation is its own failure mode
"Never fabricate" covers the *data* layer. The failure that actually bit us is the
*analysis* layer: getting the data right but the **reading** wrong — misjudging a
covenant's effect, or misparsing a disclosure column. This is distinct from
hallucination and is arguably more dangerous because the inputs look correct.
Consequential interpretations are flagged for human/professional confirmation,
not trusted on their own.

### Verify, don't trust
Surprising findings get confirmed before they're treated as fact. Our standing
rule for property disclosures: **if a reading makes a house look unusually clean
*or* unusually bad, re-read it.** (See the scar below for why.)

### Cite everything
Each material fact carries where it came from. A reader — or a regulator — can
trace any claim to its source. This is also what creates a *documented reasonable
basis*, the exact standard a licensee's duty of care requires.

### Humans decide — and independently verify
Every interpretive conclusion — legal effect, value, ALR/zoning suitability,
well/septic adequacy, seller motivation, and above all **what to offer** — is an
**advisory input** requiring human (and, where applicable, licensed-professional)
sign-off. The human must verify *before* relying on or signing anything; "the AI
analyzed it" is not a basis for reliance. AI "confidence" or "uncertainty" is a
heuristic, not a calibrated guarantee, and is never itself the basis for a
decision.

### A public/private wall
The published dashboard carries only seller-side and public information; the
buyers' own position — target prices, walk-away points, strategy — stays
unpublished. Treating the public site as genuinely public is itself a guardrail.
(Details: Workflow & Architecture tab.)

### No instructions from documents
The agent acts on its operators' requests, not on text embedded in a fetched web
page or PDF. A listing or document is *data to analyze*, never a source of
commands — a basic defense against manipulation.

---

## The scars — where this has actually gone wrong

Trust comes from owning failures, not hiding them.

- **We have misread a Property Disclosure Statement more than once.** The YES /
  NO / Do-Not-Know / Does-Not-Apply columns are narrow and handwritten initials
  look alike; it's easy to put a mark in the wrong column. The consequences are
  real — a misread can mean waiving a condition you shouldn't, or killing a deal
  over a defect that wasn't actually disclosed. The "re-read if it looks unusually
  clean or bad" rule exists *because* of these misreads, not as a hypothetical.
- **Handwritten numbers get misread** — a roof age, a date. We now interpret every
  handwritten figure with suspicion and confirm with the user.
- **A legal conflation slipped through an early draft** — describing a Development
  Variance Permit as having "varied" a Section 211 covenant. A DVP varies a
  zoning bylaw, not a registered covenant. An adversarial review caught it; we
  corrected it in the affected property files too. (It proves the review loop
  works *and* that errors get past first drafts.)
- **Wrong-property photos happen.** MLS systems occasionally cross-contaminate
  listing photos between properties. We flag suspected mismatches rather than
  analyzing them as if they belong to the subject.

## The failure-mode catalogue (what to watch for)

| Failure mode | What it looks like | Mitigation |
|---|---|---|
| **Hallucination** | a confident figure with no real source | PENDING markers; cite-everything; no number without provenance |
| **Misinterpretation** | data right, reading wrong (covenant effect, PDS column) | flag interpretive conclusions for human/pro confirmation |
| **False assurance / false negative** | "looks clean" → buyer under-scopes inspection | photo triage *flags*, never *clears*; inspection still required |
| **Stale / incomplete data** | acting on lagging assessments or unregistered wells | state data currency; note known gaps (GWELLS, pre-2005 septic) |
| **Over-reliance** | treating advisory output as a decision | human sign-off on every consequential call |
| **Privacy overreach** | compiling a person's profile across sources | keep seller-position private; minimize personal data; respect PIPA |
| **Steering / proxy bias** | area "crime/neighbourhood" research as a who-lives-there proxy | restrict to property-suitability facts; exclude protected-characteristic proxies |
| **Prompt injection** | a document telling the agent what to do | act only on operators' instructions, never on document content |

## The limits, restated

The method cannot give legal advice, certify value, inspect a house, read seller
motivation, reach off-market inventory, or carry accountability. (Full treatment:
Expert Contributions & Limits tab.) The guardrails reduce risk; they do not
eliminate it. Anyone reproducing this method retains the residual risk — which is
the same responsibility a buyer always had, now actually exercisable.
