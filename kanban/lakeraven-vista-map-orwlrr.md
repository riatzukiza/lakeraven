---
uuid: "lakeraven-vista-map-orwlrr"
title: "Map VA ORWLRR lab result RPCs to DataMapper"
status: completed
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Map VA ORWLRR lab result RPCs to DataMapper

## Goal

Create `VistaRpc::DataMapper` mappings for the CPRS lab result RPC namespace so
`lakeraven-ehr` can expose VA lab results as FHIR `Observation` and
`DiagnosticReport` resources.

## Scope

- Map `ORWLRR INTERIM` — lab result list (multi-line). This is the actual VA
  RPC name; the historical alias `ORWLRR RESULT LIST` has been corrected.
- Map `ORWLRR REPORT LIST` — aggregated lab panels (multi-line). **Source
  unverified** until a live trace against VEHU or FOIA-RPMS is captured.
- Map `ORWLRR REPORT` — full lab report text (text blob). **Source unverified**
  until a live trace is captured.
- Fields: IEN, test name, result value, units, reference range, abnormal flag,
  collection date, status, ordering provider.
- Use caret-delimited parse strategy.
- Add hermetic `MockClient` tests with synthetic lab data.
- Compare with existing `RpmsRpc` lab paths (e.g., `PatientDataService#lab_results`).

## Acceptance Criteria

- [x] `VistaRpc::DataMapper` mappings defined for `ORWLRR INTERIM`, `ORWLRR REPORT LIST`, and `ORWLRR REPORT`
- [x] `MockClient` round-trip returns synthetic lab attributes
- [x] M source citation in code comments for `ORWLRR INTERIM`; `ORWLRR REPORT LIST` and `ORWLRR REPORT` explicitly marked `unverified`
- [x] `vista-rpc` test suite passes with 0 failures
- [x] RPMS Lab API and capability probes updated to use the corrected `ORWLRR INTERIM` RPC name; `ORWLRR REPORT LIST`/`ORWLRR REPORT` aliases remain unchanged for backwards compatibility
- [x] `rpms-rpc` and `lakeraven-ehr` test suites pass with 0 failures

## Related

- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-map-gmrcor`
- `lakeraven-vista-observation-adapter`
- Roadmap Phase 2.5
