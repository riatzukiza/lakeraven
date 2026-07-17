# Lake Raven

A grounded, open-source collaboration with Kimball Bighorse on the Lake Raven
health systems for tribal governments.

## The Three Engines

| Repo | Type | Role | Key Dependency |
|---|---|---|---|
| [lakeraven-ehr](lakeraven-ehr/) | Rails engine | EHR connectivity & SMART auth | `rpms-rpc`, Doorkeeper |
| [corvid](corvid/) | Rails engine | Case management & workflows | FHIR adapter |
| [rook](rook/) | Rails engine | Population health & quality measures | FHIR R4 |
| [vista-rpc](vista-rpc/) | Ruby gem | VistA XWB/CIA broker client + stock mappings | none |
| [rpms-rpc](rpms-rpc/) | Ruby gem | IHS RPMS RPC layer | `vista-rpc` |

## Why This Exists

Lake Raven is the immediate, practical counterpart to the longer `eta-mu-sol`
vision. The goal is to learn from real tribal health data workflows, contribute
cleanly to existing open-source systems, and build public evidence for
sovereign, interoperable infrastructure.

## Engagement Model

- Open-source contributions under the existing repository licenses.
- No immediate payment expected; no pressure on tribal resources.
- Contributions build credibility and provide real problems to solve.
- If the work lands with a paying client, deployment terms are negotiated
  separately.

## How This Space Is Organized

This meta-repository tracks the five Lake Raven modules as **git submodules**
(pinned to the working branches of the current slice):

- `lakeraven-ehr/`, `corvid/`, `rook/`, `vista-rpc/`, `rpms-rpc/` — the upstream
  repositories (`lakeraven/*`), cloned with `git submodule update --init`.
- `docs/` — research, designs, specs, and notes for this engagement.
- `kanban/` — locally-versioned kanban tasks that reference upstream issues
  without contaminating their history.
- `AGENTS.md` — system instructions for anyone or anything working here.
- `PROCESS.md` — the project-management methodology.

## Workflow

1. **Research** — ground decisions in literature, regulations, and upstream code.
2. **Design** — capture architecture decisions and high-level approach.
3. **Spec** — turn designs into implementation-ready slices.
4. **Task** — track work in the local kanban; link to upstream issues.
5. **Implement** — contribute via normal PR channels in the upstream repos.

See `PROCESS.md` for the full methodology and `AGENTS.md` for contributor rules.

## Communication Rhythm

- Weekly written update.
- Review/priority check when needed.
- Recurring 1–2 week call to triage issues and set the next slice.

## First Step

Read `AGENTS.md`, then `PROCESS.md`, then the upstream `README.md` and
`CONTRIBUTING.md` in the repository you will touch first.
