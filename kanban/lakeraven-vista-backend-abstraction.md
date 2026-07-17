---
uuid: "lakeraven-vista-backend-abstraction"
title: "Design backend abstraction API for RPMS vs VistA"
status: done
priority: P1
labels: ["kind:design", "domain:interop", "repo:lakeraven-ehr", "phase:discovery"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Design backend abstraction API for RPMS vs VistA

## Goal

Design a configuration layer that lets `lakeraven-ehr` gateways target either RPMS or VistA without changing gateway logic.

## Scope

- Propose configuration API, e.g.:
  ```ruby
  Lakeraven::EHR.configure do |c|
    c.backend = :vista # or :rpms
    c.client = VistaRpc::CiaClient.new(host: ENV["VISTA_HOST"], port: 9100)
  end
  ```
- Decide how gateways resolve the correct `DataMapper` namespace per backend.
- Consider impact on existing tests and fixtures.
- Draft ADR with alternatives and trade-offs.

## Acceptance Criteria

- [ ] ADR draft in `lakeraven-ehr/docs/adr/`
- [ ] Design reviewed with Kimball
- [ ] Backwards-compatible path for existing RPMS deployments
- [ ] No PHI-bearing configuration or secrets in examples

## Related

- `lakeraven-vista-trace-patient-gateway`
- `lakeraven-vista-patient-adapter`
- `lakeraven-vista-practitioner-adapter`
