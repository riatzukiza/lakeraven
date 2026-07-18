---
title: "VistA Integration Roadmap for Lakeraven EHR"
status: "accepted"
version: "0.2.2"
description: "Refined, actionable technical roadmap derived from docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md."
derived_from:
  - "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
  - "docs/inbox/workflow-framework.md"
  - "docs/inbox/collaboration-proposal.md"
  - "docs/inbox/phi-safety-contracts.md"
---

# VistA Integration Roadmap for Lakeraven EHR

## Goal

Make `lakeraven-ehr` backend-agnostic so it can expose a SMART-on-FHIR R4 interface against either IHS RPMS or VA stock VistA, without replacing the clinical system of record.

## Architecture Recap

```text
Host App
  ├── lakeraven-ehr  →  SMART-on-FHIR R4 facade
  │                      └── RPMS or VistA backend config
  ├── rpms-rpc       →  IHS-specific RPC namespaces + shared client
  └── vista-rpc      →  Stock VistA / Kernel RPC namespaces + shared client
```

- `rpms-rpc` already speaks the VistA RPC Broker wire protocol (CIA/XWB, BMX).
- `vista-rpc` is being extracted to hold shared infrastructure and stock VA VistA RPC mappings.
- `lakeraven-ehr` gateways currently call `RpmsRpc::` directly; they need a backend abstraction.

## Guiding Principles

- **PHI Safety**: Corvid stores no PHI at rest; `lakeraven-ehr` sanitizes logs and audit trails by default. See `phi-safety-contracts.md`.
- **Small PRs**: Each phase is split into bounded, reviewable tasks with explicit acceptance criteria.
- **Evidence First**: Every RPC mapping references M source in the CIVITAS FOIA-RPMS repository per ADR 0002.
- **Authority**: Kimball / maintainers decide priority and acceptance; agents prepare evidence and PRs.

## Phase 1 — Complete vista-rpc Extraction

**Objective**: Make `vista-rpc` the canonical home for shared VistA client infrastructure and stock VistA RPC mappings.

| Task | Deliverable | Acceptance |
|---|---|---|
| 1.1 Review / merge PR #1 | Shared utilities moved to `vista-rpc` | PR merged, namespaces rewritten |
| 1.2 Extract stock VistA RPC mappings | `ORWPT`, `ORWU`, `XUS`, `XU`, `TIU`, `GMTS`, `GMV`, `PXRM`, `PSO` mappings in `vista-rpc` | M source citations in comments; `MockClient` hermetic tests pass |
| 1.3 Update rpms-rpc dependency | `rpms-rpc` requires `vista-rpc` for shared utilities | No duplicated code; tests pass |
| 1.4 RPC coverage matrix | `docs/rpcs.md` audit trail | `rake coverage:matrix` produces report |

**Success criteria**: `vista-rpc` publishes to RubyGems; `rpms-rpc` depends on it; all tests pass.

## Phase 2 — Map VA VistA RPCs to DataMapper

**Objective**: Document VA-specific divergences and create VA CPRS RPC mappings.

| Task | Deliverable | Acceptance |
|---|---|---|
| 2.1 Audit VA vs IHS file structures | File #2 Patient, #200 User, #100 Orders, #44 Location, #52 Pharmacy divergence notes | Markdown comparison doc |
| 2.2 Map ORWPT (patient select/demographics) | DataMapper mapping + hermetic test | `MockClient` round-trip |
| 2.3 Map ORQQAL (allergies) | DataMapper mapping + hermetic test | `MockClient` round-trip |
| 2.4 Map GMRCOR (consults/requests) | DataMapper mapping + hermetic test | `MockClient` round-trip |
| 2.5 Map ORWLR (lab results) and vitals | DataMapper mappings + hermetic tests | `MockClient` round-trip. Labs: `ORWLRR INTERIM`/`ORWLR REPORT LISTS`/`ORWRP REPORT TEXT` (live-verified). Vitals: `ORQQVI VITALS` instead of GMRV — see `lakeraven-vista-gmrv-vitals-decision` |
| 2.6 VA authentication support | Access/verify code patterns, security key docs | Test login against WorldVistA docker instance |

