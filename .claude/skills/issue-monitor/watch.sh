#!/usr/bin/env bash
# Change-driven issue watcher — meant to be run via the Monitor
# tool (persistent). It polls GitHub quietly and prints ONE line only when an
# actionable change appears, so the agent is woken on changes, not on a clock.
#
# Emits on:
#   - a new open issue that hasn't been scaffolded (no agent:done/processing)
#   - a new file attachment (user-attachments) anywhere in an issue thread
#   - a new human comment (agent's own replies carry MARKER and are ignored)
# Stays silent otherwise. Baseline (first poll) is recorded silently.
#
# Each emitted line is the signal to run `/issue-monitor sweep` (or dispatch the
# property-issue-agent for the named issue).
set -uo pipefail
REPO="${PROPERTY_REPO:-TheFrozenFire/property-diligence}"
POLL="${PROPERTY_POLL:-90}"
MARKER="${PROPERTY_MARKER:-property-agent}"   # agent comments include this
STATE="$(mktemp)"

open_issue_nums() {
  gh issue list --repo "$REPO" --state open --json number --jq '.[].number' 2>/dev/null || true
}

# Print "dedupkey|||human message" records for every current actionable item.
records() {
  local n data
  for n in $(open_issue_nums); do
    data=$(gh issue view "$n" --repo "$REPO" --json title,labels,body,comments 2>/dev/null) || continue
    # unactioned issue (no agent label yet)
    echo "$data" | jq -r --arg n "$n" '
      (.labels|map(.name)) as $l
      | select((($l|index("agent:done"))|not) and (($l|index("agent:processing"))|not))
      | "issue:\($n)|||NEW property issue #\($n) — \(.title)"' 2>/dev/null
    # new file attachments anywhere in the thread
    echo "$data" | jq -r '([.body] + [.comments[].body]) | join("\n")' 2>/dev/null \
      | grep -oE 'https://github.com/user-attachments/(files|assets)/[0-9]+/[^ )">]+' | sort -u \
      | while IFS= read -r u; do [ -n "$u" ] && printf 'attach:%s|||NEW attachment on #%s — %s\n' "$u" "$n" "$u"; done
    # new human comments (skip agent-marked replies)
    echo "$data" | jq -r --arg n "$n" --arg m "$MARKER" '
      .comments[] | select((.body|contains($m))|not)
      | "comment:\(.id)|||NEW comment on #\($n) by \(.author.login): \((.body|gsub("[\n\r]";" "))[0:140])"' 2>/dev/null
  done
}

first=1
echo "issue-watch: armed for $REPO (poll ${POLL}s) — silent until a change"
while true; do
  recs="$(records)"
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    key="${line%%|||*}"; msg="${line#*|||}"
    if ! grep -qxF "$key" "$STATE" 2>/dev/null; then
      printf '%s\n' "$key" >> "$STATE"
      [ "$first" = 0 ] && printf '%s\n' "$msg"
    fi
  done <<< "$recs"
  first=0
  sleep "$POLL"
done
