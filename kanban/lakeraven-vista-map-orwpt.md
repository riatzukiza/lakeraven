---
uuid: "lakeraven-vista-map-orwpt"
title: "Map VA ORWPT patient selection RPC to DataMapper"
status: done
priority: P1
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Map VA ORWPT patient selection RPC to DataMapper

## Goal

Create a `VistaRpc::DataMapper` mapping for the CPRS patient selection RPC namespace so `lakeraven-ehr` can read VA patient demographics.

## Scope

- Map `ORWPT SELECT` and related `ORWPT` RPCs.
- Fields: name, sex, DOB, SSN, DFN, and any VA-specific identifiers returned.
- Use caret-delimited parse strategy.
- Add hermetic `MockClient` test with synthetic patient data.

## Acceptance Criteria

- [ ] `VistaRpc::DataMapper` mapping defined and tested
- [ ] `MockClient` round-trip returns synthetic patient attributes
- [ ] M source citation in code comments
- [ ] Compares cleanly with existing `RpmsRpc::Patient` mapping

## Related

- `lakeraven-vista-trace-patient-gateway`
- `lakeraven-vista-va-ihs-audit`
- `lakeraven-vista-patient-adapter`
