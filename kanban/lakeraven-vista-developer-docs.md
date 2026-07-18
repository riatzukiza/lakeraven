---
uuid: "lakeraven-vista-developer-docs"
title: "Consolidate developer documentation (setup, RPC reference, FHIR mapping, testing)"
status: incoming
priority: P3
labels: ["kind:docs", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 2
category: tasks
---
# Consolidate developer documentation

## Goal

Close the roadmap §Developer Documentation gap. Artifacts exist piecemeal;
this card organizes them into the four guides the roadmap names, filling
holes rather than rewriting.

## Scope

- Setup guide: gem installation (path-gem today, RubyGems after publish),
  backend config (`backend = :vista`), docker-vista local env — link
  `docs/research/docker-vista-setup.md`, fill env-var/credential section.
- RPC reference: `docs/rpcs.md` is the generated catalog — add a how-to-read
  header (verification flags, M-source citations, param formats, parse
  strategies) rather than duplicating content.
- FHIR resource mapping guide: VistA file → FHIR resource table with US Core
  profile status and search-parameter support per implemented adapter.
- Testing guide: MockClient seeding patterns (field/text_blob/scalar/
  collection), hermetic vs live VEHU tests (`VEHU_INTEGRATION` gating), CI
  layout (`vista-integration.yml` three jobs).

## Acceptance Criteria

- [ ] Four guides exist and interlink; no content forked from its canonical source
- [ ] A new developer can go from clone to passing hermetic tests using only the docs
- [ ] No PHI or real facility data

## Related

- `lakeraven-vista-rpc-coverage`
- `lakeraven-vista-docker-setup`
- `lakeraven-vista-github-actions-workflow`
