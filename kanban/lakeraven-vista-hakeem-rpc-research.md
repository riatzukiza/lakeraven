---
uuid: "lakeraven-vista-hakeem-rpc-research"
title: "Research Hakeem-specific RPC and FileMan differences"
status: done
priority: P2
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:research"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Research Hakeem-specific RPC and FileMan differences

## Goal

Catalog any RPC names, FileMan files, or response shapes that differ between
stock VA VistA and Jordan's Hakeem deployment.

## Scope

- Review public Hakeem documentation and source if available.
- Compare patient, user, order, location, and pharmacy files against VA VistA.
- Document Hakeem-specific DataMapper mappings needed.

## Acceptance Criteria

- [x] Markdown comparison doc in `docs/research/`
- [x] Differences explicitly flagged where a single mapping cannot serve both
- [x] Citations to Hakeem docs or M source where available
- [x] No real patient or facility data in examples

## Related

- `lakeraven-vista-jordan-hakeem`
- `lakeraven-vista-va-ihs-audit`
- `lakeraven-vista-yottadb-protocol-check`

---
Completed (2026-07-17). Artifact: docs/research/hakeem-vista-differences.md (354 lines). All four ACs verified across two sessions: comparison doc with cited public sources (Jordan Times, YottaDB, EHS), single-mapping divergence flags in the §2 confidence table (national-ID patient lookup is the largest), explicit inferred-vs-verified labeling, and a no-real-data attestation at line 61.
