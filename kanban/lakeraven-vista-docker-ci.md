---
uuid: "lakeraven-vista-docker-ci"
title: "Phase 5: WorldVistA Docker testing and CI"
status: done
priority: P2
labels: ["epic", "kind:chore", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: null
category: epic
---
# Phase 5: WorldVistA Docker testing and CI

## Goal

Establish reproducible, automated VistA integration testing against a local
WorldVistA/VEHU container.

## Scope

- CPRS client integration tests (patient selection, demographics, orders).
- GitHub Actions workflow with docker-vista service.
- KIDS package research and decision documentation.

## Success Criteria

- Reproducible docker-vista test environment.
- CI validates VistA integration on push/PR.
- KIDS path documented (needed or not).

## Related

- `lakeraven-vista-docker-setup`
- `lakeraven-vista-cprs-integration-tests`
- `lakeraven-vista-github-actions-workflow`
- `lakeraven-vista-kids-research`

---
Phase complete (2026-07-17) → done. All success criteria met and independently skeptic-reviewed: reproducible docker-vista env (lakeraven-vista-docker-setup, done); CI validates on push (lakeraven-vista-github-actions-workflow, done — vista-integration.yml runs 29613551034/29615083189 green, 3 jobs incl. live VEHU); CPRS integration tests (done — live job 1016 runs/0 failures/0 skips); KIDS path documented as NOT NEEDED (lakeraven-vista-kids-research, done — docs/research/kids-package-decision.md).
