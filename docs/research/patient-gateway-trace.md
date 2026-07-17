---
title: "Trace: PatientGateway.find end-to-end data flow"
status: "validated"
version: "0.2.0"
description: "Input/output contract for PatientGateway.find from DFN to FHIR Patient."
repo: "lakeraven-ehr"
---

# Trace: `PatientGateway.find` end-to-end data flow

## Entry point

`Lakeraven::EHR::PatientGateway.find(dfn)`

- File: `app/gateways/lakeraven/ehr/patient_gateway.rb`
- Input: `dfn` (internal VistA/RPMS Data File Number, integer-ish)
- Output: `Lakeraven::EHR::Patient` model instance or `nil`

## Call chain

```text
PatientGateway.find(dfn)
  └─ RpmsRpc::Patient.find(dfn.to_i)
       └─ DataMapper.patient_select.fetch_one(dfn.to_s, extras: { dfn: dfn.to_i })
            ├─ RPC: "ORWPT SELECT"
            ├─ Wire format: NAME^SEX^DOB^SSN^...
            └─ Returns: { name, sex, dob, ssn, age, dfn }
       └─ DataMapper.patient_id_info.fetch_one(dfn.to_s)
            ├─ RPC: "ORWPT ID INFO"
            ├─ Wire format: SSN^DOB^SEX^RACE_CODE^^SITE_IEN^^NAME
            └─ Returns: { ssn, dob, sex, race_code, site_ien, name }
       └─ attrs.merge!(extended) → combined hash
  └─ PatientGateway.build_patient(attrs)
       └─ Patient.new(**attrs.slice(*Patient.attribute_names))
```

## Field mapping

| VistA / RPMS source | DataMapper key | `Patient` attribute | Notes |
|---|---|---|---|
| ORWPT SELECT [0] | `:name` | `name` | "LAST,FIRST" format |
| ORWPT SELECT [1] | `:sex` | `sex` | "M" / "F" / ... |
| ORWPT SELECT [2] | `:dob` | `dob`, `born_on`, `birth_date` | FileMan date parsed to `Date` |
| ORWPT SELECT [3] | `:ssn` | `ssn` | Raw string |
| ORWPT SELECT [14] | `:age` | `age` | Integer |
| ORWPT ID INFO [3] | `:race_code` | `race_code` | IHS single-letter code |
| ORWPT ID INFO [5] | `:site_ien` | `site_ien` | Integer |
| extras | `:dfn` | `dfn` | Passed in by gateway |

## FHIR serialization

`Patient#to_fhir` calls `Lakeraven::EHR::FHIR::PatientSerializer.call(self)`.

Key FHIR fields produced:

| `Patient` attribute | FHIR field | Notes |
|---|---|---|
| `dfn` | `id` | Used as Patient logical id |
| `name` | `name[0]` | Split on `,` into family/given |
| `sex` | `gender` | "M" → "male", "F" → "female", else "unknown" |
| `dob` | `birthDate` | ISO8601 date |
| `ssn` | `identifier[system=us-ssn]` | Only if present |
| `address_line1`, `city`, `state`, `zip_code` | `address` | Only if present |
| `phone` | `telecom` | Only if present |
| `race` | `extension[us-core-race]` | Mapped to CDC codes |
| `tribal_enrollment_number` | `extension[tribal-affiliation]` | Only if present |

## Backend abstraction impact

To make this work with stock VistA as well as RPMS, the only change needed at the gateway layer is the namespace of the symbolic API:

- RPMS: `RpmsRpc::Patient.find(dfn)` (current)
- VistA: `VistaRpc::Patient.find(dfn)` (target)

Both APIs should return the same field contract (`name`, `sex`, `dob`, `ssn`, `age`, `race_code`, `site_ien`, `dfn`). The `PatientGateway` can then be configured with a backend adapter that resolves either `RpmsRpc::Patient` or `VistaRpc::Patient`.

## Notes

- The `Patient` model is ActiveModel-based; no database tables are involved.
- The gateway uses `dfn.to_i` at call sites, so string params are tolerated.
- `PatientGateway.build_patient` slices the returned hash to avoid `UnknownAttributeError` on extra fields.
- No PHI is persisted; the model holds in-memory attributes only for the duration of the request.

## Validation addendum (2026-07-16)

Re-verified against `vista-support` (lakeraven-ehr commit `c1c5ac8`). The
abstraction predicted above is now implemented exactly as described:

- `PatientGateway.find(dfn)` now calls `backend.patient_api.find(dfn.to_i)`,
  where `backend` is `Lakeraven::EHR::Backend.current` (resolves
  `RpmsRpc::Patient` or `VistaRpc::Patient` per `configuration.backend`,
  defaulting to `:rpms`). See ADR 0002 (Accepted).
- Both symbolic APIs return the same field contract; VistA-specific behavior
  is limited to `brief_header` returning `nil` (IHS-only chart banner).
- Hermetic coverage: `test/gateways/lakeraven/ehr/patient_gateway_vista_test.rb`
  asserts the VistA path including US Core race/birthsex extensions.
- All examples above use synthetic identifiers only.

## References

- `lakeraven-ehr/app/gateways/lakeraven/ehr/patient_gateway.rb`
- `rpms-rpc/lib/rpms_rpc/api/patient.rb`
- `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb` (patient_select, patient_id_info)
- `lakeraven-ehr/app/models/lakeraven/ehr/patient.rb`
- `lakeraven-ehr/app/services/lakeraven/ehr/fhir/patient_serializer.rb`
- `lakeraven-ehr/app/controllers/lakeraven/ehr/patients_controller.rb`
