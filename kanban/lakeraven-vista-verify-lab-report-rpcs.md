---
uuid: "lakeraven-vista-verify-lab-report-rpcs"
title: "Verify ORWLRR REPORT and ORWLRR REPORT LIST RPCs against VEHU"
status: completed
priority: P2
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---
# Verify ORWLRR REPORT and ORWLRR REPORT LIST RPCs against VEHU

## Goal

Determine the correct VA RPC names and response formats for the lab report text
and lab report list mappings, and update the code accordingly.

## Scope

- Extend `docs/research/vehu-shape-probe.rb` to call candidate RPCs
  (`ORWLR REPORT TEXT`, `ORWLR REPORT LISTS`, `ORWLRR INTERIMS`, etc.).
- Capture live response shapes from the VEHU container.
- Correct `VistaRpc::DataMapper[:lab_report]` and `[:lab_report_list]` RPC names
  and field mappings if needed.
- Add `MockClient` tests for the corrected shapes.

## Acceptance Criteria

- [x] Live trace captured in `docs/research/vehu-shape-probe-report.md`
- [x] Correct RPC names and M source citations in `vista-rpc`
- [x] Hermetic tests updated and passing
- [x] `rpms-rpc` Lab API updated if RPC names changed
- [x] No real patient or facility data in traces or examples

## Related

- `lakeraven-vista-map-orwlrr`
- `lakeraven-vista-vehu-shape-probe`
- `lakeraven-vista-docker-setup`
