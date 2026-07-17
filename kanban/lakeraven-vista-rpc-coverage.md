---
uuid: "lakeraven-vista-rpc-coverage"
title: "Document and generate VistA RPC coverage matrix"
status: done
priority: P2
labels: ["kind:documentation", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---
# Document and generate VistA RPC coverage matrix

## Goal

Maintain an auditable catalog of which RPCs are implemented and verified against M source.

## Scope

- Update `docs/rpcs.md` with stock VistA and RPMS RPC coverage.
- Add `rake coverage:matrix` task that generates the matrix from DataMapper definitions.
- Columns: namespace, RPC name, mapping status, M source citation, test status, backend (RPMS/VA).

## Acceptance Criteria

- [ ] `rake coverage:matrix` runs successfully
- [ ] Generated matrix lists all implemented VistA and RPMS RPCs
- [ ] Every implemented RPC has an M source citation or explicit "unverified" flag
- [ ] Matrix is reproducible from code (no hand-edited tables drifting out of sync)

## Related

- `lakeraven-vista-extract-stock-rpcs`
- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-map-orqqal`
