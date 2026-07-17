# Lake Raven Project Process

This document describes how work flows in `spaces/lakeraven`. It is a local
project-management methodology that mirrors the upstream repositories without
contaminating their history.

## Information Flow

```
Research  →  Design  →  Spec  →  Kanban Task  →  Upstream PR
   ↑                                       ↓
   └────────────── Evidence ───────────────┘
```

### Research

- **Purpose:** Ground decisions in literature, regulations, upstream code, and
  tribal governance context.
- **Location:** `docs/research/`
- **Output:** A research notebook with citations, claims, and a clear boundary
  between what is known and what is uncertain.
- **Trigger:** Before any design decision that crosses a domain, regulatory, or
  governance boundary.

### Design

- **Purpose:** Capture architectural decisions and high-level approach.
- **Location:** `docs/designs/`
- **Output:** A design document with context, alternatives, decision, and
  consequences. Link to research notebooks.
- **Trigger:** When a new architecture question appears, or when an existing ADR
  needs updating.

### Spec

- **Purpose:** Turn a design into an implementation-ready slice.
- **Location:** `docs/specs/`
- **Output:** A spec with acceptance criteria, test plan, affected files, and
  risk labels.
- **Trigger:** When a design is ready to become one or more kanban tasks.

### Kanban Task

- **Purpose:** Track the lowest-level implementation slices.
- **Location:** `kanban/tasks/`
- **Output:** A task file with frontmatter, description, acceptance criteria,
  and links to upstream issues/PRs.
- **Trigger:** When a spec is ready to implement, or when a chore is identified
  in `PROCESS.md`.

### Upstream PR

- **Purpose:** Deliver the actual change to the Lake Raven repositories.
- **Location:** `lakeraven-ehr/`, `corvid/`, `rook/`
- **Output:** A focused PR that references the local kanban task and upstream
  issue.

---

## Kanban State Machine

Keep **phase** as the state. Each task has exactly one phase label.

| Phase | Meaning | Entry condition |
|---|---|---|
| `discovery` | Problem or opportunity identified, not yet fully understood | Task created |
| `decision` | Requires an architecture, policy, or ownership decision | Evidence and question recorded |
| `ready` | Clear scope, acceptance criteria, and owner; ready to implement | Decision and authority defined |
| `implementation` | Work is actively being done | Contributor claims task |
| `validation` | Change prepared, awaiting verification | Tests/docs ready |
| `review` | Under maintainer review | Checks pass |
| `blocked` | External dependency or authority required | Specific blocker written |
| `done` | Accepted and closed | Reviewer accepts evidence |

### Transitions

| From → To | Required proof | Authority |
|---|---|---|
| `discovery → decision` | Problem statement, sources, unknowns, alternatives | Any contributor can prepare; maintainer confirms framing |
| `decision → ready` | Decision, acceptance criteria, scope, risk labels, test plan | Kimball or named delegate |
| `ready → implementation` | Assignee, instructions read, no unresolved PHI uncertainty | Contributor |
| `implementation → validation` | Minimal change, tests, docs/ADR updates as needed | Contributor |
| `validation → review` | Required commands pass, evidence linked, PR describes scope | Contributor |
| `review → done` | Authorized review acceptance | Reviewer with repo authority |
| `any → blocked` | Specific blocker, owner, and unblocking condition | Any contributor |
| `blocked → decision` | Blocker requires policy/scope/ownership decision | Named authority |

**Important:** Agents can prepare transition evidence, but they cannot invent
authority, change risk classification, or mark external reality as validated.

---

## Task Taxonomy

Start with a small label vocabulary. Add labels only after the first iteration
proves they are needed.

| Dimension | Labels | Meaning |
|---|---|---|
| **Priority** | `p0-blocker`, `p1-next`, `p2-planned`, `p3-exploratory` | Order of attention |
| **Domain** | `domain:interop`, `domain:case-management`, `domain:reporting`, `domain:adapter-vault`, `domain:governance`, `domain:developer-experience` | Business or technical boundary |
| **Phase** | `phase:discovery`, `phase:decision`, `phase:ready`, `phase:implementation`, `phase:validation`, `phase:review`, `phase:blocked`, `phase:done` | Current workflow state |
| **Work kind** | `kind:adr`, `kind:research`, `kind:design`, `kind:feature`, `kind:bug`, `kind:test`, `kind:documentation`, `kind:chore` | Expected work product |
| **Risk** | `risk:phi`, `risk:security`, `risk:governance`, `risk:migration`, `risk:external-dependency` | Requires named review |
| **Repository** | `repo:corvid`, `repo:lakeraven-ehr`, `repo:rook` | Cross-repository board |

---

## Communication Rhythm

- **Weekly update:** Short written summary of what moved, what is blocked, and
  what is next.
- **Priority check:** As needed when a task is ready for review or a decision is
  blocked.
- **Recurring call:** Every 1–2 weeks to review process, triage issues, and set
  the next bounded slice.

### Call Structure

1. **Recover shared context.** What is blocked? What has Kimball learned from
   tribal partners? What is strategically important?
2. **Instantiate workflow once.** Label a small set of existing upstream
   issues, select one `phase:ready` task, and define the evidence required to
   advance it.
3. **Set next slice.** Agree on the next bounded task and who owns it.

---

## Upstream Issue Hygiene

- Do not mass-sync upstream issues into the local board.
- Reference upstream issues by number and URL in local task frontmatter.
- Use the local board to connect upstream work to `eta-mu-sol` objectives.
- Add local-only context (governance, tribal sovereignty, downstream vision) in
  local tasks, not in upstream issues.

---

## Agent Collaboration Rules

- Read `AGENTS.md` before every session.
- Read the target repository's `README.md`, `CONTRIBUTING.md`, and relevant ADRs
  before planning.
- Work only on a task in `phase:ready` or `phase:implementation`.
- Record assumptions, commands run, evidence, and unresolved questions in the
  PR.
- Stop when data classification, consent, or retention expectations are unclear.
- Never self-merge or silently reinterpret a sensitive constraint.

---

## Process Improvement

Review this process every 2–4 weeks or after every major delivered slice. Ask:

- Are phases being crossed with adequate evidence?
- Are labels actually used, or are they noise?
- Is Kimball's review burden going down?
- Is the local board staying honest without duplicating upstream issues?
- Are agent outputs reducing coordination work or adding it?

Update `PROCESS.md` based on what is learned.