**Success criteria**: Core VA CPRS RPCs mapped; authentication works against WorldVistA; hermetic `MockClient` coverage.

## Phase 3 — Extend lakeraven-ehr Backend Abstraction

**Objective**: Enable `lakeraven-ehr` to switch between RPMS and VistA backends via configuration.

| Task | Deliverable | Acceptance |
|---|---|---|
| 3.1 Design backend configuration API | `Lakeraven::EHR.configure { \|c\| c.backend = :vista; c.client = ... }` | ADR + design review |
| 3.2 Implement Patient adapter | VistA File #2 → FHIR Patient | US Core Patient profile passes validation |
| 3.3 Implement Practitioner adapter | VistA File #200 → FHIR Practitioner | US Core Practitioner profile passes validation |
| 3.4 Implement Observation adapter | Vitals → FHIR Observation | US Core validation |
| 3.5 Implement Condition / AllergyIntolerance adapters | Problems / allergies → FHIR | US Core validation |
| 3.6 SMART auth integration | Doorkeeper scopes, launch context, token refresh | Test against test authorization server |
| 3.7 PHI audit logging | Access log with `PhiSanitizer` redaction | Demonstrate redaction in tests |

**Success criteria**: Backend switchable via config; `Patient` and `Practitioner` read from VistA; US Core validation passes; SMART launch works; PHI sanitized in logs.

## Phase 4 — Jordan Hakeem / YottaDB Compatibility

**Objective**: Verify the stack works against Jordan's Hakeem VistA deployment on YottaDB.

| Task | Deliverable | Acceptance |
|---|---|---|
| 4.1 Protocol compatibility check | CIA RPC against YottaDB listener | Document YottaDB vs Cache/IRIS differences |
| 4.2 Hakeem-specific RPC research | Catalog Hakeem RPC/file differences | Markdown research note |
| 4.3 USTDA partnership materials | Deployment guide + technical briefing | Draft docs for Jordan MoH |

**Success criteria**: Documented YottaDB compatibility; test connection if instance available; partnership materials ready.

## Phase 5 — WorldVistA Docker Testing & CI

**Objective**: Establish reproducible, automated VistA integration testing.

| Task | Deliverable | Acceptance |
|---|---|---|
| 5.1 Local docker-vista environment | Developer setup guide | One-command local VistA |
| 5.2 Seed VEHU with synthetic test data | VEHU container with fake patients / labs / orders / consults | `docs/research/vehu-shape-probe-report.md` shows non-empty RPC responses |
| 5.3 CPRS client integration tests | Patient selection, demographics, orders | Automated against docker-vista |
| 5.3 GitHub Actions workflow | CI with docker-vista service | Tests run on push/PR |
| 5.4 KIDS package research | KIDS distribution notes | Decision on whether VistA-side KIDS is needed |

**Success criteria**: Reproducible test environment; CI validates VistA integration; KIDS path documented.

## Fork Workflow

Because upstream review bandwidth is limited, we will hack aggressively on personal forks and split the work into upstream PRs afterwards.

- **Upstream** (`lakeraven/*`) — canonical repos; PRs land here eventually.
- **Working forks** (`riatzukiza/*`) — personal forks where we push feature branches and iterate fast.
- **Per-repo feature branches** — one big feature branch per repository (`vista-rpc-vista-support`, `rpms-rpc-vista-support`, `lakeraven-ehr-vista-support`).
- **Split later** — when the feature branch is green, break it into focused upstream PRs as requested.

### Branches

