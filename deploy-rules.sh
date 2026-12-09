#!/usr/bin/env bash
# Publishes firestore.rules from this repo to the gift-picker-c2564 Firebase project.
set -euo pipefail
P=gift-picker-c2564
T=$(gcloud auth print-access-token)
H=(-H "Authorization: Bearer $T" -H "x-goog-user-project: $P" -H "Content-Type: application/json")
curl -s -H 'Accept: application/vnd.github.raw' https://api.github.com/repos/nsvk2/gift-picker/contents/firestore.rules \
 | python3 -c 'import json,sys;print(json.dumps({"source":{"files":[{"name":"firestore.rules","content":sys.stdin.read()}]}}))' > /tmp/rs.json
R=$(curl -s "${H[@]}" -d @/tmp/rs.json "https://firebaserules.googleapis.com/v1/projects/$P/rulesets" \
 | python3 -c 'import json,sys;d=json.load(sys.stdin);print(d.get("name") or json.dumps(d))')
echo "RULESET: $R"
REL="projects/$P/releases/cloud.firestore"
OUT=$(curl -s -X PATCH "${H[@]}" -d "{\"release\":{\"name\":\"$REL\",\"rulesetName\":\"$R\"}}" "https://firebaserules.googleapis.com/v1/$REL")
if echo "$OUT" | grep -q NOT_FOUND; then
  OUT=$(curl -s "${H[@]}" -d "{\"name\":\"$REL\",\"rulesetName\":\"$R\"}" "https://firebaserules.googleapis.com/v1/projects/$P/releases")
fi
echo "$OUT"
echo; echo RULES_DONE
