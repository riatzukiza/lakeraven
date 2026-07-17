# VA VistA vs IHS RPMS FileMan Structure Comparison

**Scope:** Patient, user, order, location, and pharmacy files used by the
`lakeraven-ehr` mapping layer. The goal is to flag where a single
`VistaRpc::DataMapper` mapping cannot safely serve both VA and IHS backends.

**Assumption:** Both systems share VA FileMan as the database layer and use the
same file numbers for VA-distributed packages (Kernel, Pharmacy, Order Entry,
etc.). IHS adds its own files in the `9000000+` and `9999999.*` namespaces.
Divergence is therefore mostly *additive* rather than *renamed*.

## Sources

- VA FileMan 22.2 manuals (VA VDL): `www.va.gov/vdl/documents/Infrastructure/Fileman/`
- WorldVistA ViViaN data dictionary pages: `vivian.worldvista.org/dox/`
- IHS RPMS Patient Dictionaries (AUPN): `www.ihs.gov/RPMS/PackageDocs/AUPN/aupn991t.pdf`
- IHS RPMS AUT (IHS pointer/reference) dictionaries: `www.ihs.gov/rpms/packagedocs/AUT/aut_981t.pdf`
- Sam Habiel, “RPMS and VISTA: Can they be converged?”: `smh101.com/articles/rpms_vista_convergence.html`
- Sam Habiel, “History of RPMS”: `smh101.com/articles/Hx_RPMS_final.html`
- IHS FileMan training materials: `www.ihs.gov/rpms/training/course-materials/`

All examples below use clearly synthetic identifiers (`DEMO HOSPITAL`, `2013`,
etc.). No real patient, facility, or tribal data is used.

---

## 1. Patient / Demographics

### VA

| File | Global | Role |
|------|--------|------|
| VA PATIENT | `^DPT(` | Primary demographics file. Stores name, DOB, SSN, sex, address, marital status, service history, etc. |

Key fields from VA FileMan condensed DD examples and ViViaN:

- `.01` NAME — `LAST,FIRST MIDDLE SUFFIX` format, uppercase, free text.
- `.09` SOCIAL SECURITY NUMBER — VA uses SSN as a primary identifier.
- `.02` SEX, `.03` DATE OF BIRTH, `.05` MARITAL STATUS, `.06` RELIGION, `.07`
  OCCUPATION, `.08` EMPLOYER, etc.
- `1901` VETERAN?, `.301` SERVICE CONNECTED?, service-history multiples.
- `2.01` ALIAS (sub-file), with alias SSN and name-components pointer.

### IHS

