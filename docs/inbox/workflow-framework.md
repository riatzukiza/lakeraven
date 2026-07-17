---
title: "Workflow Framework: Lake Raven Collaboration"
status: "draft"
version: "0.1.0"
description: "Task taxonomy, state machine, and agent collaboration rules for the Lake Raven engagement."
derived_from:
  - "docs/notes/buisness/lake-raven/collaboration-workflow-design-2026-07-10.md"
  - "docs/notes/dev/agents-task-taxonomy-state-machine-2026-07-10.md"
---

# Workflow Framework: Lake Raven Collaboration

## Goal

Make the human workflow explicit, legible to agents, and mechanically translatable later—without adding coordination overhead for Kimball.

## Three Operating Modes

| Mode | Purpose | Authority Model | Agent Role |
|---|---|---|---|
| **Collaborative Lake Raven** | Work in Kimball's repositories per their stated priorities | Maintainer/domain lead decides priority, acceptance, and governance | Research, plan, implement claimed scope, test, prepare PR; never self-merge or reinterpret sensitive constraints |
| **Solo eta-mu-sol** | Explore own concepts, tools, and contracts | Self-decided scope and acceptance | Broader prototyping permitted, but boundary contracts still apply |
| **Agentic execution** | Transform explicit human intent into inspectable artifacts | Human specifies goal, allowed actions, and approval gates | Generate drafts, run allowed checks, preserve provenance, surface uncertainty, stop at authority boundaries |

## Shared Task Taxonomy

Start with a deliberately small label vocabulary. Add labels only after the first iteration proves they are needed.

| Dimension | Initial Labels | Meaning |
|---|---|---|
| **Priority** | `p0-blocker`, `p1-next`, `p2-planned`, `p3-exploratory` | Ordering of attention, not permanent roadmap rank |
| **Domain** | `domain:interop`, `domain:case-management`, `domain:reporting`, `domain:adapter-vault`, `domain:governance`, `domain:developer-experience` | Primary business or technical boundary affected |
| **Phase** | `phase:discovery`, `phase:decision`, `phase:ready`, `phase:implementation`, `phase:validation`, `phase:review`, `phase:blocked`, `phase:done` | Current workflow state |
| **Work Kind** | `kind:adr`, `kind:research`, `kind:design`, `kind:feature`, `kind:bug`, `kind:test`, `kind:documentation`, `kind:chore` | Expected evidence or work product |
| **Risk** | `risk:phi`, `risk:security`, `risk:governance`, `risk:migration`, `risk:external-dependency` | Requires named review; cannot be silently accelerated |
| **Repository** | `repo:corvid`, plus one per other repository | Enables one cross-repository board without pretending the codebases are one system |

## Task State Machine

`phase` is the state. An issue must have exactly one phase label.

```mermaid
stateDiagram-v2
    [*] --> Discovery

    Discovery --> Decision: evidence and question recorded
    Discovery --> Blocked: missing access, context, or authority
    Decision --> Ready: authority and acceptance evidence defined
    Decision --> Discovery: more evidence needed

    Ready --> Implementation: contributor claims bounded slice
    Implementation --> Validation: change and tests/documentation prepared
    Implementation --> Blocked: constraint or dependency found
    Validation --> Review: checks pass; evidence attached
    Validation --> Implementation: evidence inadequate or checks fail

    Review --> Done: authorized review accepts evidence
    Review --> Implementation: changes requested
    Review --> Blocked: decision/review dependency absent

    Blocked --> Discovery: new information required
    Blocked --> Decision: authority resolves uncertainty
    Done --> [*]
```

### Transition Law

