---
uuid: "lakeraven-vista-radiology-verification"
title: "Verify ORWRA radiology mappings and decide FHIR imaging adapter"
status: incoming
priority: P2
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Verify ORWRA radiology mappings and decide FHIR imaging adapter

## Goal

Close the roadmap Phase 2/3 gap: ORWRA mappings exist
(`ORWRA REPORT LIST`, `ORWRA REPORT`, `ORWRA IMAGING EXAMS1`) but are
unverified, and no FHIR imaging adapter exists.

## Scope

- Verify the three existing ORWRA mappings against M source and live VEHU
  (probe evidence exists: `docs/research/vehu-shape-probe-report.md` —
  IMAGING EXAMS1 returned 3 exams for DFN 69; REPORT LIST/REPORT unregistered
  on the image — document registration prerequisites).
- Add M-source citations and flip verification flags in the coverage matrix.
- Decide the FHIR target (ImagingStudy vs DiagnosticReport) in an ADR note;
  implement the lakeraven-ehr adapter if the decision is straightforward,
  otherwise split a follow-up card.

## Acceptance Criteria

- [ ] All three ORWRA mappings verified with citations or honestly flagged
      unregistered-on-VEHU
- [ ] FHIR imaging target decision documented
- [ ] Hermetic tests pass; coverage matrix regenerates clean
- [ ] Synthetic fixtures only; no PHI

## Related

- `lakeraven-vista-vehu-fileman-seed-labs-radiology` (probe evidence)
- `lakeraven-vista-observation-adapter` (adapter pattern)
- `lakeraven-vista-rpc-coverage-80`
