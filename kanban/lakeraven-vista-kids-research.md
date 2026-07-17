---
uuid: "lakeraven-vista-kids-research"
title: "Research KIDS package distribution for VistA-side deployment"
status: done
priority: P3
labels: ["kind:research", "domain:interop", "repo:vista-rpc", "repo:rpms-rpc", "phase:research"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 2
category: tasks
---
# Research KIDS package distribution for VistA-side deployment

## Goal

Decide whether a VistA-side KIDS package is needed for production deployment.

## Scope

- Review KIDS format and installation procedures.
- Identify whether lakeraven-ehr needs any server-side RPCs, options, or
  security keys that would require a KIDS build.
- Document the decision and any follow-up work.

## Acceptance Criteria

- [x] Markdown decision doc in `docs/research/`
- [x] KIDS needed / not-needed conclusion with rationale
- [x] If needed, outline of package contents and build steps
- [x] No real site or facility data in examples

## Related

- `lakeraven-vista-docker-ci`
- `lakeraven-vista-github-actions-workflow`
- `lakeraven-vista-integration-epic`

---
Completed (2026-07-17), in review. Artifact: docs/research/kids-package-decision.md (315 lines). Conclusion: NOT NEEDED — pure RPC client over stock VA/base-IHS RPCs and stock broker context; production needs site-local runbook setup (§5), not a KIDS build. Flip conditions F1–F6 documented (custom RPC, narrow broker option, missing stock RPC like ORWLRR CUMULATIVE, Hakeem/YottaDB shim, server-side logic, cross-site config). External citations: VA VDL KIDS guides, Hardhats, BUILD #9.6 DD, XPDT source.

---
Skeptic review (2026-07-17): PASS → done. Doc verified: 12 mappings + both security_keys.rb files spot-checked, zero lakeraven-authored RPCs across all 213 mappings, hardhats.org KIDS citation fetched live and matches, runbook §5 uses synthetic placeholders.
