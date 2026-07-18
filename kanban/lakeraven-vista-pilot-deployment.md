---
uuid: "lakeraven-vista-pilot-deployment"
title: "Deploy pilot at a VA, IHS, or Hakeem site"
status: blocked
priority: P2
labels: ["kind:chore", "domain:interop", "repo:lakeraven-ehr", "phase:blocked", "risk:external-dependency"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 5
category: tasks
---
# Deploy pilot at a VA, IHS, or Hakeem site

## Goal

Roadmap Conclusion item 5 and Adoption/Strategic metrics: a production (or
production-adjacent) deployment of lakeraven-ehr against a real VistA/RPMS
backend.

## Blocker

Requires a host site and maintainer-led partnership (VA technical contact,
IHS facility, or Jordan MoH via USTDA). Owner: Kimball / lakeraven
maintainers. Unblocking condition: a site agreement plus maintainer go-ahead.

## Scope (preparation an agent may do now)

- Pilot-readiness checklist: which cards must be done before a pilot
  (gem publish, deployment guide, compliance docs, SMART JWKS verification).
- Candidate-site matrix (VA medical center / IHS facility / Hakeem) with the
  known technical deltas per target (VA vs IHS audit, Hakeem research).
- Success criteria proposal for the pilot (resources served, uptime, US Core
  conformance evidence).

## Acceptance Criteria

- [ ] Pilot-readiness checklist prepared and linked here
- [ ] Candidate-site matrix documented
- [ ] Maintainer decision recorded (target site, timeline)
- [ ] Deployment executed (post-unblock; likely maintainer-led)

## Related

- `lakeraven-vista-integration-epic`
- `lakeraven-vista-ustda-partnership-materials`
- `lakeraven-vista-deployment-guide`
- `lakeraven-vista-publish-vista-rpc-gem`
