---
uuid: "lakeraven-vista-ustda-partnership-materials"
title: "Draft USTDA partnership materials for Jordan Hakeem"
status: completed
priority: P3
labels: ["kind:documentation", "domain:interop", "repo:lakeraven-ehr", "phase:research"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Draft USTDA partnership materials for Jordan Hakeem

## Goal

Prepare a deployment guide and technical briefing for Jordan MoH on
SMART-on-FHIR interoperability with Hakeem.

## Scope

- Draft high-level deployment architecture.
- Explain FHIR interoperability benefits without replacing the clinical core.
- Include technical prerequisites, security considerations, and pilot scope.

## Acceptance Criteria

- [x] Deployment guide markdown in `docs/research/`
- [x] Technical briefing slide/outline
- [x] No real patient or facility data in examples
- [x] Reviewed against `docs/inbox/collaboration-proposal.md`

## Related

- `lakeraven-vista-jordan-hakeem`
- `lakeraven-vista-hakeem-rpc-research`
- `lakeraven-vista-yottadb-protocol-check`

## Progress

**2026-07-16** — Produced two internal DRAFT deliverables in `docs/research/`,
both clearly marked NOT FOR EXTERNAL DISTRIBUTION and pending maintainer
(Kimball) review:

- `docs/research/hakeem-deployment-guide-draft.md` — technical deployment
  architecture for `lakeraven-ehr` + `vista-rpc` against a Hakeem/YottaDB
  backend: component diagram specialized from the SPEC-ROADMAP, credential/PHI
  handling (strict access/verify, PhiSanitizer defaults, data-residency flag),
  network prerequisites, and a bounded deployment sequence.
- `docs/research/jordan-moh-technical-briefing-draft.md` — USTDA / Jordan MoH
  briefing outline: what SMART-on-FHIR adds to Hakeem, US Core conformance
  posture (target not certification), and a read-only pilot proposal shape with
  an explicit ASK list.

Grounding: reused roadmap figures with sources; corrected the facility count to
the authoritative USTDA figure (260+ vs. the roadmap's 462, flagged as
uncertain). External citations added (USTDA 2024-06-12 grant, YottaDB/EHS
success story, HL7 SMART App Launch 2.2.0, US Core 9.0.0 STU9, VA HIMSS
SMART-on-FHIR pilot). No metrics fabricated. Examples use only synthetic
strings (`PATIENT,SYNTHETIC ONE`, VEHU DFN `100022`). Both drafts carry a
Known vs. Uncertain boundary per PROCESS.md Research rules. No commits
(workspace-root docs are plain files). Open items requiring maintainer/EHS
decisions are marked [UNCERTAIN]/[ASK] in the drafts.
