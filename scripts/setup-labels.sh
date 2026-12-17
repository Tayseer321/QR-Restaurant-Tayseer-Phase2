#!/usr/bin/env bash
# setup-labels.sh - creates the severity, priority, type and status labels of SQA plan 9.2.
# Needs the GitHub CLI logged in (gh auth login). Usage: scripts/setup-labels.sh owner/repo
set -euo pipefail
REPO="${1:?Usage: scripts/setup-labels.sh owner/repo}"
label() { gh label create "$1" --repo "$REPO" --color "$2" --description "$3" --force; }

label "severity: critical" b60205 "Data loss, security breach or wrong bill - respond 4 h, fix 24 h"
label "severity: high"     d93f0b "Main feature broken, no workaround - respond 24 h, fix 3 days"
label "severity: medium"   fbca04 "Works with a workaround - respond 3 days, fix in sprint"
label "severity: low"      c2e0c6 "Cosmetic or minor - fix when time allows"

label "priority: P1" b60205 "Urgent - fix within 24 h"
label "priority: P2" d93f0b "High - fix within 3 days"
label "priority: P3" fbca04 "Medium - fix within the sprint"
label "priority: P4" c2e0c6 "Low - when time allows"

label "type: defect"         d73a4a "BUG-XX defect report"
label "type: change-request" 0075ca "CR-XX change request"
label "type: dependency"     5319e7 "Dependabot update"
label "source: sonarqube"    1d76db "Found by SonarQube"

label "status: new"      ededed "Reported, not yet assigned"
label "status: rejected" 000000 "Invalid or duplicate, closed with a reason"
