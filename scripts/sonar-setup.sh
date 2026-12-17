#!/usr/bin/env bash
# sonar-setup.sh - "quality as code": creates the SonarQube project, custom quality profile,
# custom quality gate and new-code definition of the SQA plan through the SonarQube Web API.
# Running it again is safe (existing items are reused, conditions are recreated).
#
# Usage:  SONAR_HOST_URL=http://localhost:9000 SONAR_ADMIN_TOKEN=<admin user token> scripts/sonar-setup.sh
set -euo pipefail

HOST="${SONAR_HOST_URL:-http://localhost:9000}"
TOKEN="${SONAR_ADMIN_TOKEN:?Set SONAR_ADMIN_TOKEN to a user token of an admin}"
PROJECT="$(grep '^sonar.projectKey=' sonar-project.properties | cut -d= -f2)"
PROJECT_NAME="$(grep '^sonar.projectName=' sonar-project.properties | cut -d= -f2-)"
PROFILE="QR Restaurant PHP"
GATE="QR Restaurant Gate"

api() {  # api METHOD path [curl args...]  -> prints the JSON answer, fails on HTTP error
  local method=$1 path=$2; shift 2
  curl -fsS -u "${TOKEN}:" -X "$method" "${HOST}/api/${path}" "$@"
}
json() { python3 -c "import sys,json; d=json.load(sys.stdin); print($1)"; }

echo "1. Project ${PROJECT}"
if ! api GET "projects/search?projects=${PROJECT}" | json "len(d['components'])" | grep -q '^1$'; then
  api POST projects/create --data-urlencode "project=${PROJECT}" --data-urlencode "name=${PROJECT_NAME}" >/dev/null
fi

echo "2. New code definition: previous version (sonar.projectVersion)"
api POST new_code_periods/set -d "project=${PROJECT}" -d "type=PREVIOUS_VERSION" >/dev/null

echo "3. Quality profile '${PROFILE}' (copy of the built-in default PHP profile, e.g. 'Sonar way core')"
PROFILE_KEY=$(api GET "qualityprofiles/search?language=php" |
  json "next((p['key'] for p in d['profiles'] if p['name']=='${PROFILE}'), '')")
if [ -z "$PROFILE_KEY" ]; then
  SONARWAY_KEY=$(api GET "qualityprofiles/search?language=php" |
    json "next(p['key'] for p in d['profiles'] if p['isBuiltIn'] and p['isDefault'])")
  PROFILE_KEY=$(api POST qualityprofiles/copy -d "fromKey=${SONARWAY_KEY}" --data-urlencode "toName=${PROFILE}" | json "d['key']")
fi

activate()   { api POST qualityprofiles/activate_rule -d "key=${PROFILE_KEY}" -d "rule=$1" ${2:+--data-urlencode "params=$2"} >/dev/null && echo "   + $1 $2"; }
deactivate() { api POST qualityprofiles/deactivate_rule -d "key=${PROFILE_KEY}" -d "rule=$1" >/dev/null && echo "   - $1"; }

# Activated (maintainability objective QR-06, risk R-09): keep functions and files small
activate php:S138  "max=60"        # Functions should not have too many lines of code
activate php:S104  "max=400"       # Files should not have too many lines of code
activate php:S1142 "max=4"         # Functions should not contain too many return statements
activate php:S1067 "max=4"         # Expressions should not be too complex
# Deactivated: WordPress-only rules. The app is plain PHP, not WordPress, so these rules can
# never apply; keeping the profile to rules that fit the stack keeps the issue list meaningful.
for rule in php:S6341 php:S6343 php:S6345 php:S6346 php:S6348; do
  deactivate "$rule" || echo "   ($rule not active - nothing to do)"
done

api POST qualityprofiles/add_project -d "language=php" --data-urlencode "qualityProfile=${PROFILE}" -d "project=${PROJECT}" >/dev/null

echo "4. Quality gate '${GATE}'"
if ! api GET qualitygates/list | json "any(g['name']=='${GATE}' for g in d['qualitygates'])" | grep -q True; then
  api POST qualitygates/create --data-urlencode "name=${GATE}" >/dev/null
fi
# Remove old conditions so the gate always matches this file exactly
for id in $(api GET "qualitygates/show?name=$(python3 -c "import urllib.parse;print(urllib.parse.quote('${GATE}'))")" |
            json "' '.join(c['id'] for c in d.get('conditions', []))"); do
  api POST qualitygates/delete_condition -d "id=${id}" >/dev/null
done

condition() {  # metric op error   (tries the MQR metric first, then the standard one)
  local metric=$1 op=$2 error=$3 alt=${4:-}
  if api POST qualitygates/create_condition --data-urlencode "gateName=${GATE}" -d "metric=${metric}" -d "op=${op}" -d "error=${error}" >/dev/null 2>&1; then
    echo "   ${metric} ${op} ${error}"
  elif [ -n "$alt" ]; then
    api POST qualitygates/create_condition --data-urlencode "gateName=${GATE}" -d "metric=${alt}" -d "op=${op}" -d "error=${error}" >/dev/null
    echo "   ${alt} ${op} ${error}"
  else
    echo "   FAILED: ${metric}" >&2; return 1
  fi
}
# Ratings: 1 = A, so "greater than 1" fails on anything worse than A
condition new_software_quality_reliability_rating     GT 1   new_reliability_rating      # QR-03 reliability, R-02/R-03
condition new_software_quality_security_rating        GT 1   new_security_rating         # Security objective, R-05
condition new_software_quality_maintainability_rating GT 1   new_maintainability_rating  # QR-06 maintainability
condition new_coverage                                LT 70                              # QR-06: coverage >= 70%
condition new_duplicated_lines_density                GT 3                               # maintainability: duplication <= 3%
condition new_security_hotspots_reviewed              LT 100                             # R-05: every hotspot reviewed

api POST qualitygates/select --data-urlencode "gateName=${GATE}" -d "projectKey=${PROJECT}" >/dev/null

echo "Done. Open ${HOST}/dashboard?id=${PROJECT}"
