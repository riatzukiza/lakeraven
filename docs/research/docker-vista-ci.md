# VistA Integration CI

How the GitHub Actions workflow (`rpms-rpc/.github/workflows/vista-integration.yml`)
runs the hermetic and live-VEHU test suites, and the constraints it was built
around.

## Layout

The three repos consume each other as **path gems** (`rpms-rpc` depends on
`../vista-rpc`; `lakeraven-ehr` depends on both). CI therefore checks the
repos out side by side under the workspace root, mirroring the local
`spaces/lakeraven` layout:

```
$GITHUB_WORKSPACE/
  rpms-rpc/        ← actions/checkout of the triggering repo
  vista-rpc/       ← git clone of the sibling
  lakeraven-ehr/   ← git clone of the sibling (engine job only)
```

Sibling checkouts try the **same branch name** as the triggering ref first
(`vista-support` on `vista-support`), then fall back to the sibling's default
branch. This keeps fork iteration working without pinned SHAs while the
upstream PR flow is still being split.

## Jobs

| Job | What it runs | Services |
|---|---|---|
| `hermetic-gems` | `rake test` for vista-rpc and rpms-rpc | none |
| `hermetic-engine` | `rails db:create db:migrate` + `rails test` for lakeraven-ehr | postgres:16 |
| `vehu-integration` | rpms-rpc `rake test` with `VEHU_INTEGRATION=1` | worldvista/vehu |

The live job runs the read-only CPRS workflow tests in
`rpms-rpc/test/integration/vehu_cprs_workflows_test.rb`
(see `docker-vista-setup.md` → "Live integration tests").

## VEHU readiness — port, not health

The `worldvista/vehu` image ships a healthcheck that stays **unhealthy even
when the RPC broker is answering** (observed locally: container `(unhealthy)`
for 47+ hours while serving RPCs). Gating the job on Docker health status
would therefore never pass. Instead the workflow polls TCP `9430` (the XWB
RPC broker) for up to 15 minutes with plain bash (`/dev/tcp`), then proceeds.

If the broker never comes up, the wait step emits a warning and the
integration tests **self-skip** (they check reachability in `setup`), so the
job stays green — "pass or skip gracefully" rather than flake.

## Credentials

Only the synthetic development access/verify codes bundled with the public
VEHU image are used (defaults baked into the test file, overridable with
`VEHU_ACCESS_CODE` / `VEHU_VERIFY_CODE`). No secrets, tokens, or production
values appear in the workflow.

## Known risks / open items

- The VEHU image is large; runner pull + boot time dominates the live job.
  If it regularly exceeds the 15-minute wait, the tests skip and the job
  reports green with a warning — check the wait step's log when the live
  coverage matters.
- The workflow currently lives in `rpms-rpc` only (it owns the integration
  tests and sits in the middle of the dependency chain). vista-rpc and
  lakeraven-ehr keep their own hermetic `ci.yml`; whether to mirror the
  integration workflow into them is a maintainer call for the upstream PR
  split.
- `rpms-rpc`'s pre-existing `ci.yml` checks out only itself, which cannot
  bundle against the `../vista-rpc` path dependency introduced on the
  `shared-infra`/`vista-support` branches — it will fail there until it is
  updated or replaced by this workflow (flagged on the PR #1 review card).

## References

- `docs/research/docker-vista-setup.md` — container setup, ports, synthetic
  credentials, probe patients
- `kanban/lakeraven-vista-github-actions-workflow.md`
- `kanban/lakeraven-vista-cprs-integration-tests.md`
