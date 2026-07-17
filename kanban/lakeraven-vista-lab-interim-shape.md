---
uuid: "lakeraven-vista-lab-interim-shape"
title: "Fix VistaRpc::Lab date order and ORWLRR INTERIM shape mismatch"
status: done
priority: "P2"
labels: ["kind:bug", "domain:interop", "repo:vista-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "kanban/lakeraven-vista-vehu-fileman-seed-labs-radiology.md"
points: 3
category: "tasks"
---

# Fix VistaRpc::Lab date order and ORWLRR INTERIM shape mismatch

## Goal

Make `VistaRpc::Lab.for_patient` return real laboratory results from a live
VistA backend instead of silently-empty or garbage rows.

## Problem (verified live on VEHU, 2026-07-17)

Two independent defects, found while closing
`lakeraven-vista-vehu-fileman-seed-labs-radiology`:

1. **Date order.** `SELECT^LR7OGM` inverts its `SDATE`/`EDATE` params itself
   and iterates reverse-chronologically, so the first date param must be the
   most recent. `VistaRpc::Lab.for_patient` sends `(from, to)` forward, which
   returns `["", "No Data Found"]` for every patient — including DFN `100022`,
   which has a 44-line interim report when called correctly.
2. **Response shape.** `ORWLRR INTERIM` returns a human-readable report
   (header lines, fixed-width test rows, `===` separators, trailing
   performing-lab block), not caret-delimited records. The `:lab_result_list`
   mapping's fields (`ien^test_name^result^units^reference_range^
   abnormal_flag^collection_date^status`) describe a wire format that does
   not exist, despite the mapping's `m.source "ORWLRR.m INTERIM"` citation —
   another instance of the header-comment trap recorded on
   `lakeraven-vista-coverage-matrix-source-verification`.

Downstream: `Observation.from_lab_hashes` in lakeraven-ehr consumes the
fictional row shape, so the FHIR lab Observation path only works against
`MockClient` fixtures, never against a real backend.

## Scope

- Decide the structured source: parse the interim report text, or switch to
  an RPC that actually returns delimited results (survey CPRS usage first —
  e.g. `ORWLRR INTERIMS` per-test calls, `ORWLRR ATG`, or the `LR7O*` grid
  RPCs — and cite the M source for whichever is chosen).
- Fix the date-order bug wherever `SELECT^LR7OGM`-backed RPCs are called.
- Correct or replace the `:lab_result_list` mapping; update MockClient
  fixtures to the verified shape.
- Re-align `Observation.from_lab_hashes` and its tests.
- Add a live lab workflow to `rpms-rpc/test/integration/
  vehu_cprs_workflows_test.rb` once the client returns real rows.

## Acceptance Criteria

- [x] `VistaRpc::Lab.for_patient` returns non-empty structured results for
      DFN `100022` against live VEHU
- [x] Mapping/fixtures match the verified wire shape, with M-source citation
- [x] FHIR lab Observations build from live-shaped rows (hermetic tests
      updated accordingly)
- [x] Live integration test covers the lab read workflow
- [x] `docs/rpcs.md` regenerated

## Related

- `lakeraven-vista-vehu-fileman-seed-labs-radiology`
- `lakeraven-vista-verify-lab-report-rpcs`
- `lakeraven-vista-coverage-matrix-source-verification`
- `lakeraven-vista-observation-adapter`
- `lakeraven-vista-cprs-integration-tests`

---
Completed (2026-07-17), in review. Structured source decision: the CPRS graphing pair ORWGRPC ITEMS + ORWGRPC ITEMDATA (reading the ^PXRMINDX(63) verified-results index) — surveyed the context-registered alternatives first and rejected them with evidence: ORWLRR INTERIM (report text), ORQQLR LIST (not registered), ORQQLR DETAIL (fixed-width columns that merge without separators on overflow), ORWLRR GRID (requires a preselected test list), ORWCV LAB (orders, not results). New mappings lab_graph_items / lab_graph_data carry M-source citations (ORWGAPI1.m LAB / ORWGAPI3.m LAB) verified against both the M code and live rows; ORWLRR INTERIM re-mapped honestly as the text blob lab_interim_report with most-recent-first date docs. VistaRpc::Lab rewritten (RpmsRpc::Lab delegates, keeping its capability gate); downstream Observation.from_lab_hashes consumes the same row keys, so no lakeraven-ehr production code changed. Third defect fixed en route: FilemanDateParser rejected FileMan time fractions with dropped trailing zeros (".15124" = 15:12:40, present in live VEHU data). Live: 5 structured results for DFN 100022 with parsed dates/ranges/flags; 90-day window correctly empty. CI run 29615083189 all green — live job 1016 runs / 0 failures / 0 skips including the new lab round-trip. Commits: vista-rpc 9fb040f, rpms-rpc 88dd2d5, lakeraven-ehr 21651ef (pushed). Matrix: M source verified 14 / 213. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. Commits vista-rpc@9fb040f, rpms-rpc@88dd2d5, lakeraven-ehr@21651ef verified; docs/rpcs.md regenerated with ORWGRPC pair; checkboxes 5/5; CI run 29615083189 all 3 jobs green.
