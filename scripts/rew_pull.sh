#!/usr/bin/env bash
# rew_pull.sh — pull REW.ca listing data WITHOUT a browser.
#
# REW's GraphQL (/graphql/rew-portal) works anonymously: it only needs the
# `session` cookie + CSRF token that the rew.ca homepage hands to anyone. This
# script bootstraps both with curl, then resolves slugs, pulls GraphQL data, and
# downloads photos. No cookies/CSRF from the user required — UNLESS Cloudflare
# starts challenging curl, in which case harvest them from a logged-in browser
# tab and pass via env:  REW_CSRF=... REW_COOKIEJAR=/path/to/cookies.txt
#
# Gotchas baked in (learned 2026-06-09):
#  - listingId is a GraphQL `ID` → MUST be quoted in the query (bare int 502s/hangs).
#  - REW slug = <num>-<dir>-<street>-<city>-bc  (direction AFTER the number,
#    e.g. 123-nw-44-avenue-<city>-bc) — discover via the area search pages.
#  - assessmentHistory / salesHistory 502 intermittently; each query runs
#    separately so one failure doesn't lose the rest. Fall back to BC Assessment.
#  - photos are all `00_<hash>.jpg`; gallery order = document order; ?width=3000.
#
# Usage:
#   scripts/rew_pull.sh resolve <needle> [area]        # find slug(s); needle e.g. 123
#   scripts/rew_pull.sh listing <slug>                 # -> JSON {slug,listingId,creaId,photos[]}
#   scripts/rew_pull.sh data <listingId>               # -> rew-data.json (stdout)
#   scripts/rew_pull.sh photos <creaId> <dir> <slug>   # download all photos -> dir/NN.jpg
#   scripts/rew_pull.sh property <slug> <propdir>      # full: writes propdir/rew-data.json + photos/
#
# Examples:
#   scripts/rew_pull.sh resolve 123
#   scripts/rew_pull.sh property 123-nw-44-avenue-<city>-bc docs/properties/123-44-ave-nw
#
# Set AREA_DEFAULT below (or pass [area] to `resolve`) to your REW area slug,
# e.g. the slug in https://www.rew.ca/properties/areas/<area>-bc
set -euo pipefail

UA='Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'
BASE='https://www.rew.ca'
AREA_DEFAULT="${REW_AREA:-your-city-bc}"
CJ="${REW_COOKIEJAR:-$(mktemp /tmp/rew_cj.XXXXXX)}"
CSRF="${REW_CSRF:-}"

log(){ echo "[rew_pull] $*" >&2; }

bootstrap(){
  # Get session cookie (jar) + CSRF token from the homepage, unless provided via env.
  if [[ -n "$CSRF" && -s "$CJ" ]]; then return; fi
  local html; html=$(mktemp)
  local code; code=$(curl -s -c "$CJ" -o "$html" -w '%{http_code}' --max-time 30 -A "$UA" "$BASE/")
  if [[ "$code" != "200" ]]; then log "homepage HTTP $code (expected 200)"; fi
  if grep -qiE 'just a moment|cf-challenge|attention required' "$html"; then
    log "Cloudflare challenge on homepage — harvest cookies+CSRF from a browser and re-run with REW_CSRF=... REW_COOKIEJAR=..."; rm -f "$html"; exit 3
  fi
  CSRF=$(grep -oP 'name="csrf-token"\s+content="\K[^"]+' "$html" | head -1)
  rm -f "$html"
  [[ -n "$CSRF" ]] || { log "could not scrape CSRF token"; exit 3; }
  export CSRF CJ   # so command-substitution subshells reuse instead of re-bootstrapping
  log "bootstrapped (csrf ${#CSRF} chars, jar $CJ)"
}

gql(){ # $1 = query string; echoes "HTTPSTATUS|body"
  bootstrap
  curl -s --max-time 45 -b "$CJ" -A "$UA" -w '\n%{http_code}' \
    -H 'content-type: application/json' -H "origin: $BASE" -H "referer: $BASE/" \
    -H "x-csrf-token: $CSRF" --data-raw "{\"query\":\"$1\"}" \
    "$BASE/graphql/rew-portal"
}
gql_data(){ # $1 = query; prints body if 200 else "" and logs status
  local out body status
  out=$(gql "$1"); status=$(echo "$out" | tail -1); body=$(echo "$out" | sed '$d')
  if [[ "$status" == "200" ]]; then echo "$body"; else log "query status $status: ${1:0:40}..."; echo ""; fi
}

cmd_resolve(){
  local needle="$1" area="${2:-$AREA_DEFAULT}" pg url html hit
  bootstrap
  for pg in $(seq 1 15); do
    url="$BASE/properties/areas/$area"; [[ $pg -gt 1 ]] && url="$url/page/$pg"
    html=$(curl -s --max-time 25 -b "$CJ" -A "$UA" "$url")
    hit=$(echo "$html" | grep -oiE "/properties/[a-z0-9-]*${needle}[a-z0-9-]*-${area}" | sort -u || true)
    if [[ -n "$hit" ]]; then echo "$hit"; return 0; fi
  done
  log "no slug found for needle '$needle' in $area (first 15 pages)"; return 1
}

