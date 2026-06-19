# private/ — buyer-side, never published

Everything in this directory is **committed to the (private) repo** so your
collaborators can see it — but it is **outside `docs/`, so GitHub Pages never
publishes it** to the public web.

Put your **actual** negotiation position and transaction documents here, never
under `docs/`:

- `offer-log.md` — your offers, counters, the specific target open / walk-up /
  **walk-away** prices you decide on, and your actual negotiation posture
- `due-diligence.md` — subjects tracker (inspection, well/septic tests, title,
  financing, insurance): who, cost, ordered?, result, deadline, status
- working copies of **actual** offers/counters/e-signature packages, and strategy
  notes that reflect your *actual* plan rather than public-record analysis

What does **not** need to live here: analysis anyone could reproduce from public
data — comparable-sales valuations, comp grids, value ranges, $/sqft work,
read of a seller's public price-drop history. That is publicly-derivable and
belongs in `docs/` (e.g. `docs/properties/comparables/`). The line is **your
actual chosen numbers / tactics / paperwork (private)** vs. **publicly-derivable
analysis (public)**.

Structure mirrors the public side: `private/<slug>/…` matches
`docs/properties/<slug>/…`.

**Boundary rule:** seller-side, public, and publicly-derivable analysis → `docs/`
(published). Your actual negotiation numbers, tactics, and transaction documents →
`private/` (not published). When a document mixes both, split it: the
publicly-derivable analysis stays in `docs/`, the specific dollar targets you
choose come here. If genuinely unsure whether something reveals a non-public
number or tactic, keep it private or ask. See `.claude/CLAUDE.md` § Publish
boundary.
