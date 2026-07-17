---
uuid: "lakeraven-vista-va-ihs-audit"
title: "Audit VA vs IHS FileMan structure differences"
status: completed
priority: P1
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Audit VA vs IHS FileMan structure differences

## Goal

Document how VA VistA file structures differ from IHS RPMS so mappings can be built correctly.

## Scope

Compare at minimum:
- File #2 Patient (demographics, identifiers, SSN handling)
- File #200 User (access/verify, security keys, roles)
- File #100 Orders (order check logic, status fields)
- File #44 Hospital Location (department structures)
- File #52 Pharmacy (formulary, pharmacy order fields)

Use CIVITAS FOIA-RPMS M source and WorldVistA/docker-vista as references.

## Acceptance Criteria

- [x] Markdown comparison doc in `docs/research/` with field-by-field notes
- [x] Differences explicitly flagged where a single DataMapper mapping cannot serve both
- [x] Citations to M source or VDL documentation for each divergence
- [x] No real patient or facility data in examples

## Related

- `lakeraven-vista-map-orwpt`
- `lakeraven-vista-map-orqqal`
- `lakeraven-vista-docker-setup`
