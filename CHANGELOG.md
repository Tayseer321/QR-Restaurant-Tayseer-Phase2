# Changelog

All notable changes to this repository. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
versions follow [Semantic Versioning](https://semver.org/). Each entry links its change request (CR) or defect (BUG).

## [Unreleased]

## [1.1.0] - YYYY-MM-DD

Phase 2 (SQA course 603490): quality toolchain of the SQA plan, implemented in my personal repository.
Each change implements a change request opened from the Phase 1 feedback (F1-F8, Group 2).

### Added
- GitHub Actions quality pipeline `.github/workflows/quality.yml`: build, PHPUnit with coverage,
  SonarQube analysis with quality gate, Docker build with Trivy scan, dependency review and
  Conventional Commits check (CR-07, F7, #7)
- SonarQube Community Build and PostgreSQL in Docker Compose (profile `quality`) with persistent volumes; set-up A chosen (CR-01, F1, #1)
- `scripts/sonar-setup.sh`: custom quality profile "QR Restaurant PHP", quality gate "QR Restaurant Gate"
  and new-code definition created from code; every objective is now a gate condition (CR-02, F2, #2)
- Branch protection script, CODEOWNERS, pull-request template, defect and change-request issue forms,
  changelog and release tags (CR-04, F4, #4)
- Severity and priority labels with response targets, defect form with verifier, defect board (CR-06, F6, #6)
- Review entry and exit criteria in the PR template; coverage target enforced in CI (CR-05, F5, #5)
- Dependabot, dependency review and Trivy gate on CRITICAL/HIGH for OWASP A03:2025 Software Supply Chain Failures (CR-03, F3, #3)
- Docker `HEALTHCHECK` on `/health.php` (CR-01, F1, #1)
- `BillCalculator` service and unit tests (risk R-03); used to verify the coverage condition of the gate (#?)

### Changed
- Dockerfile rewritten: a `check` stage lints all PHP files; the `runtime` stage copies only `public/`, `src/`,
  `includes/` and `config/`, uses its own Apache site file `docker/apache-vhost.conf`, and installs only `pdo_mysql` (CR-07, F7, #7)
- Docker build now fails if the Debian package lists cannot be downloaded, so the security upgrade
  is never skipped silently (BUG-01, #?)

### Removed
- `azure-pipelines.yml`: CI moved to GitHub Actions as designed in the SQA plan; the Azure
  deployment belongs to the original repository and its secrets are not available here (CR-07, F7, #7)

## [1.0.0]

Baseline copied from the group repository (Phase 1 baseline).
