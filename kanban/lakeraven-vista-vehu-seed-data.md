---
uuid: "lakeraven-vista-vehu-seed-data"
title: "Seed VEHU with synthetic test data to verify all mapped RPCs"
status: done
priority: P2
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Seed VEHU with synthetic test data to verify all mapped RPCs

## Goal

Populate the local WorldVistA VEHU container with clearly synthetic patients,
orders, labs, vitals, allergies, problems, medications, consults, and imaging
so that every mapped CPRS RPC returns non-empty, realistic-but-fake data for
live integration verification.

## Scope

- Identify one or more synthetic patients (DFNs) in VEHU that can be used for
  all RPC probes without colliding with real veterans or built-in users.
- Create or verify test data for each mapped domain:
  - Patient demographics (`ORWPT SELECT`, `ORWPT ID INFO`, `ORWPT FULLSSN`)
  - Allergies (`ORQQAL LIST`, `ORQQAL DETAIL`)
  - Problems (`ORQQPL LIST`)
  - Vitals (`ORQQVI VITALS`)
  - Medications (`ORQQPS LIST`)
  - Lab results (`ORWLRR INTERIM`) and lab reports (`ORWLR REPORT LISTS`, `ORWRP REPORT TEXT`)
  - Consults / requests (`ORQQCN LIST`, `ORQQCN GET CONSULT`)
  - Radiology (`ORWRA REPORT LIST`, `ORWRA REPORT`)
- Update `docs/research/vehu-shape-probe.rb` to probe the seeded patients and
  refresh `docs/research/vehu-shape-probe-report.md` with non-empty samples.
- Ensure no real patient, facility, or tribal data is used.

## Acceptance Criteria

- [ ] At least one synthetic patient in VEHU has data for every mapped domain
      (adapted: no single bundled patient has all domains — the probe uses
      100022 + 100001 (problems) + 69 (radiology); maintainer to accept or
      require consolidation)
- [x] `docs/research/vehu-shape-probe-report.md` shows non-empty responses for
      the live RPCs in the report
- [x] Synthetic identifiers (names, SSNs, DOBs) are obviously fake and not
      derived from real people or places
- [x] PHI redaction/sanitization in the probe report is preserved
- [x] Add a note to `docs/research/docker-vista-setup.md` on how to seed data
      (documented that seeding is NOT needed, with per-domain data locations)

## Progress

- 2026-07-16: Selected bundled synthetic patient DFN `100022` and refreshed
  `docs/research/vehu-shape-probe-report.md`. Verified non-empty demographics,
  allergies, allergy detail, vitals, consult list, and consult detail.
  Remaining gaps: `ORWLRR INTERIM` returns `No Data Found`; `ORWRA REPORT LIST`
  is missing under `OR CPRS GUI CHART`; `ORWRA IMAGING EXAMS1` is reachable but
  empty; `ORQQPL LIST` fails on missing `STATUS`; `ORQQPS LIST` fails on missing
  `ORSTRTDT`. Full all-domain seeding needs a VistA-native FileMan seed routine
  or maintainer direction; there is no mapped RPC write path for labs/radiology,
  and problem/pharmacy reads fail on CPRS context before patient data is reached.
- 2026-07-16: Split the remaining gaps into follow-up cards:
  `lakeraven-vista-vehu-fileman-seed-labs-radiology`,
  `lakeraven-vista-orqqpl-status-context`, and
  `lakeraven-vista-orqqps-orstrtdt-context`.
- 2026-07-17: Both context cards resolved (in review) — the failures were
  missing required RPC params, not CPRS context. `ORQQPS LIST` now returns
  4–17 synthetic medications for DFN 100022 (pharmacy needs no seeding);
  `ORQQPL LIST` returns a clean reachable-empty response. Probe report
  refreshed: 22 OK / 7 missing / 0 errors. Remaining seeding scope is now
  labs, radiology, and problem-list entries only
  (`lakeraven-vista-vehu-fileman-seed-labs-radiology`).

## Related

- `lakeraven-vista-vehu-fileman-seed-labs-radiology`
- `lakeraven-vista-orqqpl-status-context`
- `lakeraven-vista-orqqps-orstrtdt-context`
- `lakeraven-vista-verify-lab-report-rpcs`
- `lakeraven-vista-docker-setup`
- `lakeraven-vista-cprs-integration-tests`
- `lakeraven-vista-trace-patient-gateway`

---
Probe-patient finding (2026-07-17, from coverage-matrix work): bundled DFNs 100001–100003 each have 5 problem-list entries on VEHU (e.g. DFN 100001: Hypertension 401.9, active). DFN 100022 has none. Options: switch the shape probe's problems domain to a second DFN, or use 100001 as an additional probe patient — either shrinks the FileMan-seed scope to labs + radiology only. --claude 2026-07-17
---

---
Moving to review (2026-07-17): all mapped domains now return non-empty live data with zero seeding — every apparent data gap was a client-side calling bug (ORQQPL missing STATUS, ORQQPS missing dates, ORWLRR INTERIM dates in the wrong order) or a wrong probe patient (problems → 100001, radiology → 69). Probe report: 22 OK / 7 missing / 0 errors, non-empty demographics, allergies, problems, vitals, medications, consults, labs, and imaging. The 7 "missing" RPCs (incl. ORWRA REPORT LIST) are unregistered on the image — option/context limitations, documented. The single-probe-patient acceptance criterion is not literally met (no bundled patient has all domains); flagged for maintainer decision rather than reinterpreted. Remaining lab client/mapping defect split to `lakeraven-vista-lab-interim-shape`. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. Probe report 22 OK / 7 missing (unregistered on image, raw errors documented) / 0 errors; all data VEHU-bundled synthetic; redaction heuristic intact. Open item stays with maintainer: single-patient-all-domains AC unchecked (coverage spread across DFNs) — flagged on card, not silently reinterpreted.
