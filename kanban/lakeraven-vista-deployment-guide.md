---
uuid: "lakeraven-vista-deployment-guide"
title: "Write production deployment guide for VistA-backed lakeraven-ehr"
status: incoming
priority: P2
labels: ["kind:docs", "domain:interop", "repo:lakeraven-ehr", "phase:implementation"]
created_at: "2026-07-17T00:00:00Z"
source: "docs/inbox/VistA Integration Roadmap for Lakeraven EHR.md"
points: 3
category: tasks
---
# Write production deployment guide for VistA-backed lakeraven-ehr

## Goal

Close the roadmap §Deployment Documentation gap: no production deployment
guide exists. The KIDS decision doc covers site-local VistA setup
(`docs/research/kids-package-decision.md` §5); this card covers the
application side.

## Scope

- Credential management: access/verify code handling, strict-by-default
  credential validation (rpms-rpc already raises on dev creds in production),
  secret-store integration patterns.
- Network: RPC broker firewall rules (CIA/XWB 9100, BMX 9200), source-IP
  restriction guidance.
- Transport security: SSL/TLS options (stunnel/VPN — the broker protocol is
  plaintext; document the honest options).
- Scaling: connection lifecycle under load, load-balancing considerations for
  stateful broker connections.
- SMART authorization server setup in production (Doorkeeper host config,
  JWKS for client_assertion verification — currently unverified, noted in
  `lakeraven-vista-smart-auth`).

## Acceptance Criteria

- [ ] Markdown guide in `docs/` covering all five scope areas
- [ ] Every claim traceable to code or cited external docs
- [ ] No real site, facility, or credential data

## Related

- `lakeraven-vista-kids-research` (VistA-side runbook)
- `lakeraven-vista-smart-auth` (JWKS unresolved item)
- `lakeraven-vista-va-authentication`
