---
title: "Hakeem Deployment Guide (DRAFT)"
status: "draft"
version: "0.1.0"
description: "Technical deployment architecture for lakeraven-ehr + vista-rpc against a Hakeem / YottaDB VistA backend. Internal draft for maintainer (Kimball) review."
derived_from:
  - "kanban/SPEC-ROADMAP.md (Phase 4)"
  - "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
  - "docs/inbox/collaboration-proposal.md"
  - "docs/research/docker-vista-setup.md"
  - "lakeraven-ehr/docs/adr/0002-backend-abstraction.md"
---

> **DRAFT — NOT FOR EXTERNAL DISTRIBUTION.**
> This is an internal working draft prepared for maintainer (Kimball Bighorse)
> review. It has not been validated against a live Hakeem instance. Figures are
> reused from cited sources; no metrics are invented. Sections marked
> **[UNCERTAIN]** require maintainer confirmation or live testing before any of
> this reaches USTDA or Jordan MoH. Do not represent this as an offer, a
> commitment, or a certified conformance claim.

# Hakeem Deployment Guide (DRAFT)

Technical deployment architecture for exposing a **SMART-on-FHIR R4** interface
over Jordan's **Hakeem** VistA deployment (running on **YottaDB**) using the
Lake Raven stack — `lakeraven-ehr` + `vista-rpc` (+ `rpms-rpc` shared
infrastructure) — **without replacing Hakeem's clinical system of record**.

## 1. Scope and Non-Goals

**In scope**

- A read-oriented FHIR R4 facade (`Patient`, `Practitioner`, and the resources
  already mapped in the roadmap) served from Hakeem's existing VistA data.
- Deployment topology, credential/PHI handling, and network prerequisites for a
  bounded pilot.

**Explicit non-goals**

- Lake Raven does **not** replace, migrate, or re-platform Hakeem. VistA on
  YottaDB remains the system of record; Lake Raven is a standards facade in
  front of it.
- No write-back / order entry in the initial pilot. Reads first.
- No AI layer. The USTDA 2024 grant references "foundations for artificial
  intelligence integration"[^ustda], but that is out of scope for this stack and
  out of scope for this document.

## 2. Backend Context: What Hakeem Is

- Hakeem is Jordan's national digital-health program operated by **Electronic
  Health Solutions (EHS)**, launched 2009, built on the **VistA** application
  suite.[^ehs-vista]
- Hakeem runs the VistA applications on **YottaDB** (an open-source M/MUMPS
  implementation), which provides its 24×7 availability layer.[^yottadb]
- USTDA (grant signed 2024-06-12) describes current coverage as **"over 260
  healthcare facilities"** managing **"more than seven million registered
  electronic patient records."**[^ustda]

> **[UNCERTAIN — figure discrepancy]** The internal roadmap
> (`docs/inbox/VistA Integration Roadmap...`) cites *462 facilities*. The
> authoritative USTDA press release cites *260+ facilities* as of June 2024.
> This guide uses the USTDA figure. The 462 number should not be used
> externally until its provenance is confirmed. Both agree on ~7M patient
> records.

Because Hakeem is VistA, it exposes the same **RPC Broker** surface the Lake
Raven stack already speaks (CIA/XWB). The open technical question is not "can we
talk to it at all" but "which RPC names, FileMan file structures, and YottaDB
broker behaviors differ from stock VA VistA" — tracked in
`lakeraven-vista-hakeem-rpc-research` and `lakeraven-vista-yottadb-protocol-check`.

## 3. Component Architecture

Adapted from the SPEC-ROADMAP component diagram, specialized for a YottaDB /
Hakeem backend.

