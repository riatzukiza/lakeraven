---
uuid: "lakeraven-vista-map-gmrcor"
title: "Map VA GMRCOR consults RPC to DataMapper"
status: completed
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Map VA GMRCOR consults RPC to DataMapper

## Goal

Create a `VistaRpc::DataMapper` mapping for the VA consults/requests namespace so `lakeraven-ehr` can expose `ServiceRequest` or `Encounter` resources as appropriate.

## Scope

- Map `GMRCOR` consult list and detail RPCs.
- Fields: consult type, request date, status, requesting provider, resulting service.
- Add hermetic `MockClient` test with synthetic consult data.

## Acceptance Criteria

- [x] `VistaRpc::DataMapper` mapping defined and tested
- [x] `MockClient` round-trip returns synthetic consult list
- [x] M source citation in code comments
- [x] Resource target (ServiceRequest vs Encounter) documented

## Related

- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-map-orqqal`
