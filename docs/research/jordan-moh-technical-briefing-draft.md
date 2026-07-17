---
title: "Jordan MoH / USTDA Technical Briefing (DRAFT)"
status: "draft"
version: "0.1.0"
description: "Briefing outline for USTDA / Jordan MoH conversations: what SMART-on-FHIR adds to Hakeem, US Core conformance posture, and pilot proposal shape. Internal draft for maintainer (Kimball) review."
derived_from:
  - "kanban/SPEC-ROADMAP.md (Phase 4)"
  - "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
  - "docs/inbox/collaboration-proposal.md"
  - "docs/research/hakeem-deployment-guide-draft.md"
---

> **DRAFT — NOT FOR EXTERNAL DISTRIBUTION.**
> Internal working draft prepared for maintainer (Kimball Bighorse) review. This
> is talking-point material, not a proposal of record. It makes **no
> commitment, no certification claim, and no invented metric.** Every external
> figure is cited to its source. Sections marked **[UNCERTAIN]** or **[ASK]**
> are open questions for the maintainer or for MoH/EHS, not settled positions.
> Do not send to USTDA or Jordan MoH without Kimball's explicit approval.

# Jordan MoH / USTDA Technical Briefing (DRAFT)

**Audience:** USTDA facilitators and Jordan Ministry of Health / EHS technical
stakeholders.
**One-line frame:** *Keep Hakeem's proven VistA clinical core; add a
standards-based SMART-on-FHIR interface so modern apps and partners can
interoperate with it — without replacing anything.*

---

## Slide / Section 1 — The Premise

- Hakeem is a large, working national EHR built on **VistA**, run by **EHS**,
  covering **260+ facilities and 7M+ patient records** (USTDA, June 2024).[^ustda]
- The strategic question is **not** "replace Hakeem." It is: *how does Hakeem
  interoperate with modern clinical apps, partners, and analytics on open
  standards?*
- Lake Raven's answer: a thin, open-source **FHIR R4 facade** in front of VistA.
  The clinical system of record stays exactly where it is.

**Talking point:** modernization by interface, not by rip-and-replace. This is
the same argument the open-VistA community makes against wholesale EHR
replacement.

---

## Slide / Section 2 — What SMART-on-FHIR Adds to Hakeem

SMART-on-FHIR is two open standards working together:

- **FHIR R4** — a standard data model + REST API for clinical resources
  (`Patient`, `Observation`, `Condition`, `MedicationRequest`, …).
- **SMART App Launch** — a standard OAuth2 profile so third-party apps launch
  against the EHR with scoped, auditable authorization (current published
  version **2.2.0**).[^smart]

What that gives Hakeem, concretely:

| Capability | What it means for Hakeem |
|---|---|
| **App ecosystem** | Any SMART-compliant clinical app (dashboards, decision support, patient-facing tools) can run against Hakeem without custom point-to-point integration. |
| **Standard partner integration** | Cancer center, university hospital, or MoH analytics can pull data via one documented API instead of bespoke exports. |
| **Scoped, auditable access** | OAuth2 scopes (`patient/*.read`, `user/*.read`) + launch context + audit logging, instead of broad database access. |
| **Portability / no lock-in** | Open standards + open source; not tied to one commercial FHIR server vendor. |
| **Preserves the clinical core** | The facade reads VistA over its existing RPC broker; VistA remains the source of truth. |

**Evidence it is feasible on VistA:** the US VA has run SMART-on-FHIR apps on
VistA (e.g. a COVID-19 patient-manager pilot) — real-time FHIR R4 access,
standard SMART launch, decision-support tools integrating **without EHR
replacement.**[^himss] Lake Raven applies the same pattern to the same
underlying technology Hakeem runs.

---

## Slide / Section 3 — US Core Conformance Posture

**US Core** is the US national profile set on FHIR R4 (current published version
**9.0.0 / STU9**) that constrains base FHIR into required fields, terminologies,
and search parameters, and defines SMART obligations for servers.[^uscore]

Honest posture — where Lake Raven is:

- **Target, not certification.** The roadmap sets a goal of **100% US Core
  conformance for the resources it implements**, validated with the FHIR
  validator against US Core profiles.[^roadmap] That is an engineering target
  for implemented resources, **not** an ONC certification, and this briefing
  must not imply certification.
- **Resources first in line:** `Patient` and `Practitioner`, then
  `Observation` (vitals), `Condition`/`AllergyIntolerance` — read paths, mapped
  from VistA files via the DataMapper layer.[^roadmap]
- **Profile obligations:** US Core Patient requires the race, ethnicity, and
  birthsex extensions and specific search parameters; these are explicit
  acceptance criteria in the roadmap.[^roadmap]
- **Jordan context caveat.** US Core is a *United States* realm profile. For a
  Jordan deployment, US Core is a **strong, well-tooled baseline for
  conformance and validation**, but MoH may want a Jordan-specific profile
  (identifiers keyed to the national ID, local value sets, Arabic display).
  **[ASK]** Does MoH/EHS want strict US Core, or US Core as a base with a
  Jordan realm overlay? This is a governance/standards decision, not ours to
  make.

