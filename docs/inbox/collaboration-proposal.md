---
title: "Collaboration Proposal: Lake Raven / Kimball Bighorse"
status: "draft"
version: "0.1.0"
description: "Proposed working relationship with Kimball Bighorse and the Lake Raven open-source health systems."
derived_from:
  - "docs/notes/buisness/lake-raven/lake-raven-engagement-2026-07-10.md"
  - "docs/notes/buisness/lake-raven/collaboration-workflow-design-2026-07-10.md"
---

# Collaboration Proposal: Lake Raven / Kimball Bighorse

## Contribution Model

- Open-source contributions to Lake Raven repositories. No immediate payment is expected and no pressure is placed on tribal resources.
- Contributions serve as public, reviewable evidence of current engineering credibility and as material for pitching other funded work.
- Kimball’s priorities and review capacity set the pace. The guiding principle is "Make haste slowly" / "Team turtle".

## Working Rhythm

- A short written weekly update plus a review/priority check when needed.
- A recurring 1–2 week call to review process, triage issues, and set the next bounded slice.
- The first call is split into two halves: recover shared context and current priorities, then instantiate the workflow once by labeling a small set of issues and selecting one `phase:ready` task.

## Division of Labor

- **Kimball** — discovery, specification, domain meaning, governance questions, and final acceptance.
- **Contributor** — translate selected work into executable slices: issue refinement, ADR drafts, tests, implementation, and pull requests.
- **Agents** — accelerate artifacts such as summaries, checklists, dependency traces, and draft ADRs. They do not invent authority, reinterpret sensitive constraints, or self-merge.

## Call Posture

- Peer-to-peer discovery plus concrete capacity, not a grand funding ask.
- Begin with the work already in motion: small, defined PRs to re-learn conventions and contribute cleanly.
- Ask for the operational frontier: "What are the one or two data boundaries or reporting translations consuming the most effort right now?"
- Offer a bounded division of labor: "If you are doing the stakeholder discovery and specifying the reconciliation problem, I can turn well-defined slices into reviewed implementation and tests."
- Frame eta-mu-sol as a direction that must learn from this reality, not a predetermined design.

## Near-Term Commitments

For the next 90 days, optimize for **durable shared evidence** rather than a comprehensive roadmap:

- Two or three merged PRs with responsive follow-through on review feedback.
- A short design note documenting one real data-flow boundary: source system, local meaning, mapping, validation, target exchange shape, errors, and stewardship owner.
- A conversation-derived list of unresolved governance questions that must be answered by tribal leadership and appropriate legal counsel.
- A public contribution record that demonstrates patient, consequential engineering inside a real system.

## Guiding Principle

> Next commitment = smallest contribution that creates durable shared evidence.

## Next Direct Question

> "Would it be useful if I maintained a cross-repository issue board and a lightweight contributor workflow—defined with you first—so you can set priorities and I can work through bounded, reviewable tasks without creating more coordination overhead?"
