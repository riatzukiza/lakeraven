---
title: "PHI Safety Contracts: Lake Raven / Corvid Agents"
status: "draft"
version: "0.1.0"
description: "Hard-stop PHI/tokenization constraints for any agent or contributor touching Lake Raven's Corvid repository."
derived_from:
  - "docs/notes/security/phi-safety-constraints-2026-07-10.md"
  - "docs/notes/dev/agents-task-taxonomy-state-machine-2026-07-10.md"
---

# PHI Safety Contracts: Lake Raven / Corvid Agents

## Non-Negotiable Rules

Any agent or contributor touching Corvid must treat these as hard-stop contracts:

1. **No PHI at rest.** Corvid stores no PHI at rest. No free-text clinical notes, names, DOBs, MRNs, reasons, or rationales in Corvid tables or fixtures.
2. **Tokenization only.** Use only the established `*_token` pattern for identity-bearing fields. Resolution belongs to the adapter/vault boundary and is in-memory only for the duration of a request.
3. **Sanitize all exceptions.** Every adapter exception must be sanitized via `Corvid.sanitize_phi(message)` before re-raising or logging. The default is fail-safe redact-all; do not change this default in tests.
4. **Synthetic fixtures only.** Test fixtures use clearly synthetic strings (`TEST PATIENT 001`, `MOCK NOTE 001`). Never use realistic-looking fake names or clinical narratives.
5. **Stop for uncertainty.** If a task's data classification, boundary, or consent/retention expectations are unclear, stop and request human direction. Do not infer an exception from nearby code.

## Authority Ordering

Governance, data stewardship, and the exchange contract come first. Technical redaction or model routing must remain downstream of authority and must not be presented as a substitute for consent, delegated authority, local policy, retention controls, auditability, and independent security/legal review.

## GovOne Context

GovOne's described pipeline—classify, redact, retrieve, route, generate, inspect, rehydrate—is a recognizable governance layer. For sensitive case data, it must remain downstream of authority and the exchange contract.

## Enforcement

An agent may not transition from planning to implementation if its proposed change violates, weakens, or leaves uncertainty about these contracts.

## References

- Corvid ADR 0003 — PHI tokenization: `https://github.com/lakeraven/corvid/blob/main/docs/adr/0003-phi-tokenization.md`
- Corvid `CONTRIBUTING.md` PHI rules: `https://github.com/lakeraven/corvid/blob/main/CONTRIBUTING.md`
- HHS HIPAA de-identification guidance: `https://www.hhs.gov/hipaa/for-professionals/special-topics/de-identification/index.html`
- Raw PHI safety notes: `docs/notes/security/phi-safety-constraints-2026-07-10.md`
- Workflow framework: `workflow-framework.md`
