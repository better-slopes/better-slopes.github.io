#!/usr/bin/env bash
# Fetch every run's OpenSkiMap record by OSM way/relation id, listed from data/ov_breck.json.
# usage: pipeline/fetch_openskimap.sh [workdir=data]   (skips files already present; ~0.25 s between requests)
set -euo pipefail
W="${1:-data}"; mkdir -p "$W/osk/all"
python3 - "$W" <<'PY'
import json, sys
w = sys.argv[1]; d = json.load(open(f'{w}/ov_breck.json')); ids = set()
for r in d['land_use']:
    for s in r['src']:
        if s and s[0] in 'wr': ids.add(('way' if s[0] == 'w' else 'relation') + '/' + s[1:].split('@')[0])
open(f'{w}/osk/all/ids.txt', 'w').write('\n'.join(sorted(ids)) + '\n')
PY
while read -r id; do
  [ -z "$id" ] && continue
  fn="$W/osk/all/${id/\//_}.geojson"
  [ -s "$fn" ] && continue
  code=$(curl -s -m 30 -o "$fn" -w '%{http_code}' "https://api.openskimap.org/features/openstreetmap/${id/\//%2F}.geojson")
  [ "$code" = 200 ] || { rm -f "$fn"; echo "$code $id" >&2; }
  sleep 0.25
done < "$W/osk/all/ids.txt"