| Repo | Upstream | Working Fork | Feature Branch | Notes |
|---|---|---|---|---|
| `vista-rpc` | `lakeraven/vista-rpc` | `riatzukiza/vista-rpc` | `vista-support` (from PR #1 `shared-infra`) | Fork realigned to the Ruby repo; `vista-support` pushed to `riatzukiza/vista-rpc` (resolved 2026-07-16). |
| `rpms-rpc` | `lakeraven/rpms-rpc` | `riatzukiza/rpms-rpc` | `vista-support` | Fork is correct. |
| `lakeraven-ehr` | `lakeraven/lakeraven-ehr` | `riatzukiza/lakeraven-ehr` | `vista-support` | Fork is correct. |

### Local Git Setup

In each repo, keep `origin` as the upstream and add a `riatzukiza` remote:

```bash
git remote add riatzukiza git@github.com:riatzukiza/<repo>.git
git fetch riatzukiza
```

For `vista-rpc`, start from the existing PR branch:

```bash
git fetch origin
git checkout -b vista-support origin/shared-infra
# or push to riatzukiza/vista-support once fork is aligned
```

## First Bounded Slice

The next commitment is the smallest step that creates durable shared evidence:

1. **Review and merge `vista-rpc` PR #1** — establishes the shared-infrastructure boundary.
2. **Trace `PatientGateway.find` end-to-end** — document the DFN → RPC → FHIR Patient contract.
3. **Set up WorldVistA docker-vista** — local instance for live testing.

These three tasks are tracked as kanban cards in `kanban/`.

## Risks

| Risk | Mitigation |
|---|---|
| VA file structures differ from RPMS | Incremental mapping with WorldVistA validation; document all differences |
| YottaDB behavior differs from Cache/IRIS | Test against WorldVistA/YottaDB; engage YottaDB community |
| RPC protocol edge cases | Verify against M source per ADR 0002 |
| Clinical fidelity loss in FHIR mappings | Clinical review, version mappings, document limitations |
| PHI exposure in logs | `PhiSanitizer` active by default; audit log sanitization |

## Success Metrics

- **Technical**: 80%+ CPRS RPC coverage; 95%+ hermetic test coverage; 100% US Core conformance for implemented resources.
- **Adoption**: 3+ production VistA sites; 100+ GitHub stars; 10+ external contributors.
- **Strategic**: Active VA technical dialogue; USTDA-facilitated Jordan discussions; published VistA modernization case study.

## Gap Coverage (2026-07-17 audit)

Board audit of `docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md`
after the first board completion. Every roadmap item now traces to a card:

| Roadmap item | Card |
|---|---|
| Phase 2 ORWDX orders | `lakeraven-vista-map-orwdx-orders` |
| Phase 2 ORWDBA discharge summaries | `lakeraven-vista-map-orwdba-discharge` |
| Phase 2 PXRM clinical reminders | `lakeraven-vista-map-pxrm-reminders` |
| Phase 2/3 ORWRA radiology verification + imaging adapter | `lakeraven-vista-radiology-verification` |
| Phase 3 MedicationStatement adapter | `lakeraven-vista-medication-adapter` |
| Phase 3 ICD coding system (ORQQPL piece 16) | `lakeraven-vista-icd-coding-system` |
| Deployment documentation | `lakeraven-vista-deployment-guide` |
| Compliance documentation | `lakeraven-vista-compliance-docs` |
| Developer documentation | `lakeraven-vista-developer-docs` |
| Metric: 80% CPRS RPC coverage | `lakeraven-vista-rpc-coverage-80` |
| Metric: 95% test coverage | `lakeraven-vista-test-coverage-95` |
| Conclusion: pilot deployment | `lakeraven-vista-pilot-deployment` (blocked, maintainer) |
| Strategic: Oracle rebuttal case study | `lakeraven-vista-oracle-rebuttal-case-study` |
| Reference: lakeraven-ehr issue #92 (IRIS) | `lakeraven-vista-iris-gateway-decision` |

Adoption metrics (stars, contributors, deployment count) remain program-level
maintainer concerns, deliberately not carded.

## References

- `docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md`
- `docs/inbox/workflow-framework.md`
- `docs/inbox/collaboration-proposal.md`
- `docs/inbox/phi-safety-contracts.md`
- `vista-rpc` PR #1: https://github.com/lakeraven/vista-rpc/pull/1
- `rpms-rpc` issues #38, #39: https://github.com/lakeraven/rpms-rpc/issues
- WorldVistA docker-vista: https://github.com/WorldVistA/docker-vista
- Oracle "Veterans Deserve Better than VistA": https://www.oracle.com/news/announcement/blog/veterans-deserve-better-than-vista-2023-02-03/
