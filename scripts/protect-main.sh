#!/usr/bin/env bash
# protect-main.sh - branch protection of main as designed in SQA plan 6.2/6.3.
# Needs the GitHub CLI logged in as the repository owner. Usage: scripts/protect-main.sh owner/repo
# Run it after the quality workflow has run once, so GitHub knows the check names.
set -euo pipefail
REPO="${1:?Usage: scripts/protect-main.sh owner/repo}"

gh api -X PUT "repos/${REPO}/branches/main/protection" --input - <<'JSON'
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["build-test", "sonarqube", "docker-scan", "dependency-review", "commit-convention"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "require_code_owner_reviews": true,
    "dismiss_stale_reviews": true
  },
  "restrictions": null,
  "required_linear_history": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
JSON
echo "main is protected in ${REPO}"
