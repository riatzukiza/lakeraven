---
uuid: "lakeraven-vista-map-orwdba-discharge"
title: "Map VA ORWDBA discharge summary RPCs to DataMapper"
status: incoming
priority: P3
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 2
category: tasks
---
# Map VA ORWDBA discharge summary RPCs to DataMapper

## Goal

Close the roadmap Phase 2 gap: ORWDBA (discharge summaries) is listed as a VA
CPRS namespace but has no mappings and no card.

## Scope

- Identify ORWDBA list/report RPCs from M source; expected shapes are
  caret-delimited lists plus text-blob report bodies (verify, don't assume).
- Define DataMapper mappings in `vista-rpc` with M-source citations.
- Hermetic tests + MockClient round-trips.

## Acceptance Criteria

- [ ] ORWDBA list and report mappings defined with M-source citations
- [ ] Hermetic tests pass in vista-rpc and rpms-rpc
- [ ] Coverage matrix regenerates clean
- [ ] Synthetic fixtures only; no PHI

## Related

- `lakeraven-vista-map-orwlrr` (lab report pattern: list + text blob)
- `lakeraven-vista-rpc-coverage-80`
