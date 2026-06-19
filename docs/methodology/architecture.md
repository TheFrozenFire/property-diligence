# Workflow & Architecture — how the system actually runs

> Deep-dive companion to the Methodology overview. The mechanics: intake, the
> agent, reusable skills, change-driven monitoring, the published vs. private
> split, and the self-review loop. The point isn't the specific tools — it's that
> a repeatable, auditable research pipeline can be assembled by a layperson.

## The pieces

- **A version-controlled repository** — the single source of truth, one folder
  per candidate property. Everything is a plain-text file with a full history, so
  any claim can be traced to when and why it was written.
- **A published dashboard** — a static website (GitHub Pages) that renders the
  markdown as phone-friendly tabs for the household and the realtor.
- **An AI agent** — given a written operating procedure (not a one-off prompt),
  it turns an address into a structured dossier.
- **An intake queue** — GitHub Issues. Drop an address or a PDF; each issue
  becomes a living, per-property thread.

## The end-to-end flow

1. **Intake — "drop an address."** A collaborator opens an issue titled with an
   address. Documents (listing, PDS, title) can be dragged straight into the
   issue or a later comment.
2. **Authorization.** The agent acts only on issues from collaborators with
   write access — an explicit gate before any work happens.
3. **No-login first pass (minutes).** From public sources only: listing summary;
   parcel + point-in-polygon ALR check; any GWELLS well record; a criteria match
   against the household's priorities; and a **research checklist** listing what
   still needs authenticated access. This fast pass is the *shallow* pass.
4. **Document ingestion.** Attached PDFs are pulled into the property's document
   folder and filed by the publish boundary — public records published,
   buyer-side material kept private.
5. **Human-in-the-loop for gated data.** The human performs the logged-in or paid
   step (BC Assessment, OneHome, an LTSA title, a septic search); the agent does
   the reading. *The human supplies access and judgment; the agent supplies
   tireless synthesis.*
6. **Deep analyses accumulate** as separate documents: full details, an
   era-specific viewing checklist, photo triage, well/aquifer notes, land-use
   analysis, a financing model, a seller-position read.

## The agent is a documented procedure, not a prompt

The agent follows a version-controlled operating procedure with explicit steps
(authorize → research → ingest → publish → report) and guardrails. Because the
procedure is a file, it can be reviewed, corrected, and diffed over time — the
behaviour is auditable rather than ad-hoc. It commits its work directly to the
site and comments a summary back on the issue thread.

## Reusable "skills"

Discrete capabilities are packaged so they run consistently every time:
- **Scaffold a new property** — the no-auth research + folder creation pass.
- **Analyze a seller's financial position** — historical-rate modelling
  (with the posted-vs-contract caveat baked in).
- **Watch the issue queue** — the monitor (below).

Packaging them as named skills means the same checklist runs on property #1 and
property #20 — consistency is itself a guardrail.

## Change-driven monitoring (not polling)

Rather than waking on a fixed timer (which burns effort doing nothing), a
lightweight watcher polls the issue queue quietly in the background and only
surfaces an event — waking the agent — when something *actually changes*: a new
property issue, a new document upload, or a new human comment. Cheap when idle,
responsive when needed.

## The publish boundary (public vs. private)

The repository is private, but the published `docs/` tree is on the public web —
and a static host serves *every* file under it, not just what's linked. So the
system enforces a hard split:
- **`docs/` = seller-side and public information** — listings, assessments,
  property condition, disclosure summaries, well/septic, zoning. Fair to publish.
- **`private/` = buyer-side / negotiation** — our target prices, walk-away
  points, strategy, working offers. Committed (so the team sees it) but never
  published.

When a document mixes both (e.g. a seller-position analysis that ends in "open at
$X"), it's split: the factual read stays public, the dollar strategy goes
private. If unsure, it's treated as buyer-side. This boundary is itself a
guardrail — and a direct answer to the privacy/confidentiality concerns a
regulator would raise.

## Adversarial self-review

We routinely turn AI agents *against our own output* — assigning each a distinct
critical perspective (a skeptical veteran realtor, a regulator, a lender, a
fact-checker) to surface candidate weaknesses before a human relies on the work.
This very methodology write-up was revised after exactly that process caught real
errors in an earlier draft. It *surfaces* problems for human review; it does not
*guarantee* it catches them.

## Why version control matters for trust

Because everything is a committed file with history: every fact has a traceable
origin; estimates are visibly labelled and dated; corrections are diffs, not
silent overwrites; and the whole research record is reproducible. "Show your
work" is the default, not an afterthought — which is exactly the property a
regulator or a skeptical professional should want from AI-assisted analysis.
