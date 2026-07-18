---
uuid: "lakeraven-vista-integration-epic"
title: "VistA Integration Roadmap for Lakeraven EHR"
status: accepted
priority: P1
labels: ["epic", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "repo:rpms-rpc", "phase:decision"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: null
category: epic
---
# VistA Integration Roadmap for Lakeraven EHR

## Goal

Make `lakeraven-ehr` backend-agnostic so it can expose a SMART-on-FHIR R4 interface against either IHS RPMS or VA stock VistA, without replacing the clinical system of record.

## Why

Kimball identified supporting stock VistA as the highest-value near-term direction. The foundation exists (`rpms-rpc`, `vista-rpc` extraction, `lakeraven-ehr` gateways); the remaining work is data mapping, backend abstraction, and validation.

## Phases

1. Complete `vista-rpc` extraction
2. Map VA VistA RPCs to `DataMapper`
3. Extend `lakeraven-ehr` backend abstraction (`lakeraven-vista-extend-backend-abstraction`)
4. Jordan Hakeem / YottaDB compatibility (`lakeraven-vista-jordan-hakeem`)
5. WorldVistA Docker testing & CI (`lakeraven-vista-docker-ci`)
6. Verify remaining lab report RPCs (`lakeraven-vista-verify-lab-report-rpcs`)

See `kanban/SPEC-ROADMAP.md` for full breakdown, acceptance criteria, and risks.

## Assumptions

- `vista-rpc` PR #1 is the correct boundary for shared infrastructure.
- VA and IHS share the broker protocol but differ in RPC names and file structures.
- PHI safety rules in `docs/inbox/phi-safety-contracts.md` apply to all logging and test fixtures.

## Unresolved

- Whether Kimball wants to prioritize VA VistA, Jordan Hakeem, or RPMS enhancements first.
- Access to a live Hakeem test instance.
- Whether VistA-side KIDS packages are needed for production deployment.

---
Status checkpoint (2026-07-17, ultra-code workflow): all agent-doable work complete. Phases 1–6 cards are done/completed except two maintainer-gated items: (1) vista-rpc PR #1 still OPEN awaiting maintainer merge (lakeraven-vista-pr1-review, in review — skeptic-verified legitimately blocked); (2) gem publication (lakeraven-vista-publish-vista-rpc-gem, blocked — release prep done this turn, see that card). "Unresolved" items remain maintainer decisions: priority order, live Hakeem instance access. KIDS question resolved: NOT NEEDED (docs/research/kids-package-decision.md). Epic stays accepted pending maintainer merge/publish and priority call.

---
PRs opened (2026-07-17): lakeraven/vista-rpc#2 (stacked on #1), lakeraven/rpms-rpc#168, lakeraven/lakeraven-ehr#391. rook scaffold already on upstream main — no PR needed; corvid clean. Root meta-package created: github.com/riatzukiza/lakeraven (five modules as submodules pinned at the vista-support slice).
