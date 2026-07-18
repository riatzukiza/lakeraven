---
uuid: "lakeraven-vista-map-orwdx-orders"
title: "Map VA ORWDX orders RPCs to DataMapper"
status: incoming
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Map VA ORWDX orders RPCs to DataMapper

## Goal

Close the roadmap Phase 2 gap: ORWDX (order dialogs/checks) is listed as a core
VA CPRS namespace but has no DataMapper mappings and no card.

## Scope

- Identify the read-side ORWDX RPCs CPRS actually uses (e.g. order dialog
  definitions, order checks) from M source; keep write/order-entry RPCs out of
  scope unless a read need is documented.
- Define DataMapper mappings in `vista-rpc` with M-source citations.
- Add hermetic mapping tests and MockClient round-trips in rpms-rpc.

## Acceptance Criteria

- [ ] Read-side ORWDX mappings defined with M-source citations per ADR 0002
- [ ] Hermetic tests pass in vista-rpc and rpms-rpc
- [ ] Coverage matrix regenerates clean (`rake coverage:matrix`)
- [ ] Synthetic fixtures only; no PHI

## Related

- `lakeraven-vista-map-gmrcor` (pattern to follow)
- `lakeraven-vista-coverage-matrix-source-verification`
- `lakeraven-vista-rpc-coverage-80`
