---
uuid: "lakeraven-vista-medication-adapter"
title: "Implement VistA FHIR MedicationRequest/MedicationStatement adapter"
status: incoming
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Implement VistA FHIR MedicationRequest/MedicationStatement adapter

## Goal

Close the roadmap Phase 3 gap: the roadmap requires a meds FHIR resource from
VistA, but there is no `VistaRpc::Medication` API and `Backend` does not
resolve a medication API — the engine's MedicationRequest endpoints are
RPMS-side only.

## Scope

- Add `VistaRpc::Medication` symbolic API over the verified ORQQPS LIST
  mapping (field order already verified: `ID^NAMEFORM^STOP_DATE^ROUTE^SCHEDULE^REFILLS`).
- Delegate `RpmsRpc::Medication` where shapes align; keep IHS-specifics in rpms-rpc.
- Wire `Backend#medication_api`; add the engine adapter for the VistA backend
  (MedicationRequest and/or MedicationStatement per US Core; decide in a code
  comment or ADR note which profile fits the ORQQPS shape).
- US Core validator branch for the new resource if a profile is claimed.

## Acceptance Criteria

- [ ] `Backend.current.medication_api` resolves for `:vista`
- [ ] FHIR meds search returns resources from the VistA backend in hermetic tests
- [ ] Compartment enforcement (SMART) applies to the new path
- [ ] Engine suite passes; rubocop clean on changed files
- [ ] Synthetic fixtures only; no PHI

## Related

- `lakeraven-vista-orqqps-orstrtdt-context` (verified wire shape)
- `lakeraven-vista-condition-allergy-adapters` (adapter pattern)
- `lakeraven-vista-us-core-validation`
