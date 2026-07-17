---
uuid: "lakeraven-vista-us-core-validation"
title: "Add US Core conformance validation for VistA resources"
status: completed
priority: P2
labels: ["kind:test", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Add US Core conformance validation for VistA resources

## Goal

Ensure VistA-derived FHIR resources meet US Core profile requirements for implemented resources.

## Scope

- Add validation step to Patient, Practitioner, and Observation adapters.
- Include required extensions: race, ethnicity, birthsex (Patient).
- Validate search parameter support where implemented.
- Decide on validation library (e.g., `fhir_models`, `inferno_core`, or external validator).

## Acceptance Criteria

- [x] US Core validation runs as part of adapter test suite
- [x] Patient resource passes race/ethnicity/birthsex extension requirements
- [x] Validation failures produce clear, non-PHI error messages
- [x] Document validation approach in adapter notes

## Related

- `lakeraven-vista-patient-adapter`
- `lakeraven-vista-practitioner-adapter`
- `lakeraven-vista-observation-adapter`
