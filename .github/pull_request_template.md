## What and why

<!-- One or two sentences. PR title must follow Conventional Commits, e.g. "fix(cart): reject negative quantity" -->

Closes #<!-- issue number (CR-XX change request or BUG-XX defect) -->

## Type of change

- [ ] feat: new feature
- [ ] fix: defect fix (link the BUG issue)
- [ ] ci / build: toolchain change
- [ ] docs / test / refactor

## Review entry criteria (before asking for review)

- [ ] The PR is linked to its CR or BUG issue
- [ ] The branch is up to date with main and all required checks are green
- [ ] The description says what to review and how it was tested

## Quality checklist (SQA plan 7.5 exit criteria)

- [ ] Unit tests added or updated for changed logic in `src/services`
- [ ] `vendor/bin/phpunit` passes locally
- [ ] No new SonarQube issues in the IDE (SonarQube for IDE, connected mode)
- [ ] No passwords, tokens or `.env` values in the diff
- [ ] Prepared statements for SQL, `e()` for HTML output
- [ ] CHANGELOG.md updated under "Unreleased"

## Configuration audit (course Ch. 22)

- [ ] The change specified in the issue was made, with no extra unrelated changes
- [ ] A technical review was held (approving review by a group member)
- [ ] The process was followed and the coding standards were applied (all checks green)
- [ ] The change is recorded (Conventional Commit title, CHANGELOG entry)
- [ ] All related SCIs were updated (tests, docs, traceability matrix, Compose/Dockerfile if affected)

## Review outcome (course Ch. 16)

Reviewer: Approve = accept · Request changes = reject (re-review needed) · Approve with comments = accept provisionally

## Evidence

<!-- Screenshot or link: test output, SonarQube result, page screenshot -->
