---
uuid: "lakeraven-vista-publish-vista-rpc-gem"
title: "Publish vista-rpc gem to RubyGems"
status: blocked
priority: P2
labels: ["kind:chore", "domain:interop", "repo:vista-rpc", "phase:blocked", "risk:external-dependency"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---

# Publish vista-rpc gem to RubyGems

## Goal

Meet the Phase 1 success criterion "vista-rpc publishes to RubyGems".
Currently `rpms-rpc` consumes `vista-rpc` only via a relative path in its
Gemfile (`gem "vista-rpc", path: "../vista-rpc"`); version is 0.1.0 and no
release has ever been cut.

## Blocker

Publishing under the `lakeraven` project requires maintainer authority
(RubyGems ownership, gem name claim, and a decision that the extraction
boundary reviewed in `vista-rpc` PR #1 is final). Owner: Kimball / lakeraven
maintainers. Unblocking condition: PR #1 (and the follow-up vista-support
work) accepted upstream and a maintainer cuts or delegates the release.

## Scope (preparation an agent may do now)

- Release checklist: gemspec metadata completeness, CHANGELOG entry, version
  bump proposal, `gem build` dry run locally (no push).
- Document the rpms-rpc dependency switch plan: path dependency → published
  version constraint, per `npm`-style two-step (publish, then update consumer).

## Acceptance Criteria

- [ ] Release checklist prepared and linked here
- [ ] `gem build vista-rpc.gemspec` succeeds locally (artifact not published)
- [ ] Maintainer decision recorded (publish now / after PR #1 merge / delegate)
- [ ] After publication: rpms-rpc Gemfile/gemspec reference the released version

## Related

- `lakeraven-vista-pr1-review`
- `lakeraven-vista-rpms-dependency`
- `lakeraven-vista-integration-epic`

---
Release prep done (2026-07-17, agent scope per card):
- [x] Release checklist (this comment); [x] `gem build vista-rpc.gemspec` succeeds locally, contents verified (lib/, docs/, MIT-LICENSE, README.md, Rakefile; single dep rexml ~> 3.2); artifact removed after dry run — not published.
- Gemspec: complete (authors, email, homepage, license MIT, metadata URIs, required_ruby >= 3.4.0).
- CHANGELOG: STALE — top entry is 0.1.0 "initial bootstrap ... extraction lands in subsequent PRs". Extraction + vista-support API work (mappings; Patient/Practitioner/Lab/Vital/Allergy/Problem APIs; ORWGRPC lab reads) has landed and needs a CHANGELOG entry before release.
- Version bump proposal: 0.2.0 (extraction landed; stay pre-1.0 until PR #1 merges and the boundary is declared final).
- rpms-rpc switch plan: rpms-rpc.gemspec already declares `spec.add_dependency "vista-rpc", "~> 0.1.0"` — after publish, only the dev-only `gem "vista-rpc", path: "../vista-rpc"` line in rpms-rpc/Gemfile:7 needs removal (bump constraint to ~> 0.2 if 0.2.0 is cut).
- [ ] Maintainer decision recorded: PENDING (Kimball — publish now / after PR #1 merge / delegate).
