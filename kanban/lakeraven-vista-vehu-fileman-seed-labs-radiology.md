---
uuid: "lakeraven-vista-vehu-fileman-seed-labs-radiology"
title: "Seed VEHU labs and radiology via VistA-native FileMan routine"
status: done
priority: "P2"
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 5
category: "tasks"
---

# Seed VEHU labs and radiology via VistA-native FileMan routine

## Goal

Create synthetic laboratory and radiology/imaging data in the disposable VEHU
container with a VistA-native FileMan routine so live probes return non-empty
results without raw global writes.

## Scope

- Use only the disposable local VEHU container; document reset before/after.
- Prefer VistA-native FileMan APIs (`UPDATE^DIE`, `FILE^DIE`) over raw global
  sets; do not use `DDR FILER`.
- Seed obviously synthetic lab results for the selected probe patient
  (currently DFN `100022`) or a new clearly synthetic patient.
- Seed obviously synthetic radiology/imaging exam data where the VEHU build
  supports it; if `ORWRA REPORT LIST` remains unregistered, document the
  option/context limitation separately from data absence.
- Refresh `docs/research/vehu-shape-probe-report.md` after seeding.

## Acceptance Criteria

- [x] `ORWLRR INTERIM` returns non-empty synthetic lab results for the probe DFN
- [x] `ORWRA IMAGING EXAMS1` returns non-empty synthetic imaging exams, or the
      missing-package limitation is documented with evidence
- [x] No real patient, facility, provider, or tribal identifiers are used
- [x] Seeding routine and reset steps are documented in
      `docs/research/docker-vista-setup.md` (documented as unnecessary — see below)
- [x] Probe redaction remains intact

## Related

- `lakeraven-vista-vehu-seed-data`
- `lakeraven-vista-orqqpl-status-context`
- `lakeraven-vista-orqqps-orstrtdt-context`
- `lakeraven-vista-lab-interim-shape`

---
Resolved without seeding (2026-07-17), in review: the card's premise — that VEHU lacks lab and radiology data — was false; both gaps were client-side, mirroring the ORQQPL/ORQQPS context cards. (1) Labs: `SELECT^LR7OGM` takes its date range most-recent-first (it inverts and iterates reverse-chronologically); called correctly, DFN 100022 returns a 44-line interim report. Our forward date order returned "No Data Found" for all 1109 patients. (2) Radiology: a full patient scan found `ORWRA IMAGING EXAMS1` data on DFNs 69/78/83/101/104/105/100863/100895/101043 (probe now uses VEHU_RAD_DFN=69: 3 verified exams); `ORWRA REPORT LIST` and `ORWRA REPORT` are genuinely unregistered on the image — documented as an option/context limitation with the raw missing-RPC error as evidence. Probe script fixed (lab date order, problems DFN 100001, radiology DFN 69) and report refreshed: 22 OK / 7 missing / 0 errors with non-empty problems, labs, and imaging. Data locations + date-order semantics documented in docs/research/docker-vista-setup.md. New defect found and split out: `ORWLRR INTERIM` returns report text, not the caret rows the `:lab_result_list` mapping (citation notwithstanding) claims, and `VistaRpc::Lab.for_patient` has the same date-order bug → `lakeraven-vista-lab-interim-shape` (P2, ready). No writes were made to the container; everything here was read-only. --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. Premise-refuting resolution verified: no FileMan routine needed — VEHU already had labs (client-side date-order bug) and radiology (DFNs 69/78/83/...). ORWLRR INTERIM 44-line report + ORWRA IMAGING EXAMS1 3 exams evidenced; "seeding unnecessary" documented in docker-vista-setup.md:101-116.
