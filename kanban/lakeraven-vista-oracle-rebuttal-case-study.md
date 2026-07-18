---
uuid: "lakeraven-vista-oracle-rebuttal-case-study"
title: "Publish VistA modernization case study (Oracle rebuttal)"
status: incoming
priority: P3
labels: ["kind:docs", "domain:interop", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Publish VistA modernization case study (Oracle rebuttal)

## Goal

Roadmap Strategic Metrics: a published case study demonstrating VistA can be
modernized through standards-based FHIR interfaces without replacing the
clinical core — the "prove Oracle wrong" deliverable.

## Scope

- Evidence base already available: verified RPC coverage with M-source
  citations, live VEHU CI (1016 tests against a real VistA image), US Core
  conformance validation, SMART-on-FHIR launch/refresh/introspection,
  PHI-safe audit logging, KIDS decision (no server-side install needed).
- Structure: problem (Oracle's claim + Congressional pressure), approach
  (FHIR-over-broker, stock RPCs only), evidence (CI runs, coverage matrix,
  conformance), limitations (honest: unregistered-RPC gaps, LOINC/ICD
  follow-ups), what's next (pilot).
- Publication venue is a maintainer decision (blog, conference talk, VistA
  community meeting).

## Acceptance Criteria

- [ ] Draft case study in `docs/` with every claim linked to verifiable evidence
- [ ] Limitations section honest and complete
- [ ] Maintainer review and publication decision recorded
- [ ] No PHI or real facility data

## Related

- `lakeraven-vista-integration-epic`
- `lakeraven-vista-pilot-deployment`
- `lakeraven-vista-compliance-docs`
