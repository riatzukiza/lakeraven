---
uuid: "lakeraven-vista-compliance-docs"
title: "Write compliance documentation (HIPAA audit, ONC, clinical safety)"
status: incoming
priority: P3
labels: ["kind:docs", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Write compliance documentation (HIPAA audit, ONC, clinical safety)

## Goal

Close the roadmap §Compliance Documentation gap.

## Scope

- Security & privacy: PHI sanitization behavior (PhiSanitizer fail-safe
  defaults), audit-event model (what is logged, identifier hashing), HIPAA
  audit-trail requirement mapping, access control (Pundit + SMART scopes).
- Interoperability standards: FHIR R4 and US Core conformance claims with
  honest limits (validator is dependency-free/internal, not a Touchstone run);
  SMART-on-FHIR compliance state incl. the JWKS caveat; ONC certification
  considerations (out of scope vs future).
- Clinical safety: data-mapping validation approach, known limitations
  (e.g. LOINC-gated lab profiles, ICD coding-system follow-up), clinical
  decision support considerations, order-safety note (no order entry exists —
  say so).

## Acceptance Criteria

- [ ] Markdown doc(s) in `docs/` covering all three areas
- [ ] Every capability claim links to code or a test
- [ ] Known limitations enumerated honestly with links to follow-up cards
- [ ] No PHI or real facility data

## Related

- `lakeraven-vista-phi-audit`
- `lakeraven-vista-us-core-validation`
- `lakeraven-vista-icd-coding-system`
- `lakeraven-vista-smart-auth`
