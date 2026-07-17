---
title: "Technical Context: Lake Raven Three-Repo Stack"
status: "draft"
version: "0.1.0"
description: "Architecture of the Lake Raven Rails engine stack: EHR connectivity, case management, and population health reporting."
derived_from:
  - "docs/notes/dev/lakeraven-three-repo-architecture-2026-07-10.md"
  - "docs/notes/buisness/lake-raven/lake-raven-engagement-2026-07-10.md"
---

# Technical Context: Lake Raven Three-Repo Stack

Lake Raven's healthcare platform is a layered Rails engine stack. A host application mounts all three engines to cover the full pipeline: **EHR connectivity → case/workflow management → population health reporting**.

## Repositories

| Repo | Type | Role | Key Dependency |
|---|---|---|---|
| [lakeraven-ehr](https://github.com/lakeraven/lakeraven-ehr) | Rails engine gem | EHR connectivity & SMART auth | `rpms-rpc`, Doorkeeper |
| [corvid](https://github.com/lakeraven/corvid) | Rails engine gem | Case management & workflows | FHIR adapter |
| [rook](https://github.com/lakeraven/rook) | Rails engine gem | Population health & quality measures | FHIR R4 data input |

## Architecture Flow

```text
Host App
  ├── lakeraven-ehr  →  speaks RPMS/VistA, exposes FHIR R4
  ├── corvid         →  consumes FHIR via adapter, manages cases/referrals/auth
  └── rook           →  consumes FHIR, runs CQL quality measures, outputs DEQM
```

## lakeraven-ehr — Data Layer

- SMART-on-FHIR Rails engine that translates RPMS/VistA backends into FHIR R4 resources such as `Patient` and `Practitioner`.
- Handles SMART auth via Doorkeeper, PHI audit logging, and US Core conformance.
- This is the secure data pipeline that the upper layers consume.

## corvid — Workflow Layer

- Case management engine handling service authorization workflows, referral tracking, eligibility verification, and budget obligations.
- Stores **no PHI at rest**.
- Uses a tokenization model: identity-bearing fields are `*_token` columns that resolve through an adapter/vault in-memory only for the duration of a request.
- Configure with `c.adapter = Corvid::Adapters::FhirAdapter.new(base_url: ENV["FHIR_BASE_URL"])`.

## rook — Analytics Layer

- Population-level quality measure execution.
- CQL-based reporting for GPRA, dHEDIS, and eCQM.
- Consumes FHIR R4 and outputs DEQM format.

## Current Contribution Surface

- Pull requests should be small, bounded, and reviewable.
- Follow existing Rails conventions, ADRs, and README/CONTRIBUTING requirements.
- See [PHI Safety Contracts](phi-safety-contracts.md) for the non-negotiable PHI/tokenization constraints.

## Related Documents

- Raw architecture note: `docs/notes/dev/lakeraven-three-repo-architecture-2026-07-10.md`
- PHI safety contracts: `phi-safety-contracts.md`
- Workflow framework: `workflow-framework.md`
- Collaboration proposal: `collaboration-proposal.md`
