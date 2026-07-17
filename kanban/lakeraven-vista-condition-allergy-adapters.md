---
uuid: "lakeraven-vista-condition-allergy-adapters"
title: "Implement VistA FHIR Condition and AllergyIntolerance adapters"
status: done
priority: P2
labels: ["kind:feature", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Implement VistA FHIR Condition and AllergyIntolerance adapters

## Goal

Make `lakeraven-ehr` return valid FHIR R4 Condition and AllergyIntolerance
resources from a VA VistA backend.

## Scope

- Consume `VistaRpc::DataMapper` problem list (`ORQQPL LIST`) and allergy list
  (`ORQQAL LIST`) mappings.
- Map VistA problems to FHIR Condition.
- Map VistA allergies to FHIR AllergyIntolerance.
- Add US Core validation for both resource types.
- Add hermetic tests using `MockClient` with synthetic data.

## Acceptance Criteria

- [x] `Condition` resource valid against US Core Condition profile
- [x] `AllergyIntolerance` resource valid against US Core AllergyIntolerance profile
- [x] Search/read paths tested with `MockClient`
- [x] Synthetic fixtures only
- [x] Adapter respects backend abstraction config
- [x] `lakeraven-ehr` test suite passes

## Related

- `lakeraven-vista-extend-backend-abstraction`
- `lakeraven-vista-config-api`
- `lakeraven-vista-us-core-validation`
- `lakeraven-vista-map-orqqal`
- `lakeraven-vista-map-orwpt`

---
Completed (2026-07-17), in review. Implementation: `VistaRpc::Problem`/`VistaRpc::Allergy` read APIs (ORQQPL LIST with required STATUS param, ORQQAL LIST; both filter blank-IEN sentinel rows); `Backend#problem_api`/`#allergy_api` resolve per configured backend and the Condition/AllergyIntolerance gateways read through them; `Condition.fhir_for_patient` and `AllergyIntolerance.fhir_for_patient` adapt rows to US Core resources with conditional profile claims (Observation pattern); UsCoreValidator gained Condition + AllergyIntolerance branches; FHIR controllers now serve adapter-built resources instead of raw RPC row hashes. Found and fixed en route: the `allergy_list` mapping's field order was wrong despite its M-source citation — live VEHU rows and the LIST^ORQQAL code show `ALLERGY_IEN^ALLERGEN^SEVERITY^REACTIONS` while the routine's own header comment (which the mapping copied) claims allergen-first. Live verification: VistaRpc::Problem returns 5 correctly-labeled problems for DFN 100001; VistaRpc::Allergy returns 7 correctly-labeled allergies for DFN 100022. Commits: vista-rpc 25dc43c, rpms-rpc 7975bdb, lakeraven-ehr 0cc5c52 (all pushed to riatzukiza/vista-support). Suites: vista-rpc 135/0, rpms-rpc 1007/0, lakeraven-ehr 2801/0; rubocop clean on changed rpms-rpc/lakeraven-ehr files. Unresolved for maintainer: (1) icd_code coding system is claimed as ICD-10-CM from mapping metadata but VEHU data is ICD-9 — the wire row's coding-system piece (16) should be mapped and drive code.coding.system; (2) VistA-side problem writes (ORQQPL ADD SAVE et al.) are not wired — ConditionGateway writes remain RPMS-only (BGOPROB*). --claude 2026-07-17
---

---
Skeptic review (2026-07-17): PASS → done. Commit lakeraven-ehr@0cc5c52 + vista-rpc@25dc43c + rpms-rpc@7975bdb verified; engine suite 2801 runs/0 failures; targeted 124/0; AC 6/6; fixtures clearly synthetic. Follow-up noted: icd_code coding system (ORQQPL LIST piece 16) unmapped — new card lakeraven-vista-icd-coding-system.
