---
uuid: "lakeraven-vista-map-orqqal"
title: "Map VA ORQQAL allergies RPC to DataMapper"
status: done
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Map VA ORQQAL allergies RPC to DataMapper

## Goal

Create a `VistaRpc::DataMapper` mapping for the VA allergies RPC namespace so `lakeraven-ehr` can expose `AllergyIntolerance` resources.

## Scope

- Map `ORQQAL` allergy list and detail RPCs.
- Fields: allergen, reaction, severity, verification status, and any VA-specific codes.
- Add hermetic `MockClient` test with synthetic allergy data.

## Acceptance Criteria

- [ ] `VistaRpc::DataMapper` mapping defined and tested
- [ ] `MockClient` round-trip returns synthetic allergy list
- [ ] M source citation in code comments
- [ ] Documented differences from RPMS allergy mapping, if any

## Related

- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-allergy-adapter`
