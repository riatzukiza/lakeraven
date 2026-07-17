---
uuid: "lakeraven-vista-extend-backend-abstraction"
title: "Phase 3: Extend lakeraven-ehr backend abstraction for VistA"
status: done
priority: P1
labels: ["epic", "kind:feature", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: null
category: epic
---
# Phase 3: Extend lakeraven-ehr backend abstraction for VistA

## Goal

Make `lakeraven-ehr` switchable between RPMS and VistA backends via
configuration, and expose FHIR R4 resources from a stock VistA instance.

## Scope

This epic covers the design and implementation of the backend abstraction plus
all FHIR resource adapters needed for US Core conformance against a VistA
backend.

## Success Criteria

- Backend switchable via config (`Lakeraven::EHR.configure { |c| c.backend = :vista }`).
- `Patient` and `Practitioner` read from VistA.
- US Core validation passes for implemented resources.
- SMART launch works with the test authorization server.
- PHI sanitized in access logs.

## Related

- `lakeraven-vista-backend-abstraction`
- `lakeraven-vista-patient-adapter`
- `lakeraven-vista-practitioner-adapter`
- `lakeraven-vista-observation-adapter`
- `lakeraven-vista-condition-allergy-adapters`
- `lakeraven-vista-smart-auth`
- `lakeraven-vista-phi-audit-logging`

---
Phase complete (2026-07-17) → done. All success criteria met and skeptic-reviewed: backend switchable via config (lakeraven-vista-config-api, completed); Patient+Practitioner read from VistA (both adapter cards completed); US Core validation (lakeraven-vista-us-core-validation, completed); SMART launch with test auth server (lakeraven-vista-smart-auth, done this turn — e130d45, suite 2862/0/0); PHI sanitized in logs (phi-audit + phi-audit-logging, completed/done).
