---
uuid: "lakeraven-vista-iris-gateway-decision"
title: "Evaluate upstream issue #92: read gateways RPC → IRIS for Health"
status: incoming
priority: P3
labels: ["kind:research", "domain:interop", "repo:lakeraven-ehr", "phase:decision"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 2
category: tasks
---
# Evaluate upstream issue #92: read gateways RPC → IRIS for Health

## Goal

The roadmap references lakeraven/lakeraven-ehr#92 ("Read gateways should
migrate from RPC queries to IRIS for Health FHIR server") but the board has no
card tracking the architectural tension: our VistA work deepens the
RPC-gateway path while #92 proposes migrating reads to IRIS's native FHIR.

## Scope

- Read the upstream issue and any linked discussion.
- Document where the two strategies conflict and where they compose (IRIS for
  Health targets InterSystems deployments; YottaDB/GT.M and RPMS sites have
  no IRIS FHIR server — the RPC path remains the only option there).
- Produce a decision note: per-backend read strategy (IRIS-FHIR where
  available, RPC otherwise) vs RPC-only, with a recommendation for the
  maintainer.

## Acceptance Criteria

- [ ] Decision note in `docs/` analyzing #92 against the RPC-gateway architecture
- [ ] Explicit recommendation with rationale and reversibility notes
- [ ] Maintainer decision recorded on this card
- [ ] No PHI or real facility data

## Related

- `lakeraven-vista-backend-abstraction`
- `lakeraven-vista-integration-epic`
- Upstream: https://github.com/lakeraven/lakeraven-ehr/issues/92
