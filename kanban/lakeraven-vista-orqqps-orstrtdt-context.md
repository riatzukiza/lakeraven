---
uuid: "lakeraven-vista-orqqps-orstrtdt-context"
title: "Fix ORQQPS LIST ORSTRTDT context failure on VEHU"
status: done
priority: "P2"
labels: ["kind:bug", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Fix ORQQPS LIST ORSTRTDT context failure on VEHU

## Goal

Make `ORQQPS LIST` return a valid medication-list response on VEHU instead of
the current M error `Undefined local variable: ORSTRTDT`.

## Scope

- Reproduce against DFN `100022` with `OR CPRS GUI CHART` context.
- Determine whether `ORSTRTDT` is set by an outpatient-pharmacy init RPC, CPRS
  option context, site parameter, or missing VEHU package patch.
- Confirm whether outpatient pharmacy is installed and usable on the VEHU image
  before attempting medication seeding.
- Prefer a read-only/context fix; do not seed medications until the RPC can
  execute without the M error.
- Add a hermetic note or test fixture capturing the expected VEHU behavior.

## Acceptance Criteria

- [x] `ORQQPS LIST` no longer raises `Undefined local variable: ORSTRTDT`
- [x] `ORQQPS LIST` returns either synthetic medications or a documented
      reachable-empty response for the probe DFN
- [x] Pharmacy package availability and required context are documented in
      `docs/research/docker-vista-setup.md`
- [x] `docs/research/vehu-shape-probe-report.md` is refreshed

## Related

- `lakeraven-vista-vehu-seed-data`
- `lakeraven-vista-vehu-fileman-seed-labs-radiology`

---
Resolved alongside `lakeraven-vista-orqqpl-status-context` (2026-07-17), same root cause: `ORQQPS LIST` is `LIST(ORY,ORPT,ORSTRTDT,ORSTOPDT)` in ORQQPS.m and OCL^PSOORRL reads both FileMan date params unguarded, so omitting them raises the M UNDEF error. Verified live on VEHU: DFN 100022 returns 4 medications with blank dates (current profile) and 17 with a wide date range — outpatient pharmacy IS installed and usable; no seeding needed. Fixes: `RpmsRpc::Medication.for_patient` now sends start_date:/stop_date: keywords defaulting to "" (rpms-rpc 4326094); mapping M-source citation added (vista-rpc f79f8fe); probe fixed and report refreshed; documented in docs/research/docker-vista-setup.md. Discrepancy flagged for `lakeraven-vista-coverage-matrix-source-verification`: the live/M row shape (`id^nameform^stop date^route^schedule^refills`) does not match the mapping's guessed field labels (`ien^drug_name^sig^status^last_fill^refills^provider`) — sig/status/last_fill mislabel route/schedule data. Awaiting maintainer review for done. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. Same root-cause commit 4326094 (start_date:/stop_date: keywords); ORQQPS labels corrected to verified wire order with OCL^PSOORRL citation; probe report shows live row; checkboxes 4/4.
