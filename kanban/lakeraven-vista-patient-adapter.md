---
uuid: "lakeraven-vista-patient-adapter"
title: "Implement VistA FHIR Patient adapter"
status: "completed"
priority: "P1"
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 5
category: "tasks"
---

# Implement VistA FHIR Patient adapter

## Goal

Make `lakeraven-ehr` return a valid FHIR R4 Patient resource from a VA VistA
backend.

## Scope

- Consume `VistaRpc::DataMapper` patient mapping (`ORWPT SELECT`).
- Map VistA File #2 fields to FHIR Patient:
  - name, gender, birthDate, identifier, race, ethnicity, birthsex
- Add US Core Patient profile validation.
- Add hermetic test using `MockClient` with synthetic data.

## Acceptance Criteria

- [x] `Patient` resource valid against FHIR R4 and US Core Patient profile
- [x] Search/read paths tested with `MockClient`
- [x] Synthetic fixtures only (no realistic names or SSNs)
- [x] Adapter respects backend abstraction config
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-config-api`
- `lakeraven-vista-us-core-validation`
- `lakeraven-vista-map-orwpt`
