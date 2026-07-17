---
uuid: "lakeraven-vista-icd-coding-system"
title: "Map ICD coding system for ORQQPL LIST problem codes"
status: incoming
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr"]
created_at: "2026-07-17T00:00:00Z"
source: "kanban/lakeraven-vista-condition-allergy-adapters.md"
points: 2
category: tasks
---
# Map ICD coding system for ORQQPL LIST problem codes

## Goal

Determine whether the ICD code returned in ORQQPL LIST piece 16 is ICD-9 or
ICD-10 (deployment-dependent), and emit the correct FHIR coding system URI in
the lakeraven-ehr Condition adapter.

## Scope

- Inspect ORQQPL LIST piece 16 on VEHU and document the code system observed.
- Check M source / FileMan references for how the code system is recorded
  (ICD9 vs ICD10 file pointers, site parameters).
- Add the correct `system` URI to the Condition `icd_code` coding in
  lakeraven-ehr; handle deployments that differ.

## Acceptance Criteria

- [ ] Coding system emitted by the Condition adapter is evidence-based (M source or live probe cited)
- [ ] Behavior documented for ICD-9 vs ICD-10 deployments
- [ ] Tests cover both code systems with synthetic fixtures
- [ ] No real patient or facility data in examples

## Related

- `lakeraven-vista-condition-allergy-adapters` (skeptic review follow-up, 2026-07-17)
- `lakeraven-vista-orqqpl-status-context`
