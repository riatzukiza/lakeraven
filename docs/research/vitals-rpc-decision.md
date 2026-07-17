# Decision record: vitals via ORQQVI VITALS, not GMRV

Status: recorded (decision), not a full research notebook — this is a
narrow M-source verification note supporting kanban card
`lakeraven-vista-gmrv-vitals-decision`.

Date: 2026-07-16

## Question

`kanban/SPEC-ROADMAP.md` task 2.5 names `GMRV` as the vitals RPC family for
`vista-rpc`. The implemented mapping (`vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`,
`DataMapper.define(:vitals)`) instead calls `ORQQVI VITALS`. Is this a
divergence that needs correcting, or an intentional, defensible choice?

## What is known (verified against the VEHU container)

The RPC file (#8994) global was searched directly in the running
`lakeraven-vehu` container (`docker exec lakeraven-vehu strings
/home/vehu/g/vehu.dat | grep 'ORQQVI VITALS'`). Two distinct RPC entries
exist:

```
ORQQVI VITALS^FASTVIT^ORQQVI^2^R
ORQQVI VITALS FOR DATE RANGE^VITALS^ORQQVI^2^R
```

RPC-file convention is `NAME^TAG^ROUTINE^...`, so:

- **`ORQQVI VITALS`** → tag `FASTVIT^ORQQVI` — "return patient's most
  recent vital measurements in date range" (per the routine's own
  header comment in `ORQQVI.m`, confirmed live in the container at
  `/home/vehu/r/ORQQVI.m`, line 68).
- **`ORQQVI VITALS FOR DATE RANGE`** → tag `VITALS^ORQQVI` — a related
  but distinct entry point (line 13 of the same routine), same routine
  file.

Both tags are part of `ORQQVI.m` ("SLC/STAFF - Functions which return
patient vital and I/O data"), which is the RPC routine backing CPRS
GUI's own vitals display (ORQQVI = "OR" = CPRS Order Entry/Results
Reporting namespace; "QQ" = query; "VI" = vitals/I&O). This is the same
family already used for other CPRS-GUI-standard RPCs mapped in
`stock_vista.rb` (`ORQQAL` allergies, `ORQQCN` consults, `ORWLR`/`ORWLRR`
labs, `ORWRP` reports).

`GMRV` is the namespace of the older, separate **Vitals/Measurements
package** (`GMRV VITAL MEASUREMENT`, file #120.5 — file number confirmed
by `ORQQVI.m`'s own references to `^PXRMINDX(120.5,...)` and
`GMRV VITAL MEASUREMENT` package globals). Classic Vitals-package RPCs
in this family include `GMRV VITAL/CAT/QUAL` and `GMV EXTRACT REC`,
called by legacy VistA vitals-entry screens and some reporting tools
predating CPRS's own vitals viewer.

**Both families read the same underlying data**: `ORQQVI.m`'s tags
(`FASTVIT`, `VITALS`, `XVITAL`) resolve vital readings by walking
`^PXRMINDX(120.5,"PI",DFN,...)`, the cross-reference into file #120.5
(`GMRV VITAL MEASUREMENT`) — the same file the `GMRV` package RPCs read
and write directly. There is one vitals data store; ORQQVI and GMRV are
two different RPC-layer views onto it.

## Decision

Keep `ORQQVI VITALS` (tag `FASTVIT^ORQQVI`) as the vitals mapping. This
is not a shortcut around the roadmap's intent — it is the RPC CPRS GUI
itself calls to render vitals, it was live-verified against VEHU with
non-empty results, and it is consistent with every other CPRS-GUI-family
RPC already mapped in this codebase (`ORQQAL`, `ORQQCN`, `ORWLR*`).
`GMRV VITAL/CAT/QUAL` is the older Vitals-package RPC surface, used by
non-CPRS callers; there is no functional gap today because both read
file #120.5 and `ORQQVI` is confirmed present and responsive.

