---
uuid: "lakeraven-vista-docker-setup"
title: "Set up WorldVistA docker-vista local test environment"
status: done
priority: P1
labels: ["kind:chore", "domain:interop", "repo:lakeraven-ehr", "repo:vista-rpc", "phase:ready"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 3
category: tasks
---
# Set up WorldVistA docker-vista local test environment

## Goal

Provide a reproducible local VistA instance for integration testing without needing VA credentials.

## Scope

- Evaluate https://github.com/WorldVistA/docker-vista (or KRMAssociatesInc/docker-vista) for local use.
- Document step-by-step setup in `docs/research/docker-vista-setup.md`.
- Verify RPC listener is reachable on expected ports (9100 / 9430).
- Record any port, credential, or YottaDB-specific notes.
- Do **not** use production credentials; use default synthetic access/verify codes only.

## Acceptance Criteria

- [ ] `docker-compose up` (or equivalent) boots a local VistA instance
- [ ] Can connect via `rpms-rpc`/`vista-rpc` client and perform a simple XUS SIGNON
- [ ] Setup steps documented for other contributors
- [ ] Notes capture any platform-specific quirks

## Related

- `lakeraven-vista-va-ihs-audit`
- `lakeraven-vista-map-orwpt`
