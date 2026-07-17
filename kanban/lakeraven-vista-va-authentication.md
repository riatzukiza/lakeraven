---
uuid: "lakeraven-vista-va-authentication"
title: "Document and verify VA VistA authentication support"
status: completed
priority: P2
labels: ["kind:documentation", "kind:test", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---

# Document and verify VA VistA authentication support

## Goal

Close roadmap task 2.6: document VA access/verify code patterns and security
key requirements, and verify XUS SIGNON login against a WorldVistA docker
instance. (This roadmap row previously had no kanban card.)

## Scope

- Document the XUS SIGNON SETUP / XUS AV CODE flow as implemented by
  `RpmsRpc::CiaClient` and consumed via `vista-rpc`, including cipher handling.
- Document VA access/verify code format expectations vs RPMS patterns, and the
  strict-by-default credential rules (no dev credentials in production).
- Document security keys / option context (`OR CPRS GUI CHART`, `XUS` RPCs)
  needed for the mapped RPC surface.
- Record the already-performed live verification: XUS SIGNON against VEHU on
  127.0.0.1:9430 authenticating as synthetic PROGRAMMER,ONE (DUZ=1), per
  receipts.edn 2026-07-16 and docs/research/docker-vista-setup.md.
- Produce `docs/research/va-authentication.md` with citations to M source
  (XUS* routines) per ADR 0002.

## Acceptance Criteria

- [x] `docs/research/va-authentication.md` documents signon flow, access/verify
      patterns, security keys, and credential-safety rules
- [x] Live login evidence against WorldVistA/VEHU is linked (receipts + setup doc)
- [x] Only synthetic credentials appear in documentation and fixtures
- [x] M source citations included for XUS signon routines

## Related

- `lakeraven-vista-docker-setup`
- `lakeraven-vista-va-ihs-audit`
- `lakeraven-vista-integration-epic`

## Progress

**2026-07-16** — Produced `docs/research/va-authentication.md`, a research
notebook documenting:

- The `XUS SIGNON SETUP` / `XUS AV CODE` two-RPC signon sequence as
  implemented by `RpmsRpc::Client#authenticate`
  (`rpms-rpc/lib/rpms_rpc/client.rb`) and the symbolic
  `RpmsRpc::Authentication` API (`rpms-rpc/lib/rpms_rpc/api/authentication.rb`),
  including response-line parsing and error-code mapping, cross-referenced
  against the `DataMapper` mappings in
  `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`.
- The `$$ENCRYP^XUSRB1`-derived cipher (`Client#xwb_encrypt`) used for both
  `XUS AV CODE` and `XWB CREATE CONTEXT`.
- `OR CPRS GUI CHART` option-context requirements
  (`Client#create_context`) and the security-key registry
  (`rpms_rpc/security_keys.rb`), plus `ORWU HASKEY` / `ORWU USERKEYS`
  security-key RPCs and their capability-probe gating.
- The strict-by-default credential guard (`Client#resolve_credentials`,
  `Client::CredentialError`) per `credential_strict_test.rb`.
- Live verification evidence: VEHU login as synthetic `PROGRAMMER,ONE`
  (access `PRO1234`/verify `PRO1234!!`), DUZ=1, per `receipts.edn` entries
  timestamped 2026-07-15T21:11 and 2026-07-16T17:01, and
  `docs/research/docker-vista-setup.md`.
- M source citations for `XUS^XUSRB`, `AVCODE^XUSRB`, and `CREATE^XWBSEC`
  per `rpms-rpc/docs/rpcs.md` and ADR 0002. The document also flags, in a
  "known vs. uncertain" section, that `XUS GET USER INFO`, `ORWU HASKEY`,
  `ORWU USERKEYS`, and `XUS CVC` do not yet have FOIA-RPMS routine/tag rows
  in `docs/rpcs.md` — this gap is recorded as outstanding work rather than
  invented.

Only the publicly documented synthetic VEHU test account appears in the
document; no realistic fake people, clinical narratives, or production
credentials were introduced. No code was changed; this is a
documentation-only task, no test suites were run.
