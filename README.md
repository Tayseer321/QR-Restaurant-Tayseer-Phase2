# QR Restaurant / Café Ordering System – Phase 2 quality toolchain (Tayseer Albadareen, 202220111)

A web-based ordering system for restaurants and cafés. A customer scans the QR code on a table, views the menu,
places an order, and follows the order status and the estimated waiting time on the phone.

This is my **personal Phase 2 repository** for course **603490 Software Quality Management & Process Improvement**,
University of Petra, Group 2 (Osama Saleh, Ubay Barakat, Abdallah Alshami, Tayseer Albadareen).
It is a copy of the group project at its baseline (tag `v1.0.0`). In Phase 2 I implemented the quality toolchain
of our SQA plan here: change control, Docker environment, SonarQube, CI quality pipeline and defect board.
The group merges the members' toolchains in Phase 3.

## Application features in this baseline

| Story | What it does | Pages |
|---|---|---|
| US-01 View Menu | Menu by category for the customer's table; staff can print table QR codes | `public/index.php`, `public/qr-codes.php` |
| US-02 Place Order | Cart and order placement | `public/cart.php`, `public/place-order.php` |
| US-04 Track Order Status | Order status that refreshes automatically | `public/order-status.php`, `public/api/order-status.php` |
| US-06 Estimate Waiting Time | Estimated waiting time of the order | `public/order-status.php`, `public/api/order-status.php` |

US-03 kitchen, US-05 split bill and US-07 sales reports are placeholders (`public/kitchen.php`, `public/bill.php`,
`public/reports.php`). `src/services/BillCalculator.php` (bill totals, risk R-03) was added in Phase 2 to verify the quality gate.

## Tech stack

- PHP 8.2 with PDO, MySQL 8, Bootstrap 5 and vanilla JavaScript
- Docker and Docker Compose
- PHPUnit 11 with pcov coverage
- GitHub Actions, SonarQube Community Build (self-hosted, set-up A), Trivy, Dependabot
- GitHub Issues and GitHub Projects for defects and change requests

## Run locally

1. Install Docker Desktop (at least 4 GB free memory for SonarQube).
2. Copy `.env.example` to `.env` and set your own passwords. Never commit `.env`.
3. Start the application only:
   ```
   docker compose up -d --build
   ```
   or the application **and** SonarQube with its PostgreSQL database:
   ```
   docker compose --profile quality up -d --build
   ```
4. Open:
   - App: http://localhost:8080 (open a table with `index.php?table=<token>`, demo tokens in `database/schema.sql`)
   - phpMyAdmin: http://localhost:8081
   - SonarQube: http://localhost:9000
5. Stop: `docker compose --profile quality down`.
   **Warning:** `down -v` also deletes the database and SonarQube volumes.

## Tests

```
composer install
php -d pcov.directory=. vendor/bin/phpunit --coverage-clover coverage.xml
```

Unit tests cover `src/services` and `includes/functions.php`. Current result: [number] tests, [x] % coverage (update from your last run).

## Quality toolchain

| Part | Where | What it enforces |
|---|---|---|
| CI quality pipeline | `.github/workflows/quality.yml` | build-test → sonarqube (quality gate) and docker-scan (Trivy); on PRs also dependency-review and commit-convention. Any red check blocks the merge. |
| Quality gate "QR Restaurant Gate" | `scripts/sonar-setup.sh` | On new code: reliability, security and maintainability rating A; coverage ≥ 70 %; duplications ≤ 3 %; security hotspots reviewed 100 % |
| Quality profile "QR Restaurant PHP" | `scripts/sonar-setup.sh` | Built-in default + size/complexity rules; WordPress-only rules removed |
| Change control | `scripts/protect-main.sh`, `.github/CODEOWNERS` | Protected `main`: PR + 1 approving review by a group member, code-owner review, 5 required checks, no force push |
| Commit convention | PR title check | Conventional Commits (`feat:`, `fix:`, `docs:`, `ci:` …) |
| Defects and change requests | `.github/ISSUE_TEMPLATE/`, `scripts/setup-labels.sh`, Projects board | Severity and priority labels; lifecycle New → Assigned → In Progress → Fixed → Retest → Closed / Rejected |
| Supply chain | `.github/dependabot.yml`, Trivy, `.trivyignore` | Weekly updates; build fails on CRITICAL/HIGH image findings with a fix |

The traceability matrix (objective / risk → metric → tool setting → evidence) is in
[docs/phase2/traceability-matrix.md](docs/phase2/traceability-matrix.md).

## Releases

See [CHANGELOG.md](CHANGELOG.md). Versions follow Semantic Versioning: `v1.0.0` = group baseline, `v1.1.0` = Phase 2 toolchain.

## Earlier documentation (from the baseline)

`docs/INTEGRATION.md`, `docs/load-test.md`, `docs/security-findings.md` and `docs/dora-metrics.md` come from the
group baseline. `docs/deployment.md` describes the original Azure deployment, which is not used in this repository.
