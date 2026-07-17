---
uuid: "lakeraven-vista-fork-workflow"
title: "Configure fork remotes and per-repo feature branches"
status: done
priority: "P0"
labels: ["kind:chore", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "repo:lakeraven-ehr", "phase:ready"]
created_at: "2026-07-15T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 1
category: "tasks"
---
# Configure fork remotes and per-repo feature branches

## Goal

Set up the local repos so we can push to personal forks and iterate fast, then split work into upstream PRs later.

## Fork Status

| Repo | Upstream | Working Fork | Fork OK? |
|---|---|---|---|
| `vista-rpc` | `lakeraven/vista-rpc` | `riatzukiza/vista-rpc` | ✅ Recreated from Ruby repo |
| `rpms-rpc` | `lakeraven/rpms-rpc` | `riatzukiza/rpms-rpc` | ✅ Yes |
| `lakeraven-ehr` | `lakeraven/lakeraven-ehr` | `riatzukiza/lakeraven-ehr` | ✅ Yes |

## Setup Steps

For `rpms-rpc` and `lakeraven-ehr`:

```bash
cd /home/err/spaces/lakeraven/<repo>
git remote add riatzukiza git@github.com:riatzukiza/<repo>.git
git fetch riatzukiza
git checkout -b vista-support main
```

For `vista-rpc`:

```bash
cd /home/err/spaces/lakeraven/vista-rpc
git fetch origin
git checkout -b vista-support origin/shared-infra
# Fork was recreated from lakeraven/vista-rpc (Ruby); remote added below.
git remote add riatzukiza git@github.com:riatzukiza/vista-rpc.git
```

## Acceptance Criteria

- [x] `riatzukiza` remote added for `rpms-rpc` and `lakeraven-ehr`
- [x] `vista-support` branch exists in all three local repos
- [x] `vista-rpc` branch starts from `origin/shared-infra` (PR #1)
- [x] `vista-rpc` fork mismatch resolved and branch pushed

## Related

- `lakeraven-vista-pr1-review`
- `lakeraven-vista-rpms-dependency`
- `lakeraven-vista-backend-abstraction`

---
Resolved the fork mismatch by deleting `riatzukiza/vista-rpc` (Java parent) and recreating it from `lakeraven/vista-rpc` (Ruby). Pushed `vista-support` branches to all three `riatzukiza` forks.

