# Traceability matrix - Phase 2 (actual settings)

Objective / risk (SQA plan v1) → metric → tool setting that enforces it → evidence.
Replace every `TODO-link` with the URL of the run, PR, page or screenshot.
This matrix answers Phase 1 feedback F7 ("link each objective and risk to a metric and the tool setting that enforces it"); the change request column shows which CR introduced the setting.

| # | Objective / risk (Phase 1) | Metric and target | Tool setting that enforces it | CR | Evidence |
|---|---|---|---|---|---|
| T-01 | QR-06 Maintainability: coverage ≥ 70 % of main business logic | Coverage on new code ≥ 70 % | SonarQube gate "QR Restaurant Gate": `new_coverage < 70` → ERROR; `sonar.coverage.exclusions` limits the figure to `src/services` + helpers | CR-02 | Gate-blocked PR TODO-link (0 % → FAILED), fixed run TODO-link (100 % → PASSED) |
| T-02 | QR-03 Reliability (no lost / duplicated orders), R-02, R-03 | Reliability rating on new code = A (0 new bugs) | Gate: `new_software_quality_reliability_rating > 1` → ERROR | CR-02 | Gate page TODO-link |
| T-03 | Security objective (all security tests pass), R-05 Unauthorized access | Security rating on new code = A (0 new vulnerabilities) | Gate: `new_software_quality_security_rating > 1` → ERROR | CR-02 | Gate page TODO-link |
| T-04 | R-05 Unauthorized access: OWASP A01:2025 Broken Access Control (CWE-862, CWE-284) | Security hotspots reviewed on new code = 100 % | Gate: `new_security_hotspots_reviewed < 100` → ERROR | CR-03 | Gate page TODO-link |
| T-05 | QR-06 Maintainability, R-09 time limits | Maintainability rating on new code = A; duplicated lines ≤ 3 % | Gate: `new_software_quality_maintainability_rating > 1`, `new_duplicated_lines_density > 3` → ERROR | CR-02 | Gate page TODO-link |
| T-06 | QR-06 Maintainability (coding standards, SQA plan 8.2) | Rule violations in the profile | Quality profile "QR Restaurant PHP": +S138 (max 60), +S104 (max 400), +S1142 (max 4), +S1067 (max 4); −5 WordPress-only rules | CR-07 | Profile page / changelog TODO-link |
| T-07 | Functional suitability, R-03 bill calculation | All unit tests pass | Workflow job `build-test` (PHPUnit), required status check | CR-05 | Green run TODO-link, red run TODO-link |
| T-08 | Supply chain: OWASP A03:2025 Software Supply Chain Failures (CWE-1104) | 0 CRITICAL / HIGH image vulnerabilities with a fix | Job `docker-scan`: Trivy `severity: CRITICAL,HIGH`, `ignore-unfixed`, `exit-code 1`; SARIF in Security tab | CR-03 | Trivy run TODO-link |
| T-09 | Supply chain: vulnerable dependencies, OWASP A03:2025 (CWE-1395) | 0 new dependencies with HIGH vulnerability | Job `dependency-review` (`fail-on-severity: high`); Dependabot weekly for composer, docker, actions | CR-03 | Dependency-review run TODO-link, Dependabot PR TODO-link |
| T-10 | SCM (SQA plan 6.2/6.3): every change reviewed | ≥ 1 approving review, code owner review, no direct push | Branch protection on `main`: PR required, 1 approval, code owners, stale reviews dismissed, admins included | CR-04 | Settings screenshot TODO-link, PR TODO-link |
| T-11 | SCM: meaningful history (SQA plan 6.2) | 100 % of PR titles follow Conventional Commits | Job `commit-convention` (regex), squash merge uses PR title | CR-04 | Failing run TODO-link |
| T-12 | Defect management (SQA plan 9) | Every defect has severity + priority and follows the lifecycle | Issue forms `defect.yml` / `change_request.yml`; labels; Projects board New → Assigned → In Progress → Fixed → Retest → Closed / Rejected | CR-06 | Board TODO-link |
| T-13 | R-08 Database failure / data loss (environment) | Data survives restart; app reports unhealthy DB | Compose named volumes `mysql_data`, `sonar_postgresql`, `sonarqube_*`; `HEALTHCHECK` on `/health.php` | CR-01 | `docker compose ps` screenshot TODO-link |
| T-14 | Release baseline (SQA plan 6.2) | Tagged release with changelog | Tag `v1.1.0`, `CHANGELOG.md` | CR-04 | Release TODO-link |
| T-15 | R-05 / OWASP A05:2025 Injection: SQL injection (CWE-89), XSS (CWE-79) | 0 new vulnerabilities; hotspots reviewed | Profile rules php:S2077 (SQL formatting), security rating A on new code; coding standard: prepared statements + `e()` (PR checklist) | CR-03 | Profile page TODO-link |
| T-16 | R-05 / OWASP A07:2025 Authentication Failures, hard-coded credentials (CWE-798) | 0 secrets in the repository | Profile rules php:S2068, php:S6418; `.env` git-ignored; tokens only as GitHub secrets | CR-03 | Secrets page TODO-link |
| T-17 | Process risk R-10 (new): toolchain failure (runner or SonarQube down) | No change merges unchecked | `sonarqube` job fails when SonarQube is unreachable and stays pending when the runner is offline, so the required check blocks the merge; Compose health checks and `restart: unless-stopped` | CR-01 | Failing run TODO-link |
| T-18 | Process risk R-11 (new): unreviewed dependency updates | Every Dependabot PR passes all checks and one review | Dependabot PRs go through the same branch protection; Dependabot secrets set | CR-03 | Dependabot PR TODO-link |
| T-19 | Process risk R-09 (Phase 1): time limits / single person knowledge | Toolchain recreated in one command | `scripts/sonar-setup.sh`, `setup-labels.sh`, `protect-main.sh` (quality as code) | CR-07 | Script run TODO-link |

OWASP categories follow the [OWASP Top 10:2025](https://owasp.org/Top10/2025/0x00_2025-Introduction/).
