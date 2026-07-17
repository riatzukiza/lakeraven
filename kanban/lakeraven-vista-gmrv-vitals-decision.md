---
uuid: "lakeraven-vista-gmrv-vitals-decision"
title: "Record decision: ORQQVI VITALS instead of GMRV for vitals mapping"
status: completed
priority: P3
labels: ["kind:adr", "kind:documentation", "domain:interop", "repo:vista-rpc", "phase:implementation"]
created_at: "2026-07-16T00:00:00Z"
source: "kanban/SPEC-ROADMAP.md"
points: 1
category: tasks
---

# Record decision: ORQQVI VITALS instead of GMRV for vitals mapping

## Goal

Roadmap task 2.5 names `GMRV` as the vitals RPC family, but the implemented
mapping uses `ORQQVI VITALS` (the CPRS GUI-standard vitals retrieval RPC,
verified live against VEHU with non-empty results). No `GMRV*` mapping exists
in `vista-rpc`. Record this as an explicit decision so the roadmap row is
closed by evidence rather than silently diverging.

## Scope

- Add a decision note (mapping comment + short section in
  `docs/research/va-vs-ihs-fileman-structures.md` or a dedicated note)
  explaining: ORQQVI VITALS is what CPRS GUI calls; GMRV VITAL/CAT/QUAL is the
  older Vitals-package RPC; both read the same GMRV VITAL MEASUREMENT file
  (#120.5).
- Cite M source for ORQQVI per ADR 0002.
- Note the condition under which a `GMV EXTRACT REC`/`GMRV` mapping would be
  added later (e.g., a target VistA that does not register ORQQVI).

## Acceptance Criteria

- [x] Decision recorded with M source citation
- [x] SPEC-ROADMAP task 2.5 row annotated (ORWLRR done; vitals via ORQQVI)
- [x] No code change required unless a gap is discovered

## Related

- `lakeraven-vista-map-orwlrr`
- `lakeraven-vista-observation-adapter`

## Progress

**2026-07-16** — Decision recorded.

- Verified in the running `lakeraven-vehu` container that RPC file #8994
  entry `ORQQVI VITALS` resolves to tag `FASTVIT^ORQQVI` (distinct from
  `ORQQVI VITALS FOR DATE RANGE` → `VITALS^ORQQVI`), both in
  `/home/vehu/r/ORQQVI.m`.
- Added `m.source "ORQQVI.m FASTVIT"` plus an explanatory comment block
  to the `:vitals` `DataMapper.define` in
  `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb` (M-source metadata
  was missing before this change).
- Wrote the decision note at
  `docs/research/vitals-rpc-decision.md`: ORQQVI is the CPRS-GUI vitals
  RPC family; GMRV VITAL/CAT/QUAL is the older Vitals-package RPC
  family; both read file #120.5 (`GMRV VITAL MEASUREMENT`) via
  `^PXRMINDX(120.5,...)`; stated the three conditions under which a
  GMRV mapping would be added later.
- SPEC-ROADMAP.md row 2.5 already carried the ORQQVI-vs-GMRV
  annotation pointing at this card (no further edit needed there).
- Flagged, but explicitly did not fix (out of scope for this card): the
  `:vitals` mapping's field order (`type, value, units, recorded_date`)
  does not line up with `FASTVIT^ORQQVI`'s real return shape
  (`IEN^abbrev^value^date`, no independent units piece) per
  `ORQQVI.m`'s `LSTVITAL` tag. Recommend a follow-up card with a
  live-verified fixture before relying on this mapping's field
  semantics in production.
- Tests: `cd vista-rpc && bundle exec rake test` → 129 runs, 460
  assertions, 0 failures, 0 errors, 0 skips (matches baseline).
  `bundle exec rubocop lib/vista_rpc/mappings/stock_vista.rb` shows
  144 pre-existing offenses in the file (double-quoted-string style,
  etc.); the added lines introduce no new offenses (they follow the
  file's existing double-quote convention used throughout).
- Committed in `vista-rpc` only: mapping comment + `m.source` line.
