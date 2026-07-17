---
uuid: "lakeraven-vista-yottadb-protocol-check"
title: "Verify CIA RPC protocol compatibility with YottaDB"
status: completed
priority: P2
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:research"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Verify CIA RPC protocol compatibility with YottaDB

## Goal

Confirm that the CIA/XWB broker protocol works against a YottaDB-based VistA
listener (WorldVistA/YottaDB or Hakeem instance if available).

## Scope

- Run `XUS SIGNON SETUP` and a simple read RPC against a YottaDB listener.
- Document any YottaDB vs Cache/IRIS differences in broker behavior.
- Record connection, authentication, and response quirks.

## Acceptance Criteria

- [x] Successful auth and read RPC against a YottaDB VistA instance
- [x] Markdown note documenting YottaDB-specific differences
- [x] No real patient or facility data in notes or examples
- [x] Test command/script checked into `docs/research/` or `scripts/`

## Progress

**2026-07-16** — Completed. Wrote
`docs/research/yottadb-protocol-compatibility.md`, documenting:

- Live evidence (`CiaClient` against the YottaDB-backed WorldVistA VEHU
  container, `receipts.edn` 2026-07-16T17:01:34Z / 17:07:19Z / 23:42:20Z)
  showing successful authentication (DUZ 1) and ~20 successful RPC calls,
  confirming no XWB wire-protocol incompatibility with YottaDB.
- Known GT.M/YottaDB vs Caché/IRIS listener-startup and `TCPConnect`
  hostname differences (secondary-sourced from public VistA community docs,
  cited).
- M-runtime/error-trap idioms observed directly in the probe: `%YDB-E-LVUNDEF`
  error strings from `ORQQPL LIST` / `ORQQPS LIST`, attributable to YottaDB's
  `$ETRAP` error-trap mechanism and missing CPRS context vars (not a broker
  defect).
- An explicit "what remains untested without a real Hakeem instance"
  section: Hakeem-specific RPC/context registrations, Hakeem's exact
  YottaDB version/config, network/production conditions, write-path RPCs,
  and the absence of a controlled Caché/IRIS side-by-side run in this
  workspace.

No code changes; no new tests run beyond the existing shape-probe evidence
already in the repo. Test command documented in the new research doc:
`docker compose -f docker-compose.vehu.yml up -d` then
`bundle exec ruby docs/research/vehu-shape-probe.rb`.

## Related

- `lakeraven-vista-jordan-hakeem`
- `lakeraven-vista-docker-setup`
- `lakeraven-vista-vehu-shape-probe`
