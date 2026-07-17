# Decision: Does lakeraven-ehr Need a VistA-Side KIDS Package?

**Status:** decision (PROCESS.md "Decision" output)
**Kanban:** `lakeraven-vista-kids-research`
**Date:** 2026-07-17
**Companion research notebook:** `docs/research/kids-package-research.md`

## Decision

**NOT NEEDED.** lakeraven-ehr / the `vista-rpc` + `rpms-rpc` mapping layer is a
pure RPC *client*: every mapping targets RPCs, security keys, and a broker
context that already ship with stock VA VistA or IHS RPMS. No new M routine,
no new `REMOTE PROCEDURE` (#8994) entry, no new `OPTION` (#19), no new
`SECURITY KEY` (#19.1), and no FileMan data-dictionary change is authored by
this project, so there is nothing for a KIDS build to carry. Production
deployment needs site-local *configuration* (broker user provisioning, key
assignment, RPC-multiple verification) — runbook steps in §5 — not a package
install. Conditions that would flip this answer are enumerated in §4.2.

---

## 1. KIDS Background (External, Cited)

### 1.1 What KIDS is

**KIDS (Kernel Installation and Distribution System)**, introduced in Kernel
V8.0, is the VistA standard for packaging, transporting, and installing
software between VistA systems. It replaced the older FileMan `DIFROM`/INIT
export mechanism, which had package-size limits and could not transport
non-routine entities such as PARAMETERs and PROTOCOLs.[^hardhats][^kids-ug]

A **build** is a named entry in the `BUILD` file (#9.6) that lists every
component of a package. Build components include: routines (M code), options
(menus and broker contexts), security keys, RPCs (via an option's RPC
multiple), protocols, FileMan templates, FileMan file/field definitions (data
dictionaries), bulletins, mail groups, parameters, help frames, and globals.
A build can also carry **Environment Check**, **Pre-Install**, and
**Post-Install** routines, plus install questions answered at the target
site.[^kids-dg][^build96]

### 1.2 Transport format

The build is serialized into a **transport global** (staged in `^XTMP`, built
by the `XPDT` "Transport a package" routine from `^XPD(9.6)` build data plus
routine bodies). The transport global is exported either:

- to a **host (HFS) file** — the familiar `.KID` distribution file, moved by
  FTP/removable media, or
- as a **PackMan message** sent over MailMan between sites.

There is no size limit on exported packages, and checksums are computed at
transport time for later verification.[^kids-ug][^hardhats][^xpdt]

### 1.3 Installation

Installs run from the **KIDS Installation menu** (`XPD INSTALLATION MENU`,
reached via `XPD MAIN`, locked by the `XUPROG` security key / programmer
mode):[^kids-ug][^kids-dg]

1. **Load a Distribution** (`XPD LOAD DISTRIBUTION`) — reads the host file or
   PackMan message into `^XTMP`, creates `INSTALL` (#9.7) entries, runs each
   transport global's Environment Check, and rejects downgrades (incoming
   version not greater than installed).
2. **Verify Checksums in Transport Global** (`XPD PRINT CHECKSUM`) —
   confirms transported components match build-time checksums.
3. **Install Package(s)** (`XPD INSTALL BUILD`) — answers pre/standard/post
   install questions, optionally disables options/protocols during install,
   loads routines, creates/updates the non-routine kernel entities, and runs
   the Post-Install routine. Installs can run immediately or be scheduled via
   TaskMan.

### 1.4 When an integration needs a KIDS build vs. stock RPCs

An external integration needs to author a KIDS build **only when it must ship
server-side artifacts that do not already exist on the target system**:

- a new M routine implementing a new RPC (new #8994 entry),
- a new broker option/context (#19) with its own RPC multiple,
- a new security key (#19.1),
- FileMan file/field (data dictionary) additions the integration writes to.

If the integration only *calls* RPCs that already exist in #8994 and are
already registered to an existing broker option, no package is required.
Where an existing RPC is absent from an existing option's RPC multiple at a
given site, the remediation is a site-local Kernel/FileMan option edit — a
configuration change, not a KIDS build. Where an RPC is absent from #8994
entirely (`Remote Procedure 'X' doesn't exist on the server`), the remediation
is installing/patching the *owning VA/IHS package* at that site — again a
package the site already has a distribution channel for, not something the
integration authors.[^kids-research-local]

---

## 2. Server-Side Inventory: What the Integration Requires

Everything the integration touches server-side, classified stock vs. custom.
"Stock" = ships with VA VistA (VA FOIA) or IHS RPMS base distribution;
"Custom" = would have to be created for lakeraven. **There are no custom
entries.**

### 2.1 RPCs invoked (all pre-existing)

| Namespace / RPC family | Examples from mappings | Stock? | Evidence |
|---|---|---|---|
| `ORWPT*` patient | `ORWPT SELECT`, `ORWPT ID INFO`, `ORWPT LIST ALL`, `ORWPT FULLSSN`, `ORWPT APPTLST`, `ORWPT DIEDON`, `ORWPT SELCHK`, `ORWPT LIST RECENT`, `ORWPT SAVE RECENT` | Stock VA (CPRS) | `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb:18-83, 787-799, 1052-1065` |
| `ORQQ*` clinical | `ORQQAL LIST/DETAIL`, `ORQQPL *` (problem list family), `ORQQVI VITALS`, `ORQQPS LIST/DETAIL`, `ORQQCP/CT/GO LIST/GET`, `ORQQCN LIST/GET CONSULT`, `ORQQPX REMINDERS */DETAIL` | Stock VA (CPRS) | `stock_vista.rb:85-326, 378-460, 765-781, 1252-1318` |
| `ORWU*` user | `ORWU USERINFO`, `ORWU NEWPERS`, `ORWU HASKEY`, `ORWU USERKEYS`, `ORWU VALIDSIG` | Stock VA | `stock_vista.rb:344-372, 803-806, 844-848, 1221-1225` |
| `ORWG*` graphing | `ORWGRPC ITEMS`, `ORWGRPC ITEMDATA` | Stock VA | `stock_vista.rb:522-557` |
| `ORWLRR` / `ORWLR` labs | `ORWLRR INTERIM`, `ORWLR REPORT LISTS` | Stock VA | `stock_vista.rb:509-514, 912-921` |
| `ORWRA*` radiology | `ORWRA REPORT LIST`, `ORWRA REPORT`, `ORWRA IMAGING EXAMS1` | Stock VA | `stock_vista.rb:562-576, 935-939, 1445-1454` |
| `ORWRP*` / `GMTS*` reports | `ORWRP TYPES`, `ORWRP REPORT TEXT`, `GMTS PWH REPORT`, `GMTS FLOWSHEET *`, `GMTS MAINT ITEMS` | Stock VA | `stock_vista.rb:754-761, 855-905` |
| `ORWPCE*` procedures/devices | `ORWPCE PROCEDURE LIST/GET`, `ORWPCE IMPLANT LIST/GET` | Stock VA | `stock_vista.rb:465-494, 1014-1044` |
| `ORWOR*` / `ORWORR*` orders | `ORWOR UNSIGN`, `ORWORR AGET`, `ORWOR RESULT( HISTORY)`, `ORWOR ACTION TEXT`, `ORWOR EXPIRED`, `ORWOR SHEETS`, `ORWOR TSALL` | Stock VA | `stock_vista.rb:1324-1410` |
| `ORWDAL32*` allergy entry | `ORWDAL32 SYMPTOMS`, `ORWDAL32 DEF` | Stock VA | `stock_vista.rb:1417-1438` |
| `XUS*` auth (CIA/broker) | `XUS SIGNON SETUP`, `XUS AV CODE`, `XUS CVC`, `XUS GET USER INFO` | Stock Kernel | `stock_vista.rb:594-602, 813-841`; auth flow in `rpms-rpc/lib/rpms_rpc/client.rb:130-162` |
| `XM*` / `XQAL*` comms | `XM GET/SEND/REPLY/THREAD/INBOX`, `XQAL NEW ALERTS/MARK READ/FORWARD` | Stock (MailMan/Kernel) | `stock_vista.rb:611-746` |
| `XU KEY*` key admin | `XU KEY LIST/GRANT/REVOKE` | Stock Kernel | `stock_vista.rb:1073-1094` |
| `PSO*` pharmacy | `PSO NEW RX`, `PSO ERX STATUS`, `PSO CANCEL RX` | Stock VA | `stock_vista.rb:1101-1122` |
| `TIU*` notes | `TIU CREATE RECORD`, `TIU DOCUMENTS BY CONTEXT`, `TIU GET/SET RECORD TEXT`, `TIU TEMPLATE *`, `TIU LOCK/UNLOCK/SIGN`, `TIU WHICH SIGNATURE ACTION`, `TIU AUTHORIZATION` | Stock VA | `stock_vista.rb:1130-1240` |
| `BEHOPT*/BEHOVM/BEHOCACV` RPMS clinical GUI | `BEHOPTCX PTINFO`, `BEHOVM TEMPLATE/VALIDATE/SAVE`, `BEHOCACV CWAD` | **IHS RPMS** (present on RPMS) | `rpms-rpc/lib/rpms_rpc/mappings/ihs.rb:18-82` |
| `BHDPTRPC*` RPMS demographics/registration | `BHDPTRPC TRIBAL/TRIBALVAL/TRIBELIST/TRIBALELG/SU/REGISTER/UPDATE/NEWVISIT` | IHS RPMS | `ihs.rb:86-169` |
| `BHDO*` RPMS org | `BHDO HOSP LOC DATA`, `BHDO INST DATA` | IHS RPMS | `ihs.rb:177-200` |
| `BMC*` / `BMCRPC*` RPMS CHS/referrals | `BMC SEARCH REFERRAL`, `BMC GET REFERRAL`, `BMCRPC SRCHVEND/GTVEND/GTBUDGET/...` | IHS RPMS | `ihs.rb:210-616` |
| `BEHOENCX*` RPMS encounter | `BEHOENCX GET/SAVE SECTION`, `GETVISIT`, `FETCH`, `CHKVISIT`, `LOCK/UNLOCK` | IHS RPMS | `ihs.rb:623-691` |
| `BEHOCCD/BEHOCIR*/BPHR*/BYIMRT/BIPC*` RPMS PHR/immunization | `BEHOCIR1 GETCCDS`, `BYIMRT VXU/VXQ/RSP/STATUS`, `BIPC IMMLIST/IMMGET/ELIG*/LOT*` | IHS RPMS | `ihs.rb:699-932` |
| `CIAVMRPC/CIAVMCFG/CIAVCXUS` RPMS session bootstrap | `CIAVMRPC GETPAR`, `CIAVMCFG GETREG`, `CIAVCXUS VIMINFO` | IHS RPMS (CIAVM suite) | `ihs.rb:940-964` |
| `BEHOSICX` RPMS site context | `BEHOSICX SITEINFO` | IHS RPMS | `ihs.rb:984-995` |
| `MAGG*` RPMS imaging | `MAGGUSERKEYS`, `MAGG IMAGE LAUNCH TOKEN` | IHS RPMS | `ihs.rb:1004-1008, 1101-1105` |
| `BGO*` RPMS write paths | `BGOPROB1 EDPROB`, `BGOVUPD SET`, `BGOVCPT SET`, `BGOREF SET`, `BGOREP SET`, `BGOTRG GETSUM` | IHS RPMS | `ihs.rb:1017-1135` |
| `BQI*` RPMS alerts | `BQI GET COMM ALERTS SPLASH`, `BQI MARK ALERT READ` | IHS RPMS | `ihs.rb:1073-1091` |

Note on the IHS rows: `B*`/`CIAV*`/`MAGG*` RPCs are **not VA-stock**, but they
are also not lakeraven-authored — they ship with the IHS RPMS distribution
(i.e., they arrive at RPMS sites via IHS's own KIDS patches) and are already
present in any RPMS site's #8994 file. The mapping layer merely *calls* them.
No mapping in either repo defines a new RPC name; there is no M code in this
workspace at all.

### 2.2 Security keys referenced

Registry is identical in both gems (`vista-rpc/lib/vista_rpc/security_keys.rb:5-28`,
`rpms-rpc/lib/rpms_rpc/security_keys.rb:5-28`). All key strings are
pre-existing:

| Key string | Symbol | Provenance |
|---|---|---|
| `OR CPRS GUI CHART` | `cprs_gui_chart` | Stock VA broker option/key |
| `GMRC MGR` | `consult_manager` | Stock VA (Consults) |
| `SD SUPERVISOR` | `scheduling_admin` | Stock VA (Scheduling) |
| `PRCFA SUPERVISOR` / `PRCFA TECH` | `prc_supervisor` / `prc_tech` | Stock VA (IFCAP/PRC) |
| `BPRC MANAGER` | `prc_manager` | IHS RPMS |
| `BGOZ CHS APPROVE` / `BGOZ CHS CLERK` | `chs_approve` / `chs_clerk` | **IHS-specific** — present on RPMS base |
| `BGMH PROVIDER` / `BGMH SUPERVISOR` | `bh_provider` / `bh_supervisor` | IHS RPMS (Behavioral Health) |
| `DENTP PROVIDER` / `DENTP SUPERVISOR` | `dental_provider` / `dental_supervisor` | IHS RPMS (Dental) |
| `APCL VERIFY` | `eligibility_verify` | IHS RPMS |

These registries are lookup tables for client-side authorization checks
(`ORWU HASKEY`, `ORWU USERKEYS`); they never request creation of a key.

### 2.3 Options / broker contexts

| Option | Type | Status |
|---|---|---|
| `OR CPRS GUI CHART` | Broker (#19, type B) | **Stock** — the only context ever created: `rpms-rpc/lib/rpms_rpc/client.rb:182` (`create_context(option_name = "OR CPRS GUI CHART")`); same default throughout `vista-rpc`. No lakeraven-specific option exists anywhere in the workspace. |

### 2.4 User setup (site provisioning, not a package)

The CIA/VistALink-style XWB broker authenticates with ordinary Kernel
access/verify codes via stock `XUS SIGNON SETUP` + `XUS AV CODE` (cipher per
`XUSRB1`; `rpms-rpc/lib/rpms_rpc/client.rb:40-72, 139-162`). A production
deployment therefore needs **one provisioned New Person (#200) account** for
the integration (a "broker user"), with site-appropriate attributes (on RPMS
sites this includes institutional fields such as AGENCY where the site's user
management requires them) and any keys from §2.2 that the deployment's
features demand. This is standard user administration; see runbook §5.

### 2.5 FileMan data dictionaries / server-side writes

**None.** The integration performs no FileMan schema changes and, to date,
has needed no server-side writes of any kind for test infrastructure either:
the `lakeraven-vista-vehu-fileman-seed-labs-radiology` card resolved
*premise-refuted* — VEHU already contained labs and radiology data once
client-side call bugs (date-order, wrong probe DFNs) were fixed, so even a
disposable seed routine was unnecessary (`docs/research/docker-vista-setup.md:101-116`,
kanban card resolution note 2026-07-17).

---

## 3. Deployment Context

- **Local test rig:** WorldVistA VEHU Docker image on YottaDB
  (`docker-compose.vehu.yml`, `docs/research/docker-vista-setup.md`). The XWB
  broker protocol is identical for VistA and RPMS; `RpmsRpc::CiaClient`
  (`rpms-rpc/lib/rpms_rpc/cia_client.rb`) speaks it on port 9430.
- **VEHU gaps observed are not KIDS gaps:** the shape probe
  (`docs/research/vehu-shape-probe-report.md`) showed `ORWRA REPORT LIST` /
  `ORWRA REPORT` unregistered to `OR CPRS GUI CHART` on the demo image — an
  option-multiple/context limitation — and `ORWLRR CUMULATIVE` absent from
  #8994 on that image entirely. Both are site-image/package-patch-level
  facts, remediated by the site's own package management, not by a
  lakeraven-authored build (`docs/research/kids-package-research.md` §2–§3).
- **Future Hakeem/YottaDB targets:** `docs/research/hakeem-vista-differences.md`
  documents that Hakeem is WorldVistA-lineage (closest to the `vista-rpc`
  stock layer) with possible UTF-8 byte-framing broker changes (`$ZL`/`$ZE`)
  and an unverified RPC inventory — relevant to flip condition F4 below.

---

## 4. Conclusion and Flip Conditions

### 4.1 Conclusion (with rationale)

**A VistA-side KIDS package is NOT NEEDED for production deployment of
lakeraven-ehr as currently scoped.** Every server-side dependency — RPC,
security key, broker option, auth RPC — already exists on stock VA VistA or
base IHS RPMS; the mapping layer adds no M code, no #8994 entries, no
options, no keys, and no DD changes, so a KIDS build would have an empty
component list. The historical evidence reinforces this: even disposable
*test* seed data turned out to require zero server-side writes.

### 4.2 Conditions that would flip the answer to NEEDED

| # | Flip condition | Why it needs KIDS |
|---|---|---|
| F1 | A future feature requires an RPC absent from the target's #8994 that no VA/IHS package supplies — e.g. a custom bulk-fetch/aggregation RPC written for performance to replace chatty multi-RPC workflows | New routine + new #8994 entry = KIDS payload |
| F2 | A security/sovereignty review demands a **narrow, lakeraven-specific broker option** (least-privilege RPC multiple instead of the general-purpose `OR CPRS GUI CHART`) | New #19 broker option + RPC multiple = KIDS payload |
| F3 | A future feature needs a genuinely unregistered/unavailable stock RPC at the target (e.g. `ORWLRR CUMULATIVE`, missing on VEHU) **and** the chosen remediation is to ship the missing functionality ourselves rather than have the site patch the owning package | Only if we author the server-side piece; site patching the owning VA package remains the preferred non-KIDS path |
| F4 | A Hakeem/YottaDB (or other non-VA/non-RPMS) target **lacks stock RPCs** the stock mapping layer assumes, or requires a server-side compatibility shim (per the unverified divergences in `docs/research/hakeem-vista-differences.md`) | Shim routine + RPC registration = KIDS payload |
| F5 | Server-side computed logic that cannot be expressed as a composition of stock RPCs (e.g. a lakeraven business rule that must execute inside VistA for consistency) | New routine = KIDS payload |
| F6 | Persistent server-side configuration data that must exist identically across sites and is not expressible as runbook steps (e.g. a new PARAMETER definition with required values) | Parameter/DD transport = KIDS payload |

If any flip condition is triggered, return to `decision` phase with a new card;
§4 of the companion notebook sketches what the build would contain.

---

## 5. Server-Side Setup Runbook (Configuration, Not KIDS)

All steps are standard VistA/RPMS administration performed by the site's
system manager (IRM/CAC). All values below are placeholders; **no real site,
facility, or user data is included**. Use clearly synthetic values in any
written procedure.

1. **Confirm broker listener.** Verify the XWB broker (XWBTCPM) is running
   and reachable on the site-designated port (e.g. the site's standard broker
   port; VEHU locally uses `9430`).
2. **Provision the integration user.** Create one New Person (#200) entry for
   the integration (suggested synthetic name pattern: `LAKERAVEN,SERVICE
   ACCOUNT`) with an access/verify code pair per site password policy; set
   institutional attributes the site requires (on RPMS: AGENCY/site fields as
   directed by site user administration). Never reuse a human clinician's
   account.
3. **Grant context access.** Ensure the user can create the
   `OR CPRS GUI CHART` broker context (option granted via the user's menu
   tree or as a secondary option, per site practice for broker accounts).
4. **Assign security keys.** Grant only the §2.2 keys the deployment's
   enabled features require (e.g. `BGOZ CHS CLERK`/`BGOZ CHS APPROVE` on RPMS
   only if CHS referral flows are in scope; `OR CPRS GUI CHART` key if the
   site keys the context). Verify with `ORWU USERKEYS` after assignment.
5. **Verify RPC registration.** For each RPC family the deployment enables
   (§2.1), confirm the RPC exists in #8994 **and** is in the RPC multiple of
   `OR CPRS GUI CHART`. If a stock RPC is missing from the multiple, add it
   via the site's standard option-editing procedure (a configuration edit,
   not a package). If an RPC is missing from #8994 entirely, escalate to the
   site's package/patch process for the owning VA/IHS package — do **not**
   hand-patch.
6. **Smoke-test read-only.** From the integration host, run the auth +
   context + one read RPC per enabled family (e.g. `XUS GET USER INFO`,
   `ORWPT SELECT` against a synthetic test patient) and record results.
7. **Record site parameters in integration config.** Site IEN, port,
   facility identifiers, and any AGENCY-style values live in the
   integration's own configuration store — never as server-side custom code.

---

## 6. Acceptance-Criteria Traceability

| Card criterion | Where satisfied |
|---|---|
| Markdown decision doc in `docs/research/` | This file |
| KIDS needed / not-needed conclusion with rationale | §Decision, §4.1 |
| If needed, outline of package contents and build steps | Conclusion is NOT-NEEDED, so no build outline applies; instead §4.2 lists what a future build would carry and §5 provides the equivalent operational deliverable (setup runbook) |
| No real site or facility data in examples | §5 uses synthetic placeholders only; cited local evidence uses the public synthetic VEHU demo image |

## References

- Kernel 8.0 KIDS User's Guide (VA VDL):
  `https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_sm_kids_ug.pdf` [^kids-ug]
- Kernel 8.0 Developer's Guide (VA VDL, KIDS build/transport sections):
  `https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_dg_kids_ug.pdf` [^kids-dg]
- Hardhats, "Kernel KIDS" (DIFROM replacement, host-file/PackMan transport,
  checksum verification): `https://www.hardhats.org/kernel/KRNkids.html` [^hardhats]
- BUILD file (#9.6) field/component reference (VivianR/WorldVistA dox):
  `https://vivianr.worldvista.org/vivianr/files/dox/Global_XlhQRCg5LjY=.html` [^build96]
- `XPDT` — Transport a package routine source (VivianR/WorldVistA dox):
  `https://vivianr.worldvista.org/vivianr/files/dox/Routine_XPDT_source.html` [^xpdt]
- RPC Broker 1.1 Developer's Guide (VA VDL):
  `https://www.va.gov/vdl/documents/Infrastructure/Remote_Proc_Call_Broker_(RPC)/xwb_1_1_dg.pdf`
- Local: `docs/research/kids-package-research.md` (prior notebook — RPC
  registration mechanics, VEHU probe analysis, open questions for Kimball) [^kids-research-local]
- Local: `docs/research/docker-vista-setup.md`, `docs/research/hakeem-vista-differences.md`,
  `docs/research/vehu-shape-probe-report.md`,
  `kanban/lakeraven-vista-vehu-fileman-seed-labs-radiology.md`
- Local code: `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`,
  `vista-rpc/lib/vista_rpc/security_keys.rb`,
  `rpms-rpc/lib/rpms_rpc/mappings/ihs.rb`,
  `rpms-rpc/lib/rpms_rpc/security_keys.rb`,
  `rpms-rpc/lib/rpms_rpc/client.rb`, `rpms-rpc/lib/rpms_rpc/cia_client.rb`

[^kids-ug]: Kernel 8.0 KIDS User's Guide, VA VDL — KIDS menus, distribution/install phases, XUPROG lock, Install Package(s) flow.
[^kids-dg]: Kernel 8.0 Developer's Guide, VA VDL — build entry creation, build types (Single/Multi-Package/Global), transport global export to HFS host file or PackMan message, environment check/pre/post-install routines.
[^hardhats]: "Kernel KIDS," hardhats.org — KIDS introduced in Kernel V8.0 replacing DIFROM; no size limit; transports PARAMETERs/PROTOCOLs; build verification and post-install checksum verification.
[^build96]: BUILD (#9.6) data dictionary — build components multiple (options, security keys, templates, etc. must be listed), environment check (#913), pre-install (#916), post-install (#914) routine fields.
[^xpdt]: XPDT routine source — builds `^XTMP("XPDT",...)` transport globals and PackMan messages from `^XPD(9.6)` build entries.
[^kids-research-local]: `docs/research/kids-package-research.md` — file #8994 existence vs. option RPC-multiple registration; "doesn't exist on the server" vs. "not registered to application" failure modes and their non-KIDS remediations.