---

## Slide / Section 4 — Architecture at a Glance

```text
  SMART app  ──OAuth2 (SMART App Launch 2.2)──►  lakeraven-ehr
  (dashboard,                                    (FHIR R4 facade,
   partner system)  ◄──── FHIR R4 resources ───   US Core profiles,
                                                   PHI audit logging)
                                                        │
                                    backend abstraction │ (ADR 0002, :vista)
                                                        ▼
                                                    vista-rpc
                                          (VistA XWB RPC broker client)
                                                        │  TCP (private/VPN)
                                                        ▼
                                        Hakeem VistA on YottaDB (EHS)
                                        — unchanged system of record —
```

Key point for a technical audience: the **only** new externally reachable
surface is the SMART OAuth2 + FHIR endpoint. The VistA broker connection stays
private. See `docs/research/hakeem-deployment-guide-draft.md` for the full
deployment topology, credential handling, and network prerequisites.

---

## Slide / Section 5 — Pilot Proposal Shape

Framed in Lake Raven's "make haste slowly / smallest durable evidence"
posture.[^collab] A pilot is bounded and read-only first.

**Proposed pilot scope (illustrative — for discussion, not a commitment):**

1. **Read-only, small resource set.** `Patient` + `Practitioner` (+ vitals) over
   FHIR R4, US-Core-validated, from a **test / synthetic** Hakeem-compatible
   instance — no production PHI in the first slice.
2. **One reference SMART app** launching against the facade to demonstrate the
   app-ecosystem value end-to-end.
3. **Conformance evidence.** US Core validator output for the implemented
   resources; SMART launch demonstrated against a test authorization server.
4. **PHI + audit demonstration.** Show PhiSanitizer redaction and access audit
   logging on synthetic data.
5. **Governance checkpoint** before any production data: data residency,
   service-account scope, approved connectivity, and MoH/EHS sign-off.

**What we would need from EHS / MoH (the [ASK] list):**

- Access to a Hakeem-compatible **test** instance (or confirmation that
  WorldVistA/YottaDB is a faithful enough stand-in).
- The catalog of any **Hakeem-specific RPC / FileMan divergences** from stock
  VistA.
- Approved **network connectivity** method and a **read-only service account**.
- The **profiling decision** (US Core vs. Jordan realm overlay).
- The **governance boundary**: data residency, retention, consent, and who owns
  stewardship of exchanged data.

**What we are *not* proposing:** replacing Hakeem, write-back/order entry in the
pilot, moving PHI out of Jordan, an AI layer, or any certification claim.

---

## Known vs. Uncertain (for the maintainer)

**Known / grounded**

- Hakeem = VistA on YottaDB, run by EHS; 260+ facilities, 7M+ records
  (USTDA 2024).[^ustda][^yottadb]
- SMART-on-FHIR runs on VistA in production elsewhere (VA pilots).[^himss]
- Current standard versions: SMART App Launch 2.2.0; US Core 9.0.0 (STU9),
  FHIR R4.[^smart][^uscore]
- Lake Raven has the backend abstraction and PHI machinery to target a `:vista`
  backend.[^roadmap]

**Uncertain / ASK before external use**

- Facility count 462 (internal roadmap) vs. 260+ (USTDA) — use USTDA; confirm
  provenance of 462.
- US Core vs. Jordan-specific profiling — MoH/EHS decision.
- Whether USTDA's active engagement is with *this* stack or purely with EHS —
  **[ASK Kimball]**; do not imply an existing USTDA relationship with Lake Raven.
- Hakeem RPC/FileMan divergences and YottaDB broker quirks — not yet verified.
- All governance/data-residency questions.

## References

[^ustda]: USTDA, "USTDA Partners with Jordan to Digitize, Expand Healthcare Services" (2024-06-12; 260+ facilities, 7M+ records; earlier 2010 feasibility study). https://www.ustda.gov/ustda-partners-with-jordan-to-digitize-expand-healthcare-services/
[^yottadb]: YottaDB, "Electronic Health Solutions" success story (Hakeem VistA applications on YottaDB). https://yottadb.com/resources/success-stories/electronic-health-solutions/
[^smart]: HL7 SMART App Launch Implementation Guide (current published version 2.2.0). https://hl7.org/fhir/smart-app-launch/
[^uscore]: HL7 US Core Implementation Guide v9.0.0 (STU9) on FHIR R4, incl. SMART on FHIR obligations. https://hl7.org/fhir/us/core/
[^himss]: HIMSS, VA SMART-on-FHIR on VistA (COVID-19 Patient Manager) — real-time FHIR R4, SMART launch, CDS without EHR replacement (cited in the VistA Integration Roadmap). https://legacy.himss.org/sites/hde/files/handout-162-NEW_209.pdf
[^roadmap]: `kanban/SPEC-ROADMAP.md` and `docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md` — US Core conformance target, resource order, PHI audit, Phase 4.
[^collab]: `docs/inbox/collaboration-proposal.md` — "smallest contribution that creates durable shared evidence"; make haste slowly.
</content>
</invoke>