| Transition | Required Proof | Actor Authority |
|---|---|---|
| `discovery → decision` | Problem statement, sources/observations, unknowns, candidate alternatives | Any contributor can prepare; domain lead confirms framing |
| `decision → ready` | Decision or delegated authority, acceptance criteria, scope, risk labels, tests/doc plan | Kimball or named delegate |
| `ready → implementation` | Assignee, repo instructions read, no unresolved PHI/governance uncertainty | Contributor |
| `implementation → validation` | Minimal change, tests, documentation/ADR updates as appropriate, no raw sensitive data | Contributor |
| `validation → review` | Required commands pass, evidence linked, PR describes scope and constraints | Contributor |
| `review → done` | Authorized review acceptance and any follow-up captured as separate issues | Reviewer with repository authority |
| `any → blocked` | Specific blocker, its owner, and the next condition for unblocking | Any contributor |
| `blocked → decision` | Blocker requires policy, scope, or ownership decision | Named decision authority |

> Agents can prepare transition evidence; agents cannot invent authority, change a risk classification, or mark external reality as validated.

## ADR-to-Work Map

Because many open Corvid issues are ADR refinement tasks, a high-value first artifact is an **ADR-to-work map**:

| ADR Field | Board Representation | Agent-Safe Assistance |
|---|---|---|
| Decision to make | Issue/epic title | Extract decision statements and open questions |
| Context and evidence | Linked research, code, schemas, and stakeholder notes | Summarize sources while retaining links and uncertainty |
| Alternatives | Explicit option cards | Identify implementation surfaces affected by each option |
| Decision authority | Named accountable person or governance forum | None—authority must be supplied by people |
| Consequences | Dependencies, migration work, and risks | Create a preliminary dependency trace |
| Acceptance evidence | ADR approval, test, migration, or external validation | Draft checklists and trace requirements to tests |

## AGENTS.md Shape

Proposed compact structure, inherited by each repository and overridden only where local facts differ:

```markdown
# Agent Instructions

## Mission and authority
- This repository serves [stated program/domain purpose].
- Maintainers decide priority, architecture, domain meaning, and acceptance.
- Agents may prepare evidence and changes; they may not invent requirements or claim approval.

## Required reading
- Read README.md, CONTRIBUTING.md, applicable ADRs, and the assigned issue before planning.
- If instructions conflict, stop and ask a maintainer; do not choose silently.

## Data and safety contracts
- [Exact Corvid PHI/tokenization/sanitization rules.]
- Never use real, realistic-looking, or externally sourced personal/clinical data in tests, logs, prompts, commits, or issues.
- Stop when data classification, consent, or retention expectations are unclear.

## Workflow
- Work only on an assigned issue in `phase:ready`.
- Record assumptions, commands run, evidence, and unresolved questions in the PR.
- Use the state-transition rules in `docs/contributor-workflow.md`.

## Validation and pull requests
- [Exact repository commands, test expectations, style rules, PR template.]
- Keep changes minimal; do not mix unrelated refactors.
```

## Katamorph Translation

Only translate the agreed human workflow into Katamorph contracts after one or two real iterations. The correct split:

- **Category** — possible task states, issue attributes, events, roles, artifacts, and transitions.
- **Contract** — evidence and authority that make a specific transition admissible right now.
- **Projection** — locally synchronized Kanban state derived from labels, ADRs, PRs, reviews, and blockers.
- **Observation** — deviations between intended workflow and actual practice; candidates for refinement, not automatically violations.

## First-Call Deliverables

1. One communication rhythm (weekly update + review check).
2. One initial board artifact: a map of open ADR/refinement issues to status, dependency, owner, and next decision.
3. One next bounded slice: an ADR refinement, reconnaissance note, or small implementation PR that unblocks a documented decision.

## References

- Raw workflow notes: `docs/notes/buisness/lake-raven/collaboration-workflow-design-2026-07-10.md`
- Raw taxonomy/state-machine notes: `docs/notes/dev/agents-task-taxonomy-state-machine-2026-07-10.md`
- PHI safety contracts: `phi-safety-contracts.md`
- Collaboration proposal: `collaboration-proposal.md`
