---
uuid: "lakeraven-vista-practitioner-adapter"
title: "Implement VistA FHIR Practitioner adapter"
status: "completed"
priority: "P2"
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Implement VistA FHIR Practitioner adapter

## Goal

Make `lakeraven-ehr` return a valid FHIR R4 Practitioner resource from a VA
VistA backend.

## Scope

- Consume `VistaRpc::DataMapper` user mapping (`XUS GET USER INFO`).
- Map VistA File #200 fields to FHIR Practitioner:
  - identifier (DUZ), name, qualification, telecom if available
- Add US Core Practitioner profile validation.
- Add hermetic test using `MockClient` with synthetic data.

## Acceptance Criteria

- [x] `Practitioner` resource valid against FHIR R4 and US Core Practitioner profile
- [x] Read path tested with `MockClient`
- [x] Synthetic fixtures only
- [x] Adapter respects backend abstraction config
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-config-api`
- `lakeraven-vista-us-core-validation`
- `lakeraven-vista-map-orwpt`