```text
┌────────────────────────────────────────────────────────────────┐
│                        Host Rails App                          │
│                                                                │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                     lakeraven-ehr                         │ │
│  │              (Rails engine — SMART-on-FHIR R4)            │ │
│  │                                                          │ │
│  │  ┌────────────────┐   ┌───────────────────┐             │ │
│  │  │ FHIR Resources │   │  SMART Auth       │             │ │
│  │  │  - Patient     │   │  - Doorkeeper     │             │ │
│  │  │  - Practitioner│   │  - OAuth2 / scopes│             │ │
│  │  │  - Observation │   │  - launch context │             │ │
│  │  └───────┬────────┘   └───────────────────┘             │ │
│  │          │                                              │ │
│  │          ▼                                              │ │
│  │  ┌─────────────────────────────────────────┐            │ │
│  │  │      Backend abstraction (ADR 0002)     │            │ │
│  │  │   Lakeraven::EHR::Backend  → :vista     │            │ │
│  │  └───────┬─────────────────────────────────┘            │ │
│  │          │  PHI audit logging (PhiSanitizer)            │ │
│  └──────────┼───────────────────────────────────────────────┘ │
└─────────────┼──────────────────────────────────────────────────┘
              │  symbolic API (VistaRpc::Patient, ::Practitioner)
              ▼
┌────────────────────────────────────────────────────────────────┐
│                          vista-rpc                             │
│           (Stock VistA / Kernel RPC namespaces +               │
│            shared client infrastructure)                       │
│  Client (CIA/XWB) · ParameterEncoder · ResponseParser ·        │
│  FilemanDateParser · DataMapper · PhiSanitizer · MockClient    │
│  (rpms-rpc depends on vista-rpc only for IHS-specific ns)      │
└──────────────┬─────────────────────────────────────────────────┘
               │  TCP/IP socket — XWB broker
               ▼
┌────────────────────────────────────────────────────────────────┐
│                Hakeem VistA Backend (Jordan / EHS)             │
│                                                                │
│  RPC Broker:  CIA/XWB (broker listener port — site-assigned)   │
│  M Runtime:   YottaDB                                          │
│  FileMan DB:  File #2 Patient · #200 User · #100 Orders · …    │
│               (+ any Hakeem-specific files — see research)     │
└────────────────────────────────────────────────────────────────┘
```

Notes on the mapping to ADR 0002:

- The host app configures `Lakeraven::EHR.configure { |c| c.backend = :vista;
  c.client = VistaRpc::CiaClient.new(host: ..., port: ...) }`. The default
  remains `:rpms` for backwards compatibility, so a Hakeem deployment is an
  explicit opt-in.[^adr0002]
- Gateways call `Backend.current.patient_api` (symbolic), never raw RPC names,
  so a Hakeem-specific mapping divergence is absorbed at the `vista-rpc`
  DataMapper layer, not in the EHR engine.
- Every RPC mapping must cite its M source (routine + tag) per ADR 0002; Hakeem
  mappings are no exception.

## 4. Credential and PHI Handling

This is the section a maintainer and a security reviewer must sign off on before
any pilot touches real Hakeem data.

### 4.1 Credentials (VistA access/verify)

- Authentication uses the standard VistA `XUS SIGNON SETUP` → `XUS AV CODE`
  flow with an **access/verify code pair** issued by EHS for a service account
  scoped to read-only RPC contexts.
- `rpms-rpc`/`vista-rpc` enforce **strict-by-default** credential handling and
  raise if a production environment is configured with known development
  credentials (e.g. `PROV123/PROV123!!`, or the VEHU `PRO1234/PRO1234!!`
  synthetic pair).[^roadmap][^docker]
- Access/verify codes are **secrets**: injected via environment / secret
  manager, never committed, never logged. They are not PHI but are
  security-sensitive.
- **[UNCERTAIN — governance]** Whether EHS issues a dedicated service account,
  what RPC contexts (`XWB CREATE CONTEXT`) it is permitted, and what security
  keys it holds are decisions owned by EHS/Jordan MoH. Do not assume; request.

### 4.2 PHI handling

- **PhiSanitizer is active by default.** Its fail-safe default is redact-all;
  it must not be weakened, and it must sanitize every adapter exception before
  the message is logged or re-raised.[^phi][^roadmap]
- **PHI audit logging** records who accessed which FHIR resource, when, and
  under which configured backend, with PHI redacted in the log line.[^roadmap]
- **No PHI at rest in the workflow layer.** If Corvid or any downstream consumer
  is in the pilot, identity-bearing fields use the `*_token` pattern; resolution
  is in-memory, per-request, at the adapter/vault boundary only.[^phi]
- **Data residency / cross-border.** Jordan patient data is subject to Jordanian
  law and MoH governance. Where the Lake Raven facade runs (in-country vs.
  cloud), what it caches, and what leaves Jordan are **governance decisions**,
  not engineering defaults. **[UNCERTAIN]** — flag for Kimball + legal.
- **Fixtures and examples in all pilot artifacts use clearly synthetic strings
  only** (e.g. `PATIENT,SYNTHETIC ONE`, VEHU DFN `100022`). Never realistic fake
  people or clinical narratives.[^phi]

### 4.3 Localization

- Hakeem operates in an Arabic-language clinical environment. FHIR resources may
  carry Arabic `HumanName`/`Address` text. UTF-8 must be preserved end-to-end
  through the RPC parser and FHIR serializer. **[UNCERTAIN]** — no live
  verification of RTL / Arabic field round-tripping has been done; this is a
  test item, not a solved problem.

## 5. Network Prerequisites

