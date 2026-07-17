---
title: "Review evidence: vista-rpc PR #1 (shared-infra extraction)"
status: "prepared"
version: "0.1.0"
description: "Local review evidence pack for the maintainer decision on lakeraven/vista-rpc PR #1."
repo: "vista-rpc"
---

# Review evidence: vista-rpc PR #1 (shared-infra)

Prepared 2026-07-16 for maintainer (Kimball) review. Agents cannot merge;
this pack collects everything needed for the merge decision.

## What PR #1 does

Moves shared infrastructure utilities out of `rpms-rpc` into `vista-rpc`
with `RpmsRpc::` → `VistaRpc::` namespace rewrites, establishing `vista-rpc`
as the canonical stock-VistA client boundary.

- Upstream PR: https://github.com/lakeraven/vista-rpc/pull/1 (branch `shared-infra`, still OPEN)
- Maintainer feedback (scope creep) was addressed in commit `1d9f3a6`
  ("Revert scope-creep — restore byte-for-byte rpms-rpc copies"), which
  matches the current PR head.

## Verification results (local, vista-support branch)

| Check | Result |
|---|---|
| Utilities moved under `VistaRpc::` | 8 of 10: PhiSanitizer, FilemanDateParser, ParameterEncoder, ResponseParser, XmlResponseParser, SecurityKeys, UserRoles, DataMapper. **Not moved**: MockClient, Capabilities (remain rpms-rpc-only; follow-up candidates) |
| IHS namespace leaks into vista-rpc | None found (grep for BHD/BIPC/BMC/BEHO/BPHR/BQI/BGO/MAGG) |
| Stray `RpmsRpc::` references in vista-rpc | None found |
| vista-rpc tests | 129 runs, 0 failures |
| rpms-rpc consuming vista-rpc (path gem) | 1001 runs, 0 failures |
| lakeraven-ehr on top of both | 2777 runs, 0 failures, 3 skips |
| rubocop (vista-rpc) | **799 pre-existing offenses** — vista-rpc has no tuned .rubocop.yml; see open question below |
| Fork state | `vista-support` pushed to `riatzukiza/vista-rpc` (realigned from the Ruby repo after the Java-fork mismatch) |

## Work layered on top of PR #1 (vista-support branch)

Since the PR base, `vista-support` adds: stock VistA mappings extraction,
Patient/Practitioner/Lab/Vital/(Allergy/Problem in progress) symbolic APIs,
backend/source mapping metadata, and ORQQAL/ORQQCN/ORWLRR mappings with M
source citations. These are intended to be split into focused upstream PRs
after PR #1 lands (per SPEC-ROADMAP fork workflow).

## Decisions needed from maintainer

1. **Merge PR #1** as the extraction boundary (scope-creep feedback addressed).
2. **Rubocop baseline for vista-rpc**: adopt rpms-rpc's .rubocop.yml + one
   autocorrect sweep, or accept current style? (Card AC "rubocop passes" is
   unmeetable until a baseline is chosen.)
3. **MockClient / Capabilities**: should these also move to vista-rpc
   (follow-up PR), or stay IHS-side?
4. **RubyGems publication** of vista-rpc 0.1.x after merge — see kanban card
   `lakeraven-vista-publish-vista-rpc-gem` (blocked on maintainer authority).

## Related

- Kanban: `lakeraven-vista-pr1-review` (status: review)
- Kanban: `lakeraven-vista-publish-vista-rpc-gem` (blocked)
- ADR 0002 (lakeraven-ehr) — backend abstraction, Accepted
