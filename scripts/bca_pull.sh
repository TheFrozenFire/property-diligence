#!/usr/bin/env bash
# bca_pull.sh — pull BC Assessment property data WITHOUT a browser.
#
# bcassessment.ca works anonymously over curl, like REW: GET the homepage once to
# obtain a session cookie, then call the AJAX endpoints. No user-supplied cookies
# needed — unless a WAF starts challenging curl, in which case harvest a cookie jar
# from a browser tab and pass  BCA_COOKIEJAR=/path/to/cookies.txt.
#
# Flow (learned 2026-06-09):
#  1. GET /  with a cookie jar  -> sets the session cookie.
#  2. GET /Property/Search/GetByAddress/?addr=<urlenc>  (header X-Requested-With)
#       -> [{"label":"123 MAIN ST CITYNAME","value":"<base64 OID>","gid":null}, ...]
#       Address format that works: strip ordinals + abbreviate, e.g. "123 main st",
#       "45 9 ave"  (no city, no direction needed). Multiple towns may match —
#       filter by city (set DEFAULT_CITY below, or pass [cityfilter]).
#  3. POST /Property/PropertyInformation  body "oid=<urlencoded OID>"  (the value
#       from step 2 already includes '==' padding; URL-encode it), Referer
#       /Property/Info/<OID>  -> an HTML fragment with everything.
#  4. Parse the embedded JS arrays  y10value / y10proppct / y10jurpct  (10-yr
#       history, oldest->newest) and the labelled fields. Current land/building/
#       total appear as the first $ figures.
#
# Usage:
#   scripts/bca_pull.sh resolve "<addr>" [cityfilter]     # list label|OID matches
#   scripts/bca_pull.sh info <OID> [outfile.html]         # raw PropertyInformation HTML
#   scripts/bca_pull.sh parse <htmlfile>                  # -> summary JSON
#   scripts/bca_pull.sh property "<addr>" <propdir> [cityfilter]
#                                  # full: writes propdir/bca-propertyinfo.html
#                                  #       + propdir/bca-summary.json
# Examples:
#   scripts/bca_pull.sh resolve "123 main st"
#   scripts/bca_pull.sh property "123 main st" docs/properties/123-main-st
set -euo pipefail

UA='Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/146.0.0.0 Safari/537.36'
BASE='https://www.bcassessment.ca'
CJ="${BCA_COOKIEJAR:-$(mktemp /tmp/bca_cj.XXXXXX)}"
DEFAULT_CITY="${BCA_CITY:-}"   # set to your town (e.g. 'SALMON ARM') to disambiguate multi-town matches

log(){ echo "[bca_pull] $*" >&2; }
urlenc(){ python3 -c 'import sys,urllib.parse as u;print(u.quote(sys.argv[1],safe=""))' "$1"; }

bootstrap(){
  [[ -s "$CJ" ]] && grep -q . "$CJ" 2>/dev/null && return
  local html code; html=$(mktemp)
  code=$(curl -s -c "$CJ" -o "$html" -w '%{http_code}' --max-time 30 -A "$UA" "$BASE/")
  if grep -qiE 'just a moment|incapsula|imperva|access denied|cf-challenge' "$html"; then
    log "WAF challenge on homepage — harvest a browser cookie jar and re-run with BCA_COOKIEJAR=..."; rm -f "$html"; exit 3
  fi
  rm -f "$html"
  [[ "$code" == "200" ]] || log "homepage HTTP $code (continuing)"
  export CJ
  log "bootstrapped (jar $CJ)"
}

get_by_address(){ # $1 addr -> JSON array
  bootstrap
  curl -s --max-time 25 -b "$CJ" -A "$UA" -H 'X-Requested-With: XMLHttpRequest' \
    -H "Referer: $BASE/" "$BASE/Property/Search/GetByAddress/?addr=$(urlenc "$1")&_=1"
}

cmd_resolve(){ # $1 addr  [$2 cityfilter]
  local city="${2:-}"
  get_by_address "$1" | CITY="$city" python3 -c '
import sys,json,os
city=os.environ.get("CITY","").upper()
try: arr=json.load(sys.stdin)
except Exception: print("(no/invalid response)",file=sys.stderr); sys.exit(1)
for o in arr:
    lbl=o.get("label","");
    if city and city not in lbl.upper(): continue
    print(o.get("value",""),"|",lbl)
'
}

cmd_info(){ # $1 OID  [$2 outfile]
  bootstrap
  local oid="$1" out="${2:-/dev/stdout}"
  curl -s --max-time 30 -b "$CJ" -A "$UA" \
    -H 'Content-Type: application/x-www-form-urlencoded; charset=UTF-8' \
    -H 'X-Requested-With: XMLHttpRequest' \
    -H "Referer: $BASE/Property/Info/$oid" \
    --data-raw "oid=$(urlenc "$oid")" \
    "$BASE/Property/PropertyInformation" -o "$out"
}

cmd_parse(){ # $1 htmlfile
  python3 - "$1" <<'PY'
import re,sys,json
h=open(sys.argv[1],encoding='utf-8',errors='ignore').read()
def arr(name):
    m=re.search(name+r"\s*=\s*\[([^\]]*)\]",h)
    if not m or not m.group(1).strip(): return None
    out=[]
    for x in m.group(1).split(','):
        x=x.strip(); out.append(None if x in('null','') else int(float(x)))
    return out
txt=re.sub(r'<[^>]+>',' ',h); txt=re.sub(r'\s+',' ',txt).strip()
labels=['Year built','Description','Bedrooms','Baths','Carport','Garage','Land size',
        'First floor area','Second floor area','Basement finish','Legal description','PID']
keys='|'.join(re.escape(l) for l in labels)+'|Sales history|$'
fields={}
for lab in labels:
    m=re.search(re.escape(lab)+r'\s*:?\s*(.*?)(?:'+keys+')',txt)
    if m:
        v=m.group(1).strip()[:90]
        if v: fields[lab]=v
dollars=re.findall(r'\$[0-9,]+',txt)[:6]   # total, land, bldg, prior-total, prior-land, prior-bldg
y10=arr('y10value')
out={
 'assessed_current': y10[-1] if y10 else None,
 'assessed_prior':   y10[-2] if y10 and len(y10)>1 else None,
 'current_total_land_building': dollars[:3],
 'prior_total_land_building': dollars[3:6],
 'y10value': y10,
 'y10proppct': arr('y10proppct'),
 'y10jurpct': arr('y10jurpct'),
 'fields': fields,
}
print(json.dumps(out,indent=2))
PY
}

cmd_property(){ # $1 addr  $2 propdir  [$3 cityfilter]
  local addr="$1" propdir="$2" city="${3:-$DEFAULT_CITY}" oid
  mkdir -p "$propdir"
  oid=$(cmd_resolve "$addr" "$city" | head -1 | sed 's/ |.*//' | tr -d ' ')
  [[ -n "$oid" ]] || { log "no '$city' match for address '$addr' (try: bca_pull.sh resolve \"$addr\")"; exit 2; }
  log "OID $oid"
  cmd_info "$oid" "$propdir/bca-propertyinfo.html"
  cmd_parse "$propdir/bca-propertyinfo.html" | tee "$propdir/bca-summary.json"
  log "wrote $propdir/bca-propertyinfo.html + bca-summary.json"
}

sub="${1:-}"; shift || true
case "$sub" in
  resolve)  cmd_resolve "$@";;
  info)     cmd_info "$@";;
  parse)    cmd_parse "$@";;
  property) cmd_property "$@";;
  *) sed -n '2,40p' "$0"; exit 1;;
esac
