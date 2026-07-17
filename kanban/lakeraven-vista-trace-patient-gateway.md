---
uuid: "lakeraven-vista-trace-patient-gateway"
title: "Trace PatientGateway.find end-to-end data flow"
status: done
priority: "P0"
labels: ["kind:research", "domain:interop", "repo:lakeraven-ehr", "repo:rpms-rpc", "phase:review"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 1
category: "tasks"
---
# Trace PatientGateway.find end-to-end data flow

## Goal

Document the exact contract from `PatientGateway.find(dfn)` through the RPC client to the returned patient attributes, so later VistA mappings can reuse the same shape.

## Scope

- Read `app/gateways/lakeraven/ehr/patient_gateway.rb` in `lakeraven-ehr`.
- Trace the call into `RpmsRpc::Patient.find` (or equivalent).
- Identify the RPC name, parameter format, and response fields used today.
- Document the DFN → Ruby attributes → FHIR Patient mapping.
- Use only synthetic fixtures (`TEST PATIENT 001`, etc.) in any examples.

## Acceptance Criteria

- [x] Markdown note in `docs/research/` or PR description with the traced contract
- [x] Input/output format documented: `DFN -> RPC -> Ruby hash -> FHIR Patient`
- [x] List of fields currently mapped and any US Core gaps noted
- [x] No real or realistic-looking patient data in notes or commits

## Related

- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-patient-adapter`

---
Traced DFN -> RpmsRpc::Patient.find -> DataMapper.patient_select/patient_id_info -> PatientGateway.build_patient -> PatientSerializer. Wrote contract note to docs/research/patient-gateway-trace.md. Stock VistA mappings already cover the same RPCs; the main abstraction needed is swapping the symbolic API namespace. --tasks-dir /home/err/spaces/lakeraven/kanban
---
Validation → review (2026-07-16): re-verified the trace against vista-support (lakeraven-ehr c1c5ac8). PatientGateway now resolves Backend.current.patient_api exactly as the note predicted; validation addendum appended to docs/research/patient-gateway-trace.md (v0.2.0). All acceptance boxes met; awaiting maintainer review for done. --claude 2026-07-16
---

---
Skeptic review (2026-07-17): PASS → done. docs/research/patient-gateway-trace.md v0.2.0 spot-checked against code: gateway→backend→VistaRpc::Patient chain, field positions, FHIR serializer extensions all match; original RpmsRpc-direct diagram superseded by addendum (disclosed, not fictional).
