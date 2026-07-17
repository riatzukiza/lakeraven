---
uuid: "lakeraven-vista-config-api"
title: "Implement backend configuration API for RPMS vs VistA"
status: "completed"
priority: "P1"
labels: ["kind:design", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Implement backend configuration API for RPMS vs VistA

## Goal

Provide a configuration API that lets `lakeraven-ehr` gateways target either
RPMS or VistA without changing caller logic.

## Scope

- Design `Lakeraven::EHR.configure` block:
  ```ruby
  Lakeraven::EHR.configure do |c|
    c.backend = :vista # or :rpms
    c.client = VistaRpc::CiaClient.new(host: ENV["VISTA_HOST"], port: 9100)
  end
  ```
- Decide how gateways resolve the correct `DataMapper` namespace per backend.
- Ensure backwards compatibility with existing RPMS deployments.
- Draft ADR in `lakeraven-ehr/docs/adr/`.

## Acceptance Criteria

- [x] ADR draft in `lakeraven-ehr/docs/adr/`
- [x] Config API implemented and tested
- [x] Backwards-compatible path for RPMS
- [x] No PHI-bearing configuration or secrets in examples
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-backend-abstraction`
- `lakeraven-vista-patient-adapter`
