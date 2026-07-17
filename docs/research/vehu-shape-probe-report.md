# VEHU Shape Probe Report

- **Host:** `127.0.0.1:9430`
- **Context:** `OR CPRS GUI CHART`
- **Generated:** `2026-07-17T16:12:26-05:00`
- **Duration:** `14.45s`
- **Summary:** 22 OK, 7 missing, 0 errors

## Results by category

### User

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| XUS GET USER INFO | ok | 15 | 1 | `1` |
| ORWU USERINFO | ok | 1 | 29 | `1^[NAME]^3^1^1^3^0^9999^20^1^1^20^[NAME].[NAME].US^1043^240^1^1^^0^0^^1^1^500^^0...` |
| ORWU NEWPERS | ok | 44 | 3 | `11272^Access,New^- ^` |

### Patient

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORWPT LIST ALL | ok | 44 | 6 | `100841^[NAME] [NAME]^^^^[NAME] [NAME]` |
| ORWPT SELECT | ok | 1 | 17 | `[NAME]^M^2450407^666330008^8^[NAME]/[NAME]^[NAME]-7^A^0^3140115.123828^0^1^100^5...` |
| ORWPT ID INFO | ok | 1 | 10 | `666330008^2450407^M^Y^100^[NAME]/[NAME]^[NAME]-7^[NAME]^^[NAME]` |
| ORWPT FULLSSN | ok | 0 | 0 | `` |
| ORWPT DIEDON | ok | 1 | 1 | `0` |
| ORWPT APPTLST | ok | 0 | 0 | `` |

### Orders

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORQQAL LIST | ok | 7 | 4 | `638^STRAWBERRIES^^ITCHING,WATERING EYES` |
| ORQQAL DETAIL | ok | 9 | 1 | `    Causative agent: STRAWBERRIES` |
| ORQQPL LIST | ok | 5 | 16 | `733^Hypertension (ICD-9-CM 401.9)^A^401.9^3050407^3070410^NSC^^^^^ORQQPL DETAIL^...` |
| ORQQPL PROBLEM LIST | ok | 2 | 1 | `0` |

### Pharmacy

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORQQPS LIST | ok | 4 | 5 | `1448P;I^IBUPROFEN TAB^^PO^Q8H` |

### Vitals

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORQQVI VITALS | ok | 9 | 6 | `30226^T^98.6^3131210.143201^98.6 F^(37.0 C)^` |

### Consults

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORQQCN LIST | ok | 1 | 9 | `632^3150220.150604^dc^SOCIAL WORK ADMISSION^Consult^^SOCIAL WORK ADMISSION Cons^...` |
| ORQQCN GET CONSULT | ok | 1 | 24 | `3150220.1506^100022^38320^8^70^8^3150220.150604^^1617^1613^^1^6^1;PROGRAMMER,ONE...` |

### Reports

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORWRP TYPES | missing | - | - | `;Remote Procedure 'ORWRP TYPES' doesn't exist on the server.` |

### Labs

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORWLRR INTERIM | ok | 44 | 0 | `` |
| ORWLRR INTERIMS | ok | 44 | 0 | `` |
| ORWLRR CUMULATIVE | missing | - | - | `ARemote Procedure 'ORWLRR CUMULATIVE' doesn't exist on the server.` |
| ORWLRR LAB REPORT | missing | - | - | `ARemote Procedure 'ORWLRR LAB REPORT' doesn't exist on the server.` |
| ORWLRR LAB REPORTS | missing | - | - | `BRemote Procedure 'ORWLRR LAB REPORTS' doesn't exist on the server.` |
| ORWLR REPORT LISTS | ok | 48 | 1 | `[REPORT LIST]` |
| ORWLR REPORT TEXT | missing | - | - | `ARemote Procedure 'ORWLR REPORT TEXT' doesn't exist on the server.` |
| ORWRP REPORT TEXT | ok | 1 | 1 | `Report ID is Missing.` |
| ORWRP GET REPORT | missing | - | - | `@Remote Procedure 'ORWRP GET REPORT' doesn't exist on the server.` |

### Radiology

| RPC | Status | Lines | Pieces | Sample |
|-----|--------|-------|--------|--------|
| ORWRA REPORT LIST | missing | - | - | `ARemote Procedure 'ORWRA REPORT LIST' doesn't exist on the server.` |
| ORWRA IMAGING EXAMS1 | ok | 3 | 15 | `CAMP MASTER;500^6829379.8451-1^3170620.1548^ABDOMEN 1 VIEW^166^Verified^Y^1031^9...` |

## Interpretation notes

- **Missing RPCs** are not registered to the `OR CPRS GUI CHART` option on this VEHU image.
  They may be available under a different option or in a different VistA/RPMS build.
- **Error responses** may indicate missing parameters, missing data, or insufficient
  context. They do not necessarily mean the RPC does not exist.
- **Sample values** are redacted with a coarse heuristic (`[NAME]` replaces uppercase
  alphabetic runs) to avoid embedding synthetic-but-person-like strings in the repo.
- This probe validates RPC reachability and rough delimited shape only. It does not
  prove field-level equivalence between VA and IHS FileMan data dictionaries.

## References

- `docs/research/va-vs-ihs-fileman-structures.md`
- `docs/research/docker-vista-setup.md`
