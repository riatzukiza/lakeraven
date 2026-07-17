---
uuid: "lakeraven-vista-smart-auth"
title: "Integrate SMART-on-FHIR authorization with VistA backend"
status: done
priority: P2
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 5
category: tasks
---
# Integrate SMART-on-FHIR authorization with VistA backend

## Goal

Support SMART launch and OAuth2 scopes for VistA-backed FHIR resources in
`lakeraven-ehr`.

## Scope

- Configure Doorkeeper scopes for `patient/*.read`, `user/*.read`, etc.
- Handle launch context (patient, encounter) from VistA/CPRS.
- Implement token introspection and refresh.
- Add tests against the test authorization server.

## Acceptance Criteria

- [x] SMART scopes enforced for VistA-backed resources
- [x] Launch context passed and validated
- [x] Token refresh flow tested
- [x] No PHI in token payloads or logs
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-config-api`
- `lakeraven-vista-phi-audit-logging`

---
Completed (2026-07-17), in review. Commit lakeraven-ehr@e130d45 on vista-support. Wired launch context (patient DFN binding, client binding + expiry validation), refresh-token rotation, RFC 7662 introspection, SMART v1 scopes in Doorkeeper config, compartment enforcement across all 8 patient-search controllers, RFC 6750 challenges, PHI-safe audit events. Suite: 2801 → 2862 runs, 0 failures, 0 errors. Open items for maintainer: JWT client_assertion not signature-verified (needs JWKS in production); no per-encounter compartment; ConsentsController/PatientsController#index not compartment-filtered.

---
Skeptic review (2026-07-17): PASS → done. Full diff read; suite re-run independently (2862 runs / 0 failures / 0 errors / 2 pre-existing skips); rubocop 0 offenses on all 14 changed files; all 8 controllers verified; refresh rotation + RFC 6750 + RFC 7662 verified; negative-PHI test asserts fixture strings absent from token/introspection payloads; 3 disclosures verified honest in code.
