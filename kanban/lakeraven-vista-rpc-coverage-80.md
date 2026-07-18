---
uuid: "lakeraven-vista-rpc-coverage-80"
title: "Drive CPRS RPC coverage to the roadmap's 80% target"
status: incoming
priority: P3
labels: ["kind:chore", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 5
category: tasks
---
# Drive CPRS RPC coverage to the roadmap's 80% target

## Goal

Close the roadmap §Success Metrics gap: "80%+ of CPRS RPC calls mapped" has no
owner card. The matrix catalogs 213 RPCs with 14 verified; the CPRS subset
and the 80% denominator are undefined.

## Scope

- Define the CPRS RPC denominator: which of the 213 cataloged RPCs the CPRS
  GUI actually calls (use the `OR CPRS GUI CHART` context registration set on
  VEHU as ground truth where possible; document the method).
- Compute current coverage (mapped + verified) against that denominator.
- Map/verify the gap in priority order (clinical reads first: orders, meds,
  notes); the ORWDX/ORWDBA/PXRM/ORWRA cards are children of this effort.
- Track progress in the coverage matrix (regenerate per change).

## Acceptance Criteria

- [ ] Denominator documented with method and source
- [ ] Coverage percentage reported honestly in the matrix header
- [ ] 80%+ of the defined CPRS set mapped (verification flags separate)
- [ ] No PHI in any fixture or report

## Related

- `lakeraven-vista-rpc-coverage`
- `lakeraven-vista-map-orwdx-orders`
- `lakeraven-vista-map-orwdba-discharge`
- `lakeraven-vista-map-pxrm-reminders`
- `lakeraven-vista-radiology-verification`
