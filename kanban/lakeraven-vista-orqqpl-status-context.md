---
uuid: "lakeraven-vista-orqqpl-status-context"
title: "Fix ORQQPL LIST STATUS context failure on VEHU"
status: done
priority: "P2"
labels: ["kind:bug", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Fix ORQQPL LIST STATUS context failure on VEHU

## Goal

Make `ORQQPL LIST` return a valid problem-list response on VEHU instead of the
current M error `Undefined local variable: STATUS`.

## Scope

- Reproduce against DFN `100022` with `OR CPRS GUI CHART` context.
- Determine whether `STATUS` must be initialized by another RPC, an option
  context, a CPRS parameter, or a missing VEHU package patch.
- Prefer a read-only/context fix; do not seed problem data until the RPC can
  execute without the M error.
- If the correct fix is data seeding, coordinate with
  `lakeraven-vista-vehu-fileman-seed-labs-radiology` instead of raw global sets.
- Add a hermetic note or test fixture capturing the expected VEHU behavior.

## Acceptance Criteria

- [x] `ORQQPL LIST` no longer raises `Undefined local variable: STATUS`
- [x] `ORQQPL LIST` returns either a synthetic problem list or a documented
      reachable-empty response for the probe DFN
- [x] The required context/setup is documented in
      `docs/research/docker-vista-setup.md`
- [x] `docs/research/vehu-shape-probe-report.md` is refreshed

## Related

- `lakeraven-vista-vehu-seed-data`
- `lakeraven-vista-vehu-fileman-seed-labs-radiology`

---
Root cause found and fixed (2026-07-17): not a context/patch problem — `ORQQPL LIST` is `LIST(ORPY,DFN,STATUS)` in ORQQPL.m and STATUS (2nd RPC param: A/I/"" all) is read unguarded by LIST^GMPLUTL2, so omitting it raises the M UNDEF error. Verified live on VEHU: with STATUS supplied, DFN 100022 returns the reachable-empty `^No problems found.` sentinel. Fixes: `RpmsRpc::Problem.for_patient` now sends STATUS via a `status:` keyword (:all default) and filters the blank-IEN sentinel row (rpms-rpc 4326094); mapping M-source citation added (vista-rpc f79f8fe); probe fixed and report refreshed (22 OK / 0 errors); documented in docs/research/docker-vista-setup.md. Tests: rpms-rpc 1007 runs / 0 failures, vista-rpc 129 / 0; rubocop clean on changed rpms-rpc files. Same root cause resolved `lakeraven-vista-orqqps-orstrtdt-context`. Awaiting maintainer review for done. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. rpms-rpc@4326094 status: keyword + vista-rpc sentinel-row filter (problem.rb:18-27) verified; ORQQPL field-order correction in 01c10a5 with live row evidence; wire tests 42/0; docs refreshed; checkboxes 4/4.
