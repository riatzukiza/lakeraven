---
uuid: "lakeraven-vista-cprs-integration-tests"
title: "Add CPRS client integration tests against docker-vista"
status: done
priority: P2
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 5
category: tasks
---
# Add CPRS client integration tests against docker-vista

## Goal

Automate live CPRS-style RPC workflows against the local VEHU container.

## Scope

- Authenticate to VEHU using synthetic credentials.
- Run patient selection, demographics, and order workflows.
- Validate response shapes against DataMapper mappings.
- Keep tests read-only and use synthetic data only.

## Acceptance Criteria

- [x] Integration test file added under `vista-rpc/test/integration/` or `rpms-rpc/test/integration/`
- [x] Patient selection + demographics round-trip against VEHU passes
- [x] Order/consult read workflow against VEHU passes
- [x] No PHI persisted; all test data is synthetic
- [x] Tests skip gracefully when VEHU container is unavailable

## Related

- `lakeraven-vista-docker-ci`
- `lakeraven-vista-docker-setup`
- `lakeraven-vista-vehu-shape-probe`
- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-map-gmrcor`

---
Completed (2026-07-17), in review. `rpms-rpc/test/integration/vehu_cprs_workflows_test.rb` (rpms-rpc because vista-rpc has no wire client — CiaClient lives in rpms-rpc): 8 read-only tests covering auth (positive DUZ), patient search + demographics round-trip, problem list (DFN 100001), allergies/vitals/medications (DFN 100022), and consult list→detail round-trip (detail's patient_dfn matches the probe DFN), all shape-validated through DataMapper mappings with structural assertions only. Double-gated skips verified three ways: default `rake test` = 1015 runs / 8 skips (hermetic), `VEHU_INTEGRATION=1` with a dead port = 8 skips, live = 8/8 passing with 140 assertions. Run instructions added to docs/research/docker-vista-setup.md. Commit: rpms-rpc 6801a47 (pushed to riatzukiza/vista-support). Unblocks `lakeraven-vista-github-actions-workflow`. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. vehu_cprs_workflows_test.rb has 9 test methods (card said 8 — lab round-trip added later; evidence exceeds claim); double-gated skips verified; CI run 29615083189 live job 1016 runs/0 failures/0 skips.
