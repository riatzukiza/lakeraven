---
uuid: "lakeraven-vista-github-actions-workflow"
title: "Add GitHub Actions workflow for docker-vista integration tests"
status: done
priority: P2
labels: ["kind:chore", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Add GitHub Actions workflow for docker-vista integration tests

## Goal

Run the full test suite (hermetic + VEHU integration) in CI on every push and
PR.

## Scope

- Add `.github/workflows/vista-integration.yml`.
- Spin up `worldvista/vehu:latest` as a service container.
- Run hermetic tests for all three gems.
- Run integration tests against the VEHU service.
- Document CI setup in `docs/research/docker-vista-ci.md`.

## Acceptance Criteria

- [x] Workflow runs on push and PR
- [x] VEHU service starts and becomes healthy before tests
- [x] All hermetic tests pass
- [x] Integration tests pass or skip gracefully
- [x] No secrets or production credentials in workflow

## Related

- `lakeraven-vista-docker-ci`
- `lakeraven-vista-docker-setup`
- `lakeraven-vista-cprs-integration-tests`
- `lakeraven-vista-kids-research`

---
Completed (2026-07-17), in review — verified on real GitHub Actions runs, not just locally. `rpms-rpc/.github/workflows/vista-integration.yml` (rpms-rpc owns the integration tests; sibling repos checked out side by side with matching-branch fallback because of the ../vista-rpc path-gem dependency). Three jobs: hermetic gems, hermetic lakeraven-ehr (postgres:16 service), live VEHU (worldvista/vehu service container). Readiness gates on the RPC broker port with a 3-consecutive-connect stabilization window, NOT container health — the image's healthcheck reports unhealthy even while serving RPCs. First run (29613313739): hermetic jobs green, live job 7/8 — one "Connection closed by server" mid-handshake on the freshly booted broker; hardened with connect retries in test setup + the stabilization window. Second run (29613551034): all 3 jobs green, live job 1015 runs / 0 failures / 0 skips — all 8 CPRS workflows executed live in CI (VEHU boots in ~1 min on GH runners, far faster than feared). CI setup documented in docs/research/docker-vista-ci.md, including the flagged issue that rpms-rpc's pre-existing ci.yml can't bundle against the path dep on shared-infra/vista-support and needs a maintainer decision at PR-split time. Only public synthetic VEHU dev credentials used. Commits: rpms-rpc 6801a47 (tests, prior card), workflow + hardening commits pushed to riatzukiza/rpms-rpc vista-support. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. rpms-rpc/.github/workflows/vista-integration.yml verified (3 jobs incl. live VEHU with broker-port readiness); runs 29613551034 + 29615083189 green; no secrets, public synthetic VEHU creds only.
