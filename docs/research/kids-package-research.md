# KIDS Package Research: Does lakeraven-ehr Need a VistA-Side Build?

Status: research notebook (PROCESS.md "Research" stage)
Related kanban: `lakeraven-vista-kids-research` (this card), `lakeraven-vista-verify-lab-report-rpcs`,
`lakeraven-vista-orqqpl-status-context`, `lakeraven-vista-orqqps-orstrtdt-context`,
`lakeraven-vista-map-orwlrr`, `lakeraven-vista-extract-stock-rpcs`, `lakeraven-vista-rpc-coverage`.

## 1. What is KIDS?

**KIDS (Kernel Installation and Distribution System)** is the standard VA
Kernel mechanism (introduced in Kernel V8.0) for packaging, transporting, and
installing VistA software — routines, and non-routine "entities" such as
OPTIONs, PROTOCOLs, SECURITY KEYs, TEMPLATEs, and FileMan file/field
definitions. It replaced the older `DIFROM`/global-export mechanism, which had
size limits and no verification story.[^kids-krn][^kids-va-sm]

### 1.1 Build

A **Build** is a named, versioned bundle of components a package developer
selects using the KIDS "Build" menu (`XPD BUILD`). The developer:

1. Creates or updates a build entry in the `^XPD` global.
2. Adds components to the build: routines, options (menus/broker contexts),
   security keys, RPCs (via the option's RPC multiple), templates, protocols,
   FileMan file/field/data dictionary entries, bulletins, mail groups, etc.
3. Optionally attaches **Environment Check**, **Pre-Install**, and
   **Post-Install** routines that run on the target system to validate
   prerequisites (e.g., "is package X v2.0+ installed?") and perform
   non-FileMan-representable setup.
4. Runs a **Build Verification** step that checks the build is internally
   consistent (referenced routines/entities actually exist, checksums are
   current) before export.[^kids-krn]

### 1.2 Transport

The build is serialized into a **Transport Global** (`^XTMP`/host-file
representation of `^XPD` build data plus routine bodies), then either:

- written to a **host file** (a `.KID` text file) and moved to the target site
  by FTP, removable media, or a software distribution system, or
- packaged into a **MailMan message** and sent over the VA's Mailman network
  between sites/domains.[^kids-krn][^kids-hardhats]

### 1.3 Install

At the target site, install is a three-phase process run from the KIDS
"Installation" menu (`XPD MAIN`):

1. **Load a Distribution** — reads the host file/mailman message into the
   local `^XTMP`/`^XPD` staging area and shows a manifest of what it contains.
2. **Verify Checksums** — confirms routine checksums match what the build
   declared (protects against transmission corruption or unauthorized
   tampering).
3. **Install Package(s)** — walks an install menu that lets the site IRM
   schedule the install (immediately or via TaskMan), runs the
   Environment Check, compiles/loads routines, creates or updates the
   FileMan/Kernel entities (options, RPCs, security keys, templates,
   protocols), and finally runs the Post-Install routine.[^kids-krn][^kids-va-sm]

KIDS is the correct tool whenever a package needs to ship **new M code**
(routines) or **new non-routine kernel entities that must exist identically
and auditably across many sites** (a new RPC definition backed by a new
routine/tag, a new security key, a new broker option). It is *not* required
for actions a local site can already perform through ordinary FileMan/Kernel
menu editing of entities that already exist.

## 2. RPC registration mechanics (the part this card turns on)

A VistA/RPMS **Remote Procedure** is an entry in the `REMOTE PROCEDURE` file
(`#8994`). Each entry names a routine + tag/label (the actual M source the RPC
calls) and carries flags (e.g., whether it's flagged "Controlled
Subscription"/available without explicit option registration).

A **Broker context/option** — e.g. `OR CPRS GUI CHART` — is an entry in the
`OPTION` file (`#19`) of type "B" (Broker). Each broker option carries an **RPC
multiple**: a list of which `#8994` entries a client is allowed to call after
it creates that context via `XWB CREATE CONTEXT`, plus an optional
`SECURITY KEY` (`#19.1`) pointer per RPC that further locks it to users
holding that key.[^rpc-help-option][^rpc-broker-dg]

This produces two structurally different failure modes, both of which the
VEHU probe (`docs/research/vehu-shape-probe-report.md`) surfaces as generic
"missing" results, but which have very different remediation paths:

| Server response | Meaning | Fix |
|---|---|---|
| `Remote Procedure 'X' doesn't exist on the server` | `#8994` lookup (`^XWB(8994,"B",...)`) found nothing — the RPC entry itself is absent from this system | Either (a) the RPC name is wrong/an alias and the fix is in `vista-rpc`/`rpms-rpc` mapping code, or (b) the underlying VA package (Lab, Radiology, TIU/Reports) that would define this RPC and its routine is not installed/patched on this system — remediation is installing/patching **that VA package**, not something lakeraven-ehr authors |
| `Remote procedure not registered to application` / a context-authorization error | The RPC entry exists in `#8994`, but is not in the RPC multiple of the option the client's context is currently using | Site-local **FileMan/Kernel menu edit** of the `OPTION` file's RPC multiple (`RPC HELP OPTION ENTRY` style edit) — adds an existing RPC to an existing option's allow-list. No new M code, no KIDS build. This can be done via the standard Kernel "Edit an Option" menu without exporting/installing a package.[^rpc-help-option] |

Both `vista-rpc` (`vista-rpc/lib/vista_rpc/client.rb` inherited pattern) and
`rpms-rpc` (`rpms-rpc/lib/rpms_rpc/client.rb:182`, `create_context(option_name
= "OR CPRS GUI CHART")`) always create context as `OR CPRS GUI CHART` — the
standard, stock CPRS GUI broker option shipped with every VistA/RPMS system.
Neither library defines or expects a custom broker option of its own.

## 3. Applying this to the VEHU probe results

`docs/research/vehu-shape-probe-report.md` (2026-07-16, VEHU host
`127.0.0.1:9430`, context `OR CPRS GUI CHART`) shows 7 RPCs as `missing`, all
with the `... doesn't exist on the server` message:

- `ORWRP TYPES`
- `ORQQPL LIST` *(this one is actually `exception`, not `missing` — see §3.2)*
- `ORWLRR CUMULATIVE`
- `ORWLRR LAB REPORT`
- `ORWLRR LAB REPORTS`
- `ORWLR REPORT TEXT`
- `ORWRP GET REPORT`
- `ORWRA REPORT LIST`

Per §2, `doesn't exist on the server` means these `#8994` entries are absent
from this VEHU image, not merely un-registered from the `OR CPRS GUI CHART`
option. That distinction matters for the KIDS decision:

### 3.1 Names that are corrected aliases, not KIDS gaps

`lakeraven-vista-map-orwlrr` (completed) already corrected one of these:
the historical alias `ORWLRR RESULT LIST` was wrong; the real VA RPC is
`ORWLRR INTERIM`. The current probe shows the *sibling* alias confusion is
not fully resolved — `ORWLR REPORT LISTS` (singular `ORWLR`, no double-R)
returns `ok`, while `ORWLRR LAB REPORT`, `ORWLRR LAB REPORTS`, and `ORWLR
REPORT TEXT` all come back `missing`, and `ORWRP REPORT TEXT` (not `ORWLR
REPORT TEXT`) returns `ok`. This pattern — one correctly-named RPC works,
near-miss spellings don't — is strong evidence that most of the "missing" lab
report and "reports" RPCs above are **naming/mapping bugs in the DataMapper
definitions**, not evidence that the underlying VA Lab/TIU/Reports packages
are absent. This is a `vista-rpc` code-correction task (in scope for a future
verification card, following the same pattern as `lakeraven-vista-map-orwlrr`
and `lakeraven-vista-verify-lab-report-rpcs`), **not** a KIDS build.

### 3.2 Failures that are context/data setup, not registration

`ORQQPL LIST` (`Undefined local variable: STATUS`) and `ORQQPS LIST`
(`Undefined local variable: ORSTRTDT`) are M runtime errors inside code that
*did* execute — these RPCs exist and are registered; they're failing because
some precondition variable a caller/init step is expected to set isn't set on
this VEHU image. `lakeraven-vista-orqqpl-status-context` and
`lakeraven-vista-orqqps-orstrtdt-context` (both `ready`) already scope this as
a context/data-seeding investigation, explicitly preferring a "read-only/context
fix" over any new M code. If the eventual fix is "call RPC Y first to
initialize the outpatient pharmacy or problem list session," that's a client-side
call-order fix in `vista-rpc`/`rpms-rpc`, not a KIDS package either.

### 3.3 `ORWRA REPORT LIST` and `ORWRP TYPES`

These are plausibly real stock VA RPCs (Radiology and Reports/TIU package
namespaces respectively) that are absent because the VEHU demo image doesn't
have the full Radiology/Reports package patch level installed — VEHU is a
demonstration/training image, not a fully-patched production VistA. This is
the one case in the current probe where "the RPC doesn't exist yet" could
plausibly mean "not on *this test rig*" rather than "wrong name." It cannot be
distinguished from a genuine naming bug without either (a) checking the
FOIA-RPMS/VA routine source per ADR 0002, or (b) probing a more fully-patched
VistA instance. This is recorded as an open question in §5 — it does not
change the overall recommendation, because either resolution (fix the name,
or note the package isn't installed on this test image) is something a
**site's own package installation status** or a **mapping fix**, not
something lakeraven-ehr would need to KIDS-package itself.

## 4. Does lakeraven-ehr need to author/distribute a KIDS package?

Evaluated against the three things a KIDS build exists to carry:

| KIDS payload type | Does lakeraven-ehr need one? | Evidence |
|---|---|---|
| **Custom RPCs** (new M routine + new `#8994` entry) | No | `vista-rpc` maps only pre-existing stock VA RPC names (`ORWPT*`, `ORQQ*`, `ORWLRR*`, `TIU*`, etc. — see `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`). `rpms-rpc` maps pre-existing IHS RPMS RPCs (`BHDPTRPC*`, `BMC*`, `BEHO*`, etc.) that already ship as part of the IHS RPMS distribution — those are *IHS's* KIDS patches, not something lakeraven authors. Neither library defines a new routine or a new `#8994` entry. |
| **Custom Options** (new broker context) | No | Both `vista-rpc` and `rpms-rpc` `create_context` default to, and every test/probe uses, the stock `OR CPRS GUI CHART` option (`rpms-rpc/lib/rpms_rpc/client.rb:182`). No lakeraven-specific broker option is defined anywhere in the codebase. |
| **Security Keys** | No | `VistaRpc::SecurityKeys::REGISTRY` and `RpmsRpc::SecurityKeys::REGISTRY` (`vista-rpc/lib/vista_rpc/security_keys.rb`, `rpms-rpc/lib/rpms_rpc/security_keys.rb`) are lookup tables that *resolve* pre-existing standard VistA/IHS key names (`OR CPRS GUI CHART`, `GMRC MGR`, `SD SUPERVISOR`, `BGMH PROVIDER`, `PRCFA SUPERVISOR`, etc.) to symbols for authorization checks in Ruby. None of these key strings are new; lakeraven-ehr never defines a key that doesn't already exist on a stock VistA/RPMS install. |
| **Context/option-to-RPC registration** | Not via KIDS — but see caveat below | Where a stock RPC exists but isn't yet in `OR CPRS GUI CHART`'s RPC multiple at a *specific* site, that is a local Kernel/FileMan menu edit (§2), which any site's VistA/RPMS system manager can perform without a package install. This is a **site-configuration checklist item for go-live**, not a code deliverable from this repo. |

### Recommendation

**KIDS is not needed for lakeraven-ehr as currently scoped.** lakeraven-ehr
can operate entirely against stock RPCs reachable under the existing `OR CPRS
GUI CHART` broker context, using RPC names, security keys, and the broker
context that already ship with any standard VistA (VA) or RPMS (IHS)
installation. The `vista-rpc`/`rpms-rpc` layer is a pure RPC *client*; it adds
no server-side M code, no new options, and no new security keys.

The apparent "gaps" surfaced by the VEHU probe are, on inspection, either (a)
RPC-name/mapping bugs to fix in `vista-rpc` (§3.1), (b) call-order/context
setup issues to fix in client code (§3.2), or (c) a possibly under-patched
demo image where the correct remediation — if the RPC genuinely turns out to
be a stock VA RPC that's simply missing on a target production site — is a
**deployment-checklist item** ("confirm Radiology/Reports package is
installed and current, and confirm the site's `OR CPRS GUI CHART` RPC
multiple includes RPC `Y`") to hand to the site's own VistA/RPMS system
manager, not a package lakeraven-ehr builds and ships.

If a future requirement genuinely needs functionality no stock RPC provides
(e.g., a lakeraven-specific business rule that must run server-side, or a
narrower-than-`OR CPRS GUI CHART` broker context for least-privilege reasons),
*that* would cross into KIDS territory, and should come back through
`decision` phase with its own card — this research does not rule that out for
the indefinite future, only for the current scope.

## 5. Unresolved questions for Kimball

1. **Site RPC-multiple registration process:** for tribal/IHS production
   sites, is "confirm/add RPC to `OR CPRS GUI CHART`'s RPC multiple" something
   the local site IT/CAC (Clinical Application Coordinator) can do routinely,
   or does IHS require it to go through a national change-control process
   even though it's technically a FileMan edit rather than a KIDS install? If
   the latter, the *effort* is closer to a KIDS-style controlled change even
   though the *mechanism* isn't KIDS, and that should be reflected in
   deployment planning.
2. **`ORWRA REPORT LIST` / `ORWRP TYPES` real status:** are these confirmed
   stock VA RPCs that are simply absent from the VEHU demo image's patch
   level, or are they wrong/legacy names that should be corrected like the
   `ORWLRR RESULT LIST` → `ORWLRR INTERIM` fix? Needs either FOIA-RPMS/VA
   routine source verification (ADR 0002) or a probe against a more current
   VistA instance to resolve — tracked as follow-up, not blocking this card's
   conclusion.
3. **IHS RPMS custom RPC provenance:** `rpms-rpc`'s IHS-specific namespaces
   (`BHDPTRPC`, `BMC`, `BEHO*`, `BQI`, `BGO*`, `MAGG`, etc.) are assumed to
   already exist as part of the standard IHS RPMS distribution (i.e., IHS's
   own prior KIDS patches), not something lakeraven-ehr would ever need to
   package. Can Kimball confirm this assumption holds for the specific RPMS
   patch levels tribal partner sites run, or are there namespaces in that list
   that are actually *local site mods* at a particular facility (which would
   need their own KIDS-or-not conversation per site)?
4. **Least-privilege broker context:** is there any tribal-sovereignty or
   security-review preference for lakeraven-ehr to run under a narrower,
   lakeraven-specific broker option (rather than the general-purpose `OR CPRS
   GUI CHART`, which grants access to every RPC any CPRS client can call)?
   That would be a deliberate scope-narrowing decision, and would be the one
   circumstance under which authoring a small KIDS package (new option + RPC
   multiple naming only the RPCs lakeraven-ehr actually calls) becomes
   attractive on security-hygiene grounds even though it isn't functionally
   required.

## References

- [Kernel 8.0 KIDS User's Guide (VA VDL PDF)](https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_sm_kids_ug.pdf) — official KIDS build/transport/install reference.
- [Kernel 8.0 Developer's Guide (VA VDL PDF)](https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_dg_kids_ug.pdf)
- [Kernel KIDS overview — Hardhats](https://www.hardhats.org/kernel/KRNkids.html) [^kids-hardhats]
- [KIDS Glossary — VistApedia](https://vistapedia.com/index.php/KIDS_Glossary)
- [RPC Broker 1.1 Developer's Guide (VA VDL PDF)](https://www.va.gov/vdl/documents/Infrastructure/Remote_Proc_Call_Broker_(RPC)/xwb_1_1_dg.pdf) [^rpc-broker-dg]
- [RPC HELP: Executing RPC Security Register / OPTION ENTRY — VistApedia](https://www.vistapedia.com/index.php/RPC_HELP_Executing_RPC_Security_Register) [^rpc-help-option]
- [Kernel-GTM XWBBRK.m source (GitHub mirror)](https://github.com/shabiel/Kernel-GTM/blob/master/RPC%20Broker/Routines/XWBBRK.m) — shows the `^XWB(8994,"B",...)` lookup behind "doesn't exist on the server."
- Local: `docs/research/vehu-shape-probe-report.md`, `docs/research/docker-vista-setup.md`, `rpms-rpc/docs/adr/0002-verified-routine-policy.md`, `vista-rpc/lib/vista_rpc/security_keys.rb`, `rpms-rpc/lib/rpms_rpc/security_keys.rb`, `rpms-rpc/lib/rpms_rpc/client.rb`, `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`.

[^kids-krn]: Kernel 8.0 KIDS User's Guide, VA VDL.
[^kids-va-sm]: Kernel 8.0 Systems Management Guide, VA VDL.
[^kids-hardhats]: "Kernel KIDS," hardhats.org.
[^rpc-help-option]: "RPC HELP Executing RPC Security Register" / "RPC HELP OPTION ENTRY," VistApedia.
[^rpc-broker-dg]: RPC Broker 1.1 Developer's Guide, VA VDL — Broker context/option and RPC-multiple structure (client-facing API layer; server-side OPTION file mechanics corroborated via VistApedia RPC HELP pages).

## What is known vs. uncertain (summary)

**Known (source-grounded):**
- KIDS build/transport/install mechanics (VA VDL docs, Hardhats).
- The structural difference between file `#8994` RPC existence and
  option-RPC-multiple registration, and which VistA error string signals
  which (Kernel-GTM `XWBBRK.m` source, VistApedia RPC HELP pages).
- lakeraven-ehr's own codebase defines no custom RPCs, options, or security
  keys (direct code inspection, cited above).

**Uncertain / needs Kimball or further probing:**
- Whether `ORWRA REPORT LIST` / `ORWRP TYPES` are correctly-named stock VA
  RPCs absent only from this demo image's patch level, or naming bugs (§3.3,
  §5.2).
- IHS production change-control practice for RPC-multiple edits at real
  tribal sites (§5.1).
- Whether any `rpms-rpc` IHS namespace is actually a local site
  modification rather than base IHS RPMS distribution content (§5.3).
- Whether a security/sovereignty review will want a narrower lakeraven-specific
  broker option in the future (§5.4) — noted as a live option, not a current need.
