---
uuid: "lakeraven-vista-test-coverage-95"
title: "Measure and reach 95%+ hermetic test coverage"
status: incoming
priority: P3
labels: ["kind:chore", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Measure and reach 95%+ hermetic test coverage

## Goal

Close the roadmap §Success Metrics gap: "95%+ code coverage with hermetic
tests" is unmeasured — no coverage tooling exists in any of the three
codebases.

## Scope

- Add SimpleCov (or equivalent) to vista-rpc, rpms-rpc, and lakeraven-ehr
  test helpers, off by default or behind an env flag so normal runs stay fast.
- Produce baseline coverage numbers per repo; document them.
- Add tests for the lowest-covered files until each repo is ≥95% lines, or
  document a justified per-repo target below 95% for maintainer sign-off.
- Optionally surface coverage in CI artifacts (no hard gate without
  maintainer approval).

## Acceptance Criteria

- [ ] Coverage tooling present and documented in all three repos
- [ ] Baseline numbers recorded on this card
- [ ] ≥95% line coverage per repo, or documented exception
- [ ] All suites remain green; no tests deleted or skipped to inflate numbers

## Related

- `lakeraven-vista-rpc-coverage-80`