| Requirement | Detail |
|---|---|
| Broker reachability | TCP route from the host app to Hakeem's XWB RPC broker listener. Port is **site-assigned** by EHS (stock VistA commonly 9430 in test images; production is a site decision — do not assume). |
| Transport security | The raw XWB broker protocol is not TLS by itself. A pilot should tunnel RPC traffic over a **VPN / mutual-TLS / private link** provided or approved by EHS. **[UNCERTAIN]** — confirm EHS's approved connectivity method. |
| Firewall rules | Allow only the Lake Raven host → broker port; deny broad exposure of the broker. |
| SMART auth surface | The SMART-on-FHIR OAuth2 endpoints (Doorkeeper) terminate TLS and are the only externally reachable surface for app clients; the broker connection stays private. |
| Service account | Read-only VistA access/verify pair + permitted RPC contexts (see §4.1). |
| Time sync | NTP on the host so audit timestamps and token lifetimes are trustworthy. |
| Test path | Before any Hakeem connection, validate end-to-end against a local **WorldVistA VEHU on YottaDB** container (`docker-compose.vehu.yml`, broker 9430, synthetic DFN `100022`).[^docker] |

## 6. Deployment Sequence (proposed, bounded)

This mirrors the roadmap's "smallest contribution that creates durable shared
evidence" posture.[^collab] Each step is a gate, not a foregone conclusion.

1. **Local YottaDB proof.** Stand up WorldVistA VEHU (YottaDB) locally; run
   `XUS SIGNON SETUP` + a read RPC via `VistaRpc::CiaClient`; confirm the broker
   protocol behaves. (Tracked: `lakeraven-vista-yottadb-protocol-check`.)
2. **Hakeem divergence catalog.** Document any Hakeem RPC-name / FileMan /
   response-shape differences vs. stock VA VistA; flag where one DataMapper
   mapping cannot serve both. (Tracked: `lakeraven-vista-hakeem-rpc-research`.)
3. **Backend config for :vista.** Wire `Lakeraven::EHR.configure` with a
   `VistaRpc::CiaClient` against a Hakeem-compatible test instance; read a
   synthetic `Patient` and `Practitioner`; validate US Core.
4. **PHI + audit review.** Demonstrate PhiSanitizer redaction and audit logging
   in tests; get security/governance sign-off.
5. **Connectivity + credentials from EHS.** Only after 1–4: request a scoped
   read-only service account and approved network path for a supervised pilot.

## 7. Known vs. Uncertain (summary)

**Known (grounded)**

- Hakeem is VistA-on-YottaDB, run by EHS, ~260+ facilities / ~7M records
  (USTDA, 2024).[^ustda][^yottadb][^ehs-vista]
- The Lake Raven stack already speaks the VistA XWB broker protocol and has a
  backend abstraction (ADR 0002) that supports a `:vista` backend.[^adr0002][^roadmap]
- PHI-safety, credential-strictness, and audit mechanisms exist and are on by
  default.[^phi][^roadmap]

**Uncertain (must confirm before external use)**

- Facility-count discrepancy (462 vs. 260+).
- Hakeem-specific RPC / FileMan divergences (research not yet done).
- YottaDB vs. Cache/IRIS broker quirks (not yet live-verified against Hakeem).
- Approved connectivity method, service-account scope, and data-residency rules
  (EHS / MoH governance decisions).
- Arabic / RTL field round-tripping (untested).

## References

[^ustda]: USTDA, "USTDA Partners with Jordan to Digitize, Expand Healthcare Services" (grant signed 2024-06-12; "over 260 healthcare facilities," "more than seven million registered electronic patient records"). https://www.ustda.gov/ustda-partners-with-jordan-to-digitize-expand-healthcare-services/
[^ehs-vista]: Electronic Health Solutions, "VistA" / "About Hakeem Program." https://ehs.com.jo/hakeem-program/vista
[^yottadb]: YottaDB, "Electronic Health Solutions" success story (Hakeem = VistA applications on YottaDB, 24×7). https://yottadb.com/resources/success-stories/electronic-health-solutions/
[^adr0002]: `lakeraven-ehr/docs/adr/0002-backend-abstraction.md` — `Lakeraven::EHR::Backend`, `c.backend = :vista`, symbolic API, default `:rpms`.
[^roadmap]: `kanban/SPEC-ROADMAP.md` and `docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md` — architecture, strict credential handling, PHI audit logging, Phase 4.
[^phi]: `docs/inbox/phi-safety-contracts.md` — no PHI at rest, tokenization, sanitize-all-exceptions, synthetic fixtures only.
[^docker]: `docs/research/docker-vista-setup.md` — WorldVistA VEHU on YottaDB, broker port 9430, synthetic credentials, synthetic probe DFN `100022`.
[^collab]: `docs/inbox/collaboration-proposal.md` — "smallest contribution that creates durable shared evidence"; make haste slowly.
</content>
</invoke>
