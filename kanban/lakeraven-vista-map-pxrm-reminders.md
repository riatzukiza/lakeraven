---
uuid: "lakeraven-vista-map-pxrm-reminders"
title: "Map PXRM clinical reminders RPCs to DataMapper"
status: incoming
priority: P3
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Map PXRM clinical reminders RPCs to DataMapper

## Goal

Close the roadmap Phase 2 gap: PXRM (clinical reminders) is listed as a VA CPRS
namespace. `stock_vista.rb:536` mentions the reminders index only in a comment;
no mappings exist.

## Scope

- Identify the CPRS reminder RPCs (e.g. PXRM reminder evaluation/maintenance
  RPCs used by the CPRS reminders drawer) from M source.
- Define read-side DataMapper mappings in `vista-rpc` with M-source citations.
- Note expected downstream consumer: rook (population health / quality
  reminders) — document the shape rook would want.

## Acceptance Criteria

- [ ] PXRM read mappings defined with M-source citations
- [ ] Hermetic tests pass in vista-rpc and rpms-rpc
- [ ] Coverage matrix regenerates clean
- [ ] Synthetic fixtures only; no PHI

## Related

- `lakeraven-vista-map-orwdx-orders`
- `lakeraven-vista-rpc-coverage-80`
