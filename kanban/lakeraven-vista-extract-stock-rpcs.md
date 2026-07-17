---
uuid: "lakeraven-vista-extract-stock-rpcs"
title: "Extract stock VistA RPC DataMapper mappings into vista-rpc"
status: "done"
priority: "P1"
labels: ["kind:feature", "domain:interop", "repo:vista-rpc", "phase:discovery"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 5
category: "tasks"
---

# Extract stock VistA RPC DataMapper mappings into vista-rpc

## Goal

Move stock VistA RPC mappings from `rpms-rpc` to `vista-rpc`, leaving only IHS-specific namespaces in `rpms-rpc`.

## Scope

- Map namespaces: `ORWPT`, `ORWU`, `TIU`, `GMTS`, `GMV`, `PXRM`, `PSO`, `XUS`, `XU`, `XQAL`, `XM`.
- Keep IHS-specific namespaces (`BHD`, `BIPC`, `BMC`, `BEHO`, `BPHR`, `BQI`, `BGO`, `MAGG`) in `rpms-rpc`.
- Each mapping must cite M source in CIVITAS FOIA-RPMS per ADR 0002.
- Add hermetic `MockClient` tests for each mapping.

## Acceptance Criteria

- [ ] Stock VistA mappings live in `vista-rpc` with `VistaRpc::` namespace
- [ ] IHS-specific mappings remain in `rpms-rpc`
- [ ] Hermetic tests pass for every moved mapping
- [ ] `docs/rpcs.md` updated with coverage notes

## Related

- `lakeraven-vista-pr1-review`
- `lakeraven-vista-rpms-dependency`

---
Moved stock_vista mappings from rpms-rpc to vista-rpc as lib/vista_rpc/mappings/stock_vista.rb. Added lib/vista_rpc/mappings.rb and updated lib/vista_rpc.rb. Added smoke tests in test/vista_rpc/mappings_test.rb. All vista-rpc tests pass (119 runs, 0 failures). --tasks-dir /home/err/spaces/lakeraven/kanban
---