`m.source "ORQQVI.m FASTVIT"` has been added to the mapping definition
in `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb` per the routine
verification policy (vista-rpc's analogue of rpms-rpc ADR 0002,
"Verified routine policy": every RPC mapping must cite the M routine and
tag it was verified against).

### When to add a `GMRV`/`GMV EXTRACT REC` mapping later

Add a `GMRV VITAL/CAT/QUAL` (or `GMV EXTRACT REC`) mapping only if:

1. A target VistA/OpenVista instance does not register the `ORQQVI`
   RPC context (e.g., a stripped-down or non-CPRS-context site), or
2. A consumer needs vitals-package-specific semantics that `ORQQVI`
   does not expose (e.g., writing new vitals, not just reading; or
   qualifiers/entered-by metadata that `FASTVIT`'s terse return line
   drops), or
3. Live verification against a specific site shows `ORQQVI VITALS`
   returning stale/incomplete data that `GMRV` resolves.

Until one of those is true, adding a second vitals RPC family is
premature — it would duplicate the reads against file #120.5 without a
concrete new capability (see `AGENTS.md`, "No premature abstraction").

## Open gap noted during verification (not fixed here, out of scope)

`FASTVIT^ORQQVI`'s actual return line format, per `ORQQVI.m` (`LSTVITAL`
tag, called by `FASTVIT`) is:

```
IEN^TYPE-ABBREV^VALUE^DATE/TIME   (temperature rows append ^VALUE-with-unit^(celsius))
```

i.e. **IEN, abbreviation, value, date** — with no independent "units"
piece for most vital types. The current mapping in `stock_vista.rb`
declares fields as `type, value, units, recorded_date` (field 0 = type).
That does not line up one-to-one with the real routine's first piece
being the file #120.5 IEN, not the type abbreviation. The existing unit
test (`test/vista_rpc/clinical_api_test.rb`) exercises a hand-built
mock string (`'BP^120/80^mm[Hg]^3250115'`) rather than a fixture pulled
from live `FASTVIT^ORQQVI` output, so this discrepancy was not caught.

This is a real, separate finding — flagged here for a follow-up kanban
card, not corrected in this change, since this card's scope is the
GMRV-vs-ORQQVI *decision* and M-source citation, not a field-mapping
fix. Fixing the field mapping needs a live-verified fixture and its own
test-plan/acceptance criteria.

## Sources

- `docker exec lakeraven-vehu strings /home/vehu/g/vehu.dat | grep 'ORQQVI VITALS'`
  — RPC file (#8994) entries, run 2026-07-16.
- `/home/vehu/r/ORQQVI.m` inside the `lakeraven-vehu` container — routine
  source, tags `VITALS`, `FASTVIT`, `XVITAL`, `LSTVITAL`.
- `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb` — existing mapping
  and other CPRS-GUI-family (`ORQQAL`, `ORQQCN`, `ORWLR*`) mappings for
  comparison.
- `vista-rpc/test/vista_rpc/clinical_api_test.rb` — existing vitals
  mock/test.
- `rpms-rpc/docs/adr/0002-verified-routine-policy.md` — sibling repo's
  verified-routine-policy ADR, used here as the applicable precedent
  since vista-rpc does not maintain a separate numbered ADR set.

## Uncertain / not verified here

- Whether `GMRV VITAL/CAT/QUAL` and `GMV EXTRACT REC` RPC names are
  literally registered in this VEHU instance's RPC file was not
  checked (a `strings` grep for `GMRV` did not target file #8994
  specifically); the decision does not depend on their absence, only
  on `ORQQVI VITALS` being present and correct, which was confirmed.
- Field #120.5's exact subfile structure (qualifiers, entered-by) was
  not fully walked; only its role as the shared read target was
  confirmed via `^PXRMINDX(120.5,...)` cross-reference use in
  `ORQQVI.m`.
