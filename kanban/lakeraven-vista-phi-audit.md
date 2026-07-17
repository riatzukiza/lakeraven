---
uuid: "lakeraven-vista-phi-audit"
title: "Add PHI-safe audit logging for VistA FHIR access"
status: done
priority: P0
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "risk:phi", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---
# Add PHI-safe audit logging for VistA FHIR access

## Goal

Log all FHIR resource access against VistA/RPMS backends without exposing PHI in logs or error messages.

## Scope

- Use `PhiSanitizer` (or `VistaRpc::PhiSanitizer`) with fail-safe redact-all default.
- Log timestamp, user, requested resource type, and backend identifier only.
- Redact resource content, identifiers, DFNs, SSNs, and free-text fields before logging.
- Add tests proving redaction behavior.

## Acceptance Criteria

- [ ] Every FHIR read/write path logs an audit event
- [ ] Log output contains no PHI, DFNs, names, or SSNs
- [ ] Error messages are sanitized before re-raising or logging
- [ ] Tests fail if redaction is bypassed

## Related

- `docs/inbox/phi-safety-contracts.md`
- `lakeraven-vista-patient-adapter`
- `lakeraven-vista-practitioner-adapter`