listing_meta(){ # $1 = slug ; prints JSON via python
  bootstrap
  local slug="$1" html
  html=$(curl -s --max-time 30 -b "$CJ" -A "$UA" "$BASE/properties/$slug")
  echo "$html" | LISTING_SLUG="$slug" python3 -c '
import sys,re,os,json
h=sys.stdin.read()
lid=None
for rx in (r"data-listing-id=[\"\x27](\d{5,})", r"listingId[\"\x27\s:=]+(\d{5,})"):
    m=re.search(rx,h)
    if m: lid=m.group(1); break
urls=[]; seen=set()
for m in re.finditer(r"assets-listings\.rew\.ca/listing/crea_ddf/(\d+)/([0-9]+_[a-f0-9]+\.jpg)",h):
    u=m.group(0)
    if u not in seen: seen.add(u); urls.append(u)
crea=re.search(r"crea_ddf/(\d+)/",urls[0]).group(1) if urls else None
print(json.dumps({"slug":os.environ["LISTING_SLUG"],"listingId":lid,"creaId":crea,
  "photoCount":len(urls),"photos":[u.split("/")[-1] for u in urls]}))
'
}

cmd_listing(){ listing_meta "$1"; }

cmd_data(){ # $1 = listingId
  local lid="$1"
  bootstrap   # once, in the parent shell; subshells below inherit CSRF+CJ
  local assess sales schools sold activity
  assess=$(gql_data "{ assessmentHistory(listingId:\\\"$lid\\\"){ value valuePercentChange landValue buildingValue valuationDate } }")
  sales=$(gql_data  "{ salesHistory(listingId:\\\"$lid\\\"){ value valuePercentChange valuationDate } }")
  schools=$(gql_data "{ nearbySchools(listingId:\\\"$lid\\\"){ name category grade address } }")
  sold=$(gql_data   "{ nearbySoldListings(listingId:\\\"$lid\\\"){ sid address listPrice numBedrooms numBathrooms totalFloorArea propertyTypeLabel path soldDate } }")
  activity=$(gql_data "{ listingActivity(listingId:\\\"$lid\\\"){ countListings countRecentListings priceAverage priceMedian } }")
  LID="$lid" A="$assess" S="$sales" SC="$schools" SO="$sold" AC="$activity" \
  TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)" python3 -c '
import os,json
def d(x):
    try: return json.loads(x)["data"]
    except Exception: return None
out={"_note":"Pulled via scripts/rew_pull.sh (anonymous REW GraphQL). assessment/sales can 502 or be land-only; BC Assessment + LTSA title are authoritative.",
 "generatedAt":os.environ["TS"], "rewListingId":os.environ["LID"]}
for k,env in (("assessmentHistory","A"),("salesHistory","S"),("nearbySchools","SC"),
              ("nearbySoldListings","SO"),("listingActivity","AC")):
    dd=d(os.environ[env]); out[k]= (dd.get(k) if isinstance(dd,dict) else None)
print(json.dumps(out,indent=2))
'
}

cmd_photos(){ # $1 creaId  $2 dir  $3 slug
  local crea="$1" dir="$2" slug="$3" meta files i num f
  mkdir -p "$dir"
  meta=$(listing_meta "$slug")
  files=$(echo "$meta" | python3 -c 'import sys,json;print("\n".join(json.load(sys.stdin)["photos"]))')
  i=0
  while IFS= read -r f; do
    [[ -z "$f" ]] && continue
    i=$((i+1)); num=$(printf "%02d" $i)
    curl -s -o "$dir/${num}.jpg" "https://assets-listings.rew.ca/listing/crea_ddf/$crea/${f}?width=3000" &
    [[ $((i % 15)) -eq 0 ]] && wait
  done <<< "$files"
  wait
  log "downloaded $i photos -> $dir"
}

cmd_property(){ # $1 slug  $2 propdir
  local slug="$1" propdir="$2" meta lid crea
  meta=$(listing_meta "$slug")
  echo "$meta" >&2
  lid=$(echo "$meta" | python3 -c 'import sys,json;print(json.load(sys.stdin)["listingId"] or "")')
  crea=$(echo "$meta" | python3 -c 'import sys,json;print(json.load(sys.stdin)["creaId"] or "")')
  [[ -n "$lid" ]] || { log "no listingId for $slug"; exit 2; }
  mkdir -p "$propdir"
  cmd_data "$lid" > "$propdir/rew-data.json"
  log "wrote $propdir/rew-data.json"
  [[ -n "$crea" ]] && cmd_photos "$crea" "$propdir/photos" "$slug"
}

sub="${1:-}"; shift || true
case "$sub" in
  resolve)  cmd_resolve "$@";;
  listing)  cmd_listing "$@";;
  data)     cmd_data "$@";;
  photos)   cmd_photos "$@";;
  property) cmd_property "$@";;
  *) sed -n '2,40p' "$0"; exit 1;;
esac
