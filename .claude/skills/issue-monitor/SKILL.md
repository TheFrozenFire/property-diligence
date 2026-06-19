---
name: issue-monitor
description: >
  Monitor this repo's GitHub issues and auto-action new ones from authorized
  collaborators by dispatching the property-issue-agent. Use to start, run, or
  stop a session-scoped watcher ("watch the repo for new property issues").
  Modes: `start` sets up recurring polling, `sweep` runs one pass now, `stop`
  cancels it. Each new property issue gets a scaffolded folder, a PR, and a
  summary comment — without you babysitting it.
argument-hint: "start | sweep | stop  (default: sweep)"
arguments: mode
allowed-tools: Bash, Read, Glob, Grep
---

Issue-monitor mode requested: **$ARGUMENTS** (default to `sweep` if empty).

This skill watches this repo for new GitHub issues from authorized
collaborators and dispatches the **property-issue-agent** to action each one.
It is session-scoped: monitoring runs while this Claude session is alive.

## Authorized authors

An author is authorized iff they have write access to the repo. Verify per-issue:
```bash
gh api "repos/{owner}/{repo}/collaborators/<login>/permission" --jq '.permission'
```
Treat `admin`, `maintain`, `write` (and `triage` with push) as authorized.
Do not hardcode a collaborator list — always check the permission via the API
above, so the set of authorized authors stays in sync with the repo's actual
collaborators.

---

## Mode: `sweep` (run one pass now)

This is the core routine. The recurring monitor simply calls it on a schedule.

It handles **both** new issues and new activity (comments / document uploads)
on already-actioned issues.

1. List candidate open issues with timestamps:
   ```bash
   gh issue list --state open --json number,title,author,labels,updatedAt --limit 50
   ```
2. Authorize the author (skip + `needs-review` if not a write-access collaborator).
3. **New issues** (no `agent:done` / `agent:processing` label) → dispatch the
   property-issue-agent to run the full property flow (scaffold + ingest any
   attachments). Example dispatch prompt: *"Process issue #N (title:
   '<title>'). Follow your agent definition: authorize, scaffold via
   new-property, ingest attachments, wire docs/index.html, commit directly to
   master, comment a summary. Leave the issue open."*
4. **Open property threads** (`agent:done`) → issues stay **open** as the
   per-property discussion thread. Check for **new comments since the last
   sweep** (compare comment `createdAt` to the timestamp you carry, or scan for
   attachment links / direction text not yet handled). If a new comment carries
   attachments **or a property-specific direction** (e.g. "pull the well
   record", "re-check price history"), dispatch the agent: *"Process
   issue #N — new comment: <gist>. Handle per your agent definition (ingest
   seller-side → docs/, buyer-side → private/; or do the requested research/edit;
   commit to master; reply on the thread)."*
5. Prefer `run_in_background: true` when several issues need work.
6. Report which issues were dispatched, skipped, or flagged.

The property-issue-agent owns scaffolding, ingestion, commits-to-master, the
thread reply, and label transitions. It never closes the issue. This skill only
discovers and dispatches.

> **Polling vs. event-driven.** A session sweep *polls*. For triggering on issue
> creation / new comments even with no session running, the repo also has a
> GitHub Actions path (`.github/workflows/`). The two are complementary — the
> in-session monitor gives immediate, agentic handling while you work.

---

## Mode: `start` (arm the change-driven watcher)

**Use the `Monitor` tool, not `CronCreate`.** A cron schedule wakes the whole
session every N minutes to almost always do nothing — expensive. The Monitor
runs a background poll script that stays silent and only emits (waking the
agent) when something *actually changes*.

Launch `watch.sh` (in this skill's directory) via the Monitor tool:

```
Monitor(
  description: "Property issues — new property / attachment / comment",
  persistent: true,
  command: "bash .claude/skills/issue-monitor/watch.sh"
)
```

`watch.sh` polls every ~90s and prints one line per NEW actionable event
(new property issue · new attachment · new human comment; agent-marked comments
are ignored). The first poll records the current state silently (baseline).
**When a line arrives, run `sweep` (this skill) — or dispatch the
property-issue-agent directly for the named issue.** Tell the user it's armed
and that it only costs a wake-up on real changes; stop with `/issue-monitor stop`.

Fallbacks if the Monitor tool is unavailable: `CronCreate` with `*/10 * * * *`
firing `/issue-monitor sweep` (polling — pricier), or just run
`/issue-monitor sweep` manually after dropping an address.

---

## Mode: `stop`

Stop the watcher: `TaskStop` the Monitor task (find it via `TaskList`). If a
cron fallback was used instead, delete it with `CronDelete`
(`ToolSearch select:CronList,CronDelete`). Confirm it's stopped.

---

## Notes

- The monitor is **discovery + dispatch only**; correctness of each property
  PR is the property-issue-agent's responsibility.
- Keep the lock labels (`agent:processing` / `agent:done`) authoritative for
  idempotency so overlapping sweeps never double-process an issue.
- Monitoring does not survive ending the session. For machine-off durability,
  the user would use a cloud Routine (`/schedule`) instead — out of scope here.
