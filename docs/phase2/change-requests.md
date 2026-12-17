# Change requests from the Phase 1 feedback (Group 2)

The brief (3.3) says: every Phase 1 feedback point that affects the toolchain is opened as a change request
**before** it is implemented. Open one issue per row with the **Change request (CR)** form, in this order,
*before* you push the toolchain branch. Write the text in your own words; the rows say what each CR must cover.

| CR | Feedback | Requested change | Configuration items | Acceptance criteria |
|---|---|---|---|---|
| CR-01 | F1: computing environment "to be determined"; no CIs; no set-up A/B | Name the stack and images; choose set-up A and justify it; run SonarQube + PostgreSQL in Compose | `docker-compose.yml`, `.env.example`, `sonar-project.properties`, README | `docker compose --profile quality up` → all services healthy; README lists stack and CIs |
| CR-02 | F2: objectives not measurable; no tool metrics | Turn each objective into a quality-gate condition on new code | `scripts/sonar-setup.sh` (gate) | Gate has 6 conditions; a PR with 0 % coverage is blocked |
| CR-03 | F3: no OWASP/CWE, no process risks, mitigations not linked to design | Map security risks to OWASP Top 10:2025/CWE and enforce them with tools; add process risks R-10, R-11 | `quality.yml` (Trivy, dependency-review), `dependabot.yml`, profile rules | Trivy fails on CRITICAL/HIGH; matrix rows T-04, T-08, T-09, T-15–T-18 |
| CR-04 | F4: SCM plan missing semver, baselines, tags, CODEOWNERS, CR→merge flow, status accounting, audits | Implement change control in GitHub | `CODEOWNERS`, `protect-main.sh`, PR and issue templates, `CHANGELOG.md`, commit-convention job | main protected; tag `v1.1.0` with changelog; PR template has the audit questions |
| CR-05 | F5: no entry/exit criteria, coverage target, Docker test environment | Put review entry/exit criteria in the PR template; enforce coverage ≥ 70 %; run tests in CI | `pull_request_template.md`, `quality.yml`, gate | Every PR shows the checklist; build-test runs on each PR |
| CR-06 | F6: no scales, lifecycle, response targets, verifier, SonarQube→issue flow | Labels with response targets, defect form with verifier, board with the lifecycle, `source: sonarqube` label | `defect.yml`, `setup-labels.sh`, Projects board | Two SonarQube findings opened as BUG issues and moved through the board |
| CR-07 | F7: toolchain not designed; matrix empty | Build the pipeline, profile, Docker image and matrix | `quality.yml`, `Dockerfile`, `docker/apache-vhost.conf`, `traceability-matrix.md`; remove `azure-pipelines.yml` | Pipeline green on main; matrix filled with evidence links |

F8 (feedback plan and AI-use log) is about the documents, not the toolchain: it is answered in the
implementation note (AI-use log with what was checked, changed or rejected).
