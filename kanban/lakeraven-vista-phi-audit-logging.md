---
uuid: "lakeraven-vista-phi-audit-logging"
title: "Add PHI audit logging for VistA backend access"
status: "completed"
priority: "P1"
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "risk:phi", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Add PHI audit logging for VistA backend access

## Goal

Log every FHIR resource access against a VistA backend and ensure all PHI is
sanitized before it reaches logs or exception messages.

## Scope

- Add an access log entry for each FHIR read/search.
- Sanitize identifiers, names, DOB, and SSN using `PhiSanitizer`.
- Include timestamp and user attribution.
- Add tests demonstrating redaction.

## Acceptance Criteria

- [x] Access log written for every VistA-backed FHIR read
- [x] Raw DFN, SSN, names, and DOB do not appear in logs or exceptions
- [x] Redaction tests pass and demonstrate fail-safe behavior
- [x] No PHI in test fixtures or examples
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-smart-auth`
- `lakeraven-vista-patient-adapter`
- `lakeraven-vista-practitioner-adapter`
- `lakeraven-vista-observation-adapter`
- `lakeraven-vista-condition-allergy-adapters`