| File | Global | Role |
|------|--------|------|
| VA PATIENT | `^DPT(` | Still present and required. IHS adds a post-selection action (`D ^AUPNPAT`) and changes the lookup routine to `AUPNLK`. The master file screen omits merged patients. |
| PATIENT/IHS | `^AUPNPAT(` | **Primary IHS patient file (#9000001).** The `.01` NAME field is a DINUM pointer back to `^DPT(`. Fields in common with VA are computed references; IHS-specific fields live here. |

IHS-specific fields in `^AUPNPAT(` (from AUPN 991t documentation):

- `.02` DATE ESTABLISHED
- `.03` DATE OF LAST REG. UPDATE
- `.04` OUTPT MED/RR RELEASE DATE
- `.05` MED/RR RELEASE REVOKED DATE
- `.06` PCIS ID NO.
- `.07` TRIBAL ENROLLMENT NO.
- `.08` MFI MEDICAL
- `.09` CHS TRIBAL AFFILIATION (pointer)
- `.13` BLOOD TYPE
- `.14` PRIMARY CARE PROVIDER (pointer)
- `.15` CHS TX DATE
- `1201` LOCATION OF HOME (word-processing sub-file `9000001.12`)
- `1301` ADDITIONAL REGISTRATION INFO (sub-file `9000001.13`)
- `1401` REMARKS (sub-file `9000001.14`)
- `1501` ALERTS (sub-file `9000001.15`)
- `4101` HEALTH RECORD NO. (multiple `9000001.41`) — IHS uses a 6-character
  health record identifier, while VA uses the SSN (up to 10 characters).

### Mapping Implications

- `Patient#mrn` cannot be sourced from the same field in both systems. In VA,
  the SSN lives in `^DPT(D0,0)` piece 9. In IHS, the chart/health record number
  lives in `^AUPNPAT(D0,4101,…)` and the SSN is also available in `^DPT`.
- Tribal enrollment, CHS affiliation, blood type, and primary care provider are
  IHS-only and must be guarded by backend detection (`backend: :rpms`).
- The name lookup path differs: VA uses `DPTLK`, IHS uses `AUPNLK`. Any adapter
  code that calls lookup routines directly must branch.
- **No PHI** should be persisted in the adapter; identifiers must be resolved to
  `*_token` values in memory per Corvid constraints.

---

## 2. User / New Person

### VA

| File | Global | Role |
|------|--------|------|
| NEW PERSON | `^VA(200,` | All users, providers, and service accounts. Access/verify codes, security keys, mail box, person class, etc. |

Key fields from VA Kernel documentation and FileMan 22.2 manual table references:

- `.01` NAME — standardized name components pointer.
- `.111` STREET ADDRESS, `.112` STREET ADDRESS 2, `.114` CITY, `.115` STATE, `.116` ZIP, etc.
- `20` DISUSER, `7` DISUSER DATE, `200` PERSON CLASS, `201` PROVIDER KEY.
- `51` SECURITY KEYS (multiple).
- Access/Verify codes stored in `^VA(200,D0,.1)` and related nodes.

### IHS

The NEW PERSON file is part of the Kernel/VA infrastructure and is kept largely
unmodified in RPMS (Sam Habiel notes that RPMS infrastructure stays “very
close to all the VISTA infrastructure packages”). The PDM technical manual
lists NEW PERSON (#200) as an external dependency with partial DD, indicating it
is shared rather than forked.

No IHS-specific primary user file analogous to `^AUPNPAT` was found in the
searched documentation. IHS may add local fields or use additional files for
provider-specific data, but core user identification, keys, and access/verify
codes remain in `^VA(200,`.

### Mapping Implications

- `Practitioner` mappings can likely share the same `^VA(200,` field set for
  both VA and IHS. Any divergence would be in local field additions, not in the
  core `.01` NAME or provider-key fields.
- Verify on a real IHS test container before assuming identical security-key
  enumerations.

---

## 3. Orders / Order Entry

### VA

| File | Global | Role |
|------|--------|------|
| ORDER | `^OR(100,` | Order Entry file. Stores order status, start/stop dates, ordering provider, order text, action history, etc. |

Key concepts from Order Entry/PROTOCOL DIFROM documentation:

- `^OR(100,` is the central order file.
- Orderable items are resolved via `^ORD(101.43,` and protocols via `^ORD(101,`.
- Status, start, stop, and action fields are package-specific.

### IHS

The same ORDER file (#100) and `^OR(100,` global are used in IHS. The IHS
FileMan training screenshot shows:

```
^OR(100,0)="ORDER^100I^1535269^1524209"
```

Order Entry is a VA package adopted by IHS. The main divergence is not in the
core file structure but in downstream consumers: IHS PCC stores visit-related data
in PCC visit files (`^AUPNVSIT`, V-files) whereas VA PCE divides visits into
sub-visits. This affects how order outcomes are linked to encounters, not the
order fields themselves.

### Mapping Implications

- `ServiceRequest`/`MedicationRequest` mappings can use the same `^OR(100,`
  fields for status and order text on both backends.
- Linking an order to a clinical encounter must branch: IHS uses PCC visit
  files; VA uses PCE/visit. This is outside the current order-file scope.

---

## 4. Hospital Location

### VA / IHS Shared

| File | Global | Role |
|------|--------|------|
| HOSPITAL LOCATION | `^SC(` | Clinics, wards, operating rooms, etc. |

Key fields from IHS lab training and FileMan basics:

- `.01` NAME — e.g. `DEMO CLINIC`.
- `1` ABBREVIATION.
- `2` TYPE — e.g. `CLINIC`.
- `2.1` TYPE EXTENSION.
- `3` INSTITUTION (pointer to INSTITUTION file #4).
- `3.5` DIVISION.
- `44` STOP CODE NUMBER.

IHS lab documentation explicitly warns that if the INSTITUTION field in the
Hospital Location file (#44) has no entry, a V lab error occurs. This implies
the file structure is the same but IHS sites rely heavily on the INSTITUTION
field for divisional routing.

### Mapping Implications

- `Location` mappings can likely share the same `^SC(` field set.
- IHS-specific location dictionaries exist in `^AUTTLOC(` (LOCATION, #9999999.06)
  and may carry ASUFAC, AREA, SERVICE UNIT, and tribal location codes. These are
  reference files, not replacements for `^SC(`.
- If the adapter needs to expose tribal location identifiers, it must read
  `^AUTTLOC(` in addition to `^SC(`.

---

## 5. Pharmacy / Prescription

### VA / IHS Shared

| File | Global | Role |
|------|--------|------|
| DRUG | `^PSDRUG(` or `^DRUG(` | Formulary items. |
| PRESCRIPTION | `^PSRX(` | Outpatient prescriptions. |
| PHARMACY PATIENT | `^PS(55,` | Patient pharmacy profile. |

Key PRESCRIPTION (#52) fields from VA PSO52API ICR documentation:

- `.01` RX #
- `2` PATIENT (pointer to VA PATIENT #2)
- `3` DATE PRESCRIPTION WRITTEN
- `4` ISSUE DATE
- `5` EXPIRATION DATE
- `6` DRUG (pointer to DRUG #50)
- `7` PROVIDER (pointer to NEW PERSON #200)
- `8` RX STATUS
- `17` SIG

IHS pharmacy FileMan training explicitly lists the same files:

> Medication entries are contained in the DRUG (#50) file. Prescription entries
> are contained in the PRESCRIPTION (#52) file. Patient notes are contained in
> the TIU DOCUMENT (#8925) file.

The example diagram shows:

- PRESCRIPTION RX #8461718 → PATIENT: VA PATIENT (#2) → DRUG: DRUG (#50) →
  PROVIDER: NEW PERSON (#200)

### Mapping Implications

- `MedicationRequest` and `MedicationDispense` mappings can use the same
  `^PSRX(` / `^PS(55,` structure on both backends for outpatient medications.
- IHS has additional pharmacy-specific files (e.g. APSP intervention files in the
  `9009032.*` namespace and local lab ask-at-order files). These are not needed
  for core prescription mapping but may be needed for clinical-decision support
  later.
- Inpatient pharmacy (unit dose / IV) was ported from VA to RPMS; the same file
  numbers (52.6, 52.7, 55, etc.) are used.

---

## 6. Summary of Divergences Relevant to `lakeraven-ehr`

| Area | VA | IHS | Needs Backend Branch? |
|------|-----|-----|----------------------|
| Patient primary file | `^DPT(` (#2) | `^DPT(` + `^AUPNPAT(` (#9000001) | **Yes** for IHS-only identifiers and tribal fields |
| Patient identifier | SSN in `^DPT` piece 9 | Health record number in `^AUPNPAT` `4101` multiple; SSN also in `^DPT` | **Yes** for MRN source |
| Patient lookup | `DPTLK` | `AUPNLK` | Only if adapter calls FileMan lookup directly |
| User / New Person | `^VA(200,` | `^VA(200,` (same) | No for core fields |
| Orders | `^OR(100,` | `^OR(100,` | No for core order fields; yes for encounter linkage |
| Hospital Location | `^SC(` (#44) | `^SC(` (#44) + `^AUTTLOC(` reference | No for core location; yes for IHS location codes |
| Prescription | `^PSRX(` (#52) | `^PSRX(` (#52) | No for outpatient prescriptions |
| Visit / Encounter | PCE / VA Visit (#9000010) | PCC Visit (`^AUPNVSIT`) and V-files | **Yes** (future work) |

---

## 7. Recommendations

1. Keep `VistaRpc::DataMapper` mappings backend-agnostic for files that are
   truly shared: `^VA(200,`, `^OR(100,`, `^SC(`, `^PSRX(`, and the demographic
   subset of `^DPT(` (name, DOB, sex, SSN).
2. Introduce `backend: :rpms` mappings for IHS additive files: `^AUPNPAT(` for
   tribal enrollment, health record number, CHS affiliation, and primary care
   provider; `^AUTTLOC(` for tribal location identifiers.
3. Never persist raw `^DPT` or `^AUPNPAT` identifiers in Corvid; resolve them to
   `*_token` values in the adapter/vault boundary.
4. Validate the shared-field assumption against a live IHS RPMS container once
   one is available; the IHS documentation is consistent but not a substitute for
   runtime inspection.

---

*Last updated: 2026-07-15*
