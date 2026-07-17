---
uuid: "lakeraven-vista-rpms-dependency"
title: "Update rpms-rpc to depend on vista-rpc shared infrastructure"
status: "done"
priority: "P1"
labels: ["kind:chore", "domain:interop", "repo:rpms-rpc", "repo:vista-rpc", "phase:discovery"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: "tasks"
---

# Update rpms-rpc to depend on vista-rpc shared infrastructure

## Goal

Eliminate duplication by making `rpms-rpc` require shared utilities from `vista-rpc`.

## Scope

- Add `vista-rpc` to `rpms-rpc` gemspec dependency.
- Replace local copies of moved utilities with `require 'vista-rpc'` or explicit module references.
- Update `rpms-rpc` namespaces to reference `VistaRpc::` where shared behavior lives.
- Ensure IHS-specific RPC namespaces still work unchanged.

## Acceptance Criteria

- [ ] `rpms-rpc` gemspec declares `vista-rpc` dependency
- [ ] No duplicate `PhiSanitizer`, `FilemanDateParser`, `ParameterEncoder`, etc.
- [ ] `rpms-rpc` test suite passes
- [ ] `vista-rpc` test suite passes
- [ ] `lakeraven-ehr` can still bundle with both engines

## Related

- `lakeraven-vista-pr1-review`
- `lakeraven-vista-extract-stock-rpcs`

---
Added vista-rpc ~> 0.1.0 dependency to rpms-rpc.gemspec and path-based gem in Gemfile. Replaced lib/rpms_rpc/data_mapper.rb with alias to VistaRpc::DataMapper. Updated mappings.rb to require vista_rpc/mappings then ihs. Removed lib/rpms_rpc/mappings/stock_vista.rb. Delegated RpmsRpc.client/configuration.client to VistaRpc. Updated 2 tests to expect VistaRpc::NotConfiguredError from fetch_one. All rpms-rpc tests pass (995 runs, 0 failures). --tasks-dir /home/err/spaces/lakeraven/kanban
---
