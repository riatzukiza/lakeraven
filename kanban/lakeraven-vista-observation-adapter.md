---
uuid: "lakeraven-vista-observation-adapter"
title: "Implement VistA FHIR Observation adapter"
status: "completed"
priority: "P2"
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Implement VistA FHIR Observation adapter

## Goal

Make `lakeraven-ehr` return valid FHIR R4 Observation resources from VistA
vitals and lab results.

## Scope

- Consume `VistaRpc::DataMapper` vitals mapping (`ORQQVI VITALS`) and lab
  result mapping (`ORWLRR INTERIM`).
- Map vitals to US Core vital sign Observations.
- Map lab results to US Core Laboratory Result Observations.
- Add `effectiveDateTime` support and validation.
- Add hermetic tests using `MockClient` with synthetic data.

## Acceptance Criteria

- [x] Vital sign Observations valid against US Core vital sign profile
- [x] Lab result Observations valid against US Core laboratory result profile
- [x] Search/read paths tested with `MockClient`
- [x] Synthetic fixtures only
- [x] Adapter respects backend abstraction config
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-config-api`
- `lakeraven-vista-us-core-validation`
- `lakeraven-vista-map-orwlrr`
- `lakeraven-vista-map-orwpt`
