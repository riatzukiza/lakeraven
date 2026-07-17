# Jordan Hakeem VistA — Differences from Stock VA VistA / IHS RPMS

**Scope:** Public-source research into Jordan's Hakeem national EHR (operated
by Electronic Health Solutions, "EHS") to identify RPC, FileMan, and
protocol divergence the `vista-rpc` / `rpms-rpc` mapping layer would need to
account for before targeting a Hakeem-compatible listener. This is a
**research notebook**, not a validated compatibility report — no Hakeem test
instance has been reachable during this pass (see "Open Access Question"
below).

**Companion documents:** `docs/research/va-vs-ihs-fileman-structures.md`
(VA vs. IHS FileMan audit — same method, different target system).

**Assumption boundary:** Everything under "What Is Publicly Known" is backed
by a cited public source. Everything under "Inferred / Expected Divergence"
is this author's technical inference from those sources plus general VistA/M
knowledge — **not confirmed against Hakeem itself**. Treat the inferred
section as hypotheses to be tested, not established fact.

---

## Sources

- EHS corporate site, Hakeem VistA page: `https://ehs.com.jo/hakeem-program/vista`
  (fetch returned HTTP 403 during this research pass — content not directly
  verifiable; cited via search-result excerpts only, see note below)
- YottaDB success story, "Electronic Health Solutions":
  `https://yottadb.com/resources/success-stories/electronic-health-solutions/`
- YottaDB blog, "A Visit To Jordan": `https://yottadb.com/a-visit-to-jordan/`
- Petra (Jordan News Agency), "Hakeem system expands to cover 482 healthcare
  facilities so far–CEO": `https://petra.gov.jo/index.php/en/news/hakeem-system-expands-to-cover-482-healthcare-facilities-so-far-ceo`
- Jordan Times, "E-health programme brings patient records online":
  `https://jordantimes.com/news/local/e-health-programme-brings-patient-records-online`
  (title/URL confirmed via search; direct fetch returned HTTP 403)
- Open Health News, "EHS and the Hakeem Program Continue to Successfully
  Implement 'Open' EHR Systems in Jordan":
  `https://www.openhealthnews.com/hotnews/ehs-and-hakeem-program-continue-successfully-implement-open-ehr-systems-jordan`
- Open Health News, "Plan VI - OSEHRA Launching Internationalized Version of
  VistA": `https://www.openhealthnews.com/content/plan-vi-osehra-launching-internationalized-version-vista`
- Sam Habiel (OSEHRA), "Converting CPRS to talk to VistA using UTF-8":
  `https://smh101.com/articles/p6/cprs-unicode.html`
- Sam Habiel (OSEHRA), "Plan VI Final Summary":
  `https://smh101.com/articles/p6/plan6-final.html`
- ConsultUs MENA, "Electronic Health Records Project in Jordan Feasibility
  Study": `http://consultusmena.com/portfolio-posts/electronic-health-records-project-in-jordan-feasibility-study/`
- Wikipedia, "VistA" (international deployments section):
  `https://en.wikipedia.org/wiki/VistA`
- GitHub, `WorldVistA/VistA-M`, `plan-vi` branch (M-side Plan VI routine/
  global changes — not yet inspected file-by-file in this pass):
  `https://github.com/WorldVistA/VistA-M`
- Prior internal research (method/lineage reference):
  `docs/research/va-vs-ihs-fileman-structures.md`

**Access note:** `ehs.com.jo` and `jordantimes.com` returned HTTP 403 to
direct fetch tooling during this session; the claims sourced from them below
were only available via search-engine result snippets, which is a weaker
form of evidence than a direct page read. Anyone re-verifying this document
should re-fetch those URLs directly (e.g. via a browser) rather than relying
solely on this notebook.

No real patient, provider, or facility data is used anywhere in this
document. Any identifiers below are either publicly reported aggregate
counts or clearly synthetic placeholders (`PATIENT,SYNTHETIC ONE`, national
ID `9999999999`, etc.).

---

## 1. What Is Publicly Known

### 1.1 Lineage

- Hakeem **is based on the WorldVistA open-source distribution** of VA
  VistA, not a from-scratch build and not (as far as public sources show) a
  fork of IHS RPMS. Multiple independent sources use nearly identical
  language: "Hakeem is based on the WorldVistA open source version of the
  U.S. Department of Veterans Affairs electronic health record platform
  known as 'VistA'" (Open Health News; EHS site via search snippet).
- Early implementation work (2009–2013) was contracted through Perot
  Systems (acquired by Dell in September 2009) and later supported directly
  by EHS, a Jordanian non-profit established to run the program (Wikipedia
  VistA article; Open Health News).
- USTDA (U.S. Trade and Development Agency) funded an early feasibility
  study (2011–2012) via ConsultUs MENA, consistent with the sibling kanban
  card `lakeraven-vista-ustda-partnership-materials` referencing USTDA
  partnership materials for this same epic.
- This means the **closest architectural relative in this codebase is
  `vista-rpc`'s stock-VA mapping layer** (`lib/vista_rpc/mappings/stock_vista.rb`),
  not `rpms-rpc`'s IHS-specific layer — Hakeem has no documented lineage
  from IHS RPMS's `AUPN*`/`9000000+` file namespace. Any IHS-specific
  mappings (tribal enrollment, CHS affiliation, etc., per
  `docs/research/va-vs-ihs-fileman-structures.md`) should be assumed
  **absent** from Hakeem unless proven otherwise.

### 1.2 Scale

- Publicly reported facility counts have grown over time and vary by
  source/date: 462 facilities and 7M+ records are cited in this task's
  framing (source epic / roadmap, not independently re-verified here); a
  2020s Petra (Jordan News Agency) article reports the CEO citing 482
  facilities; an earlier Jordan Times piece (undated in search snippet)
  cites "over 3 million" patient records. Numbers should be treated as
  **point-in-time and continuously growing**, not a fixed spec.
- Peak concurrent users on the Ministry of Health deployment reached
  approximately 9,000 (YottaDB, "A Visit To Jordan").
- Hakeem is not a single deployment: YottaDB's "A Visit To Jordan" post
  describes at least **four distinct Hakeem-branded VistA instances**:
  Ministry of Health (the largest, "possibly the largest VistA deployment
  in the world"), Royal Medical Services (military), King Hussein Cancer
  Centre (oncology-specialized), and smaller organizations. **These are
  likely separately configured VistA instances, not one shared database** —
  any future "connect to a Hakeem instance" work should ask which of the
  four is meant.

### 1.3 Database platform: YottaDB

- Hakeem runs on YottaDB. YottaDB is directly relevant to the sibling card
  `lakeraven-vista-yottadb-protocol-check`; this document treats the
  YottaDB-vs-Cache/IRIS *broker/protocol* question as out of scope (owned by
  that card) and focuses on the *application-level* (RPC/FileMan) surface.
- Sam Habiel's UTF-8 conversion notes (below) mention a **minimum GT.M
  version of v6.3-001A** for read/write character-set support — GT.M is
  YottaDB's predecessor/lineage (YottaDB LLC was formed by the original
  GT.M engineering team). This suggests Hakeem's M-side stack has run on
  the GT.M/YottaDB family since at least the UTF-8 migration work, i.e. it
  did **not** start on InterSystems Caché and migrate later, unlike some
  other VistA sites. Not independently confirmed beyond this inference.

### 1.4 Arabic localization and character encoding

This is the most concretely documented — and most RPC-relevant — divergence.

- Habiel's article ("Converting CPRS to talk to VistA using UTF-8") is
  **Hakeem-specific, pre-dating the later general OSEHRA "Plan VI"
  internationalization initiative**. It documents an early approach that
  used **Windows Code Page 1256** (Arabic single-byte) for VistA output
  because Delphi 2006 (CPRS's client toolchain at the time) could not
  handle Unicode strings, then a subsequent move to full UTF-8:
  - The CPRS↔VistA broker transport (`wsockc.pas`) was changed from
    treating payloads as Pascal strings to treating them as raw byte
    arrays (`PChar`/`PAnsiChar` → `TBytes`), using
    `TEncoding.UTF8.GetByteCount()` / `TEncoding.UTF8.GetBytes()` for
    length-prefixing and encoding.
  - **The M-side broker routine `XWBRW` was changed to use `$ZL`/`$ZE`
    (byte-length/byte-extract) instead of `$L`/`$E` (character-length/
    character-extract).** This is exactly the kind of low-level RPC
    transport change that would silently corrupt multi-byte payloads if a
    client (including `vista-rpc`) assumes character-oriented length
    framing.
  - `XWBTCPM` (or `%ZISTCPS`) needed to be configured to set the terminal
    I/O character set to `M` (as opposed to the default), requiring GT.M
    v6.3-001A or later.
- The later, broader **OSEHRA "Plan VI" internationalization project**
  (2018–2019, per Open Health News / PRWeb / Sam Habiel's "Plan VI Final
  Summary") explicitly lists **Electronic Health Solutions (Jordan)** as a
  named participating organization, alongside YottaDB LLC, DSS Inc., and
  academic partners from South Korea and China. Plan VI's scope: CPRS UI
  internationalization, FileMan/Roll-and-Scroll localization, and HL7 — with
  Arabic included as one of four target languages (machine-translated, not
  human-translated like Korean/Chinese). Concrete changes documented in the
  final summary that are **generic OSEHRA VistA changes** (not necessarily
  what Hakeem itself runs, since Hakeem predates Plan VI by ~9 years):
  - Replaced the ASCII-255 delimiter used in problem-list editing with `|`
    for UTF-8 safety.
  - Extended date-format handling to Windows locale short-date formats,
    while keeping legacy US formats for backward compatibility.
  - Loosened name-validation rules to allow single-character family/given
    names (for CJK names) — a FileMan `.01`/name-component validation
    change.
  - Migrated indexed menu entries into the dialog file structure so menu
    text could be localized (FileMan structural change, not just display).
  - Left FileMan **indexed-data** localization unsolved (only *display*,
    non-indexed data could be localized without deep FileMan changes) —
    Habiel is explicit that this was a scoping decision, not an oversight.
  - Public M-side diff is reportedly maintained on the `plan-vi` branch of
    `github.com/WorldVistA/VistA-M`, continuously rebased against upstream
    OSEHRA releases. **Not yet inspected file-by-file in this pass** — a
    concrete follow-up would be to diff that branch against
    `WorldVistA/VistA` mainline to enumerate exact routine/global changes.
- **Important distinction to keep in the mapping layer's mental model:**
  Hakeem's *own* production Arabic-support changes (Habiel's 2009-era
  CP1256/UTF-8 broker work) and OSEHRA's later *generic* Plan VI
  internationalization work are related but **not the same codebase or
  timeline**. Hakeem is a named Plan VI participant, but there's no public
  evidence Hakeem's production system was rebased onto Plan VI's output;
  it may still run its own earlier, narrower UTF-8 patch set. Any
  verification work against a real Hakeem instance should check byte- vs.
  character-length framing (`$ZL`/`$ZE` vs `$L`/`$E`) empirically rather
  than assuming which patch set is deployed.

### 1.5 National ID as patient identifier

- Multiple sources agree: Hakeem patient lookup is keyed on the **Jordanian
  national ID number**, not SSN (VA-style) or a chart/health-record number
  (IHS-style). "Physicians, pharmacists, medical technologists, and other
  clinicians can electronically access medical records of patients within
  participating healthcare facilities... simply by entering the patient's
  national ID number" (search-result synthesis of Petra/EHS material).
- No public source specifies the exact FileMan field number, format
  validation, or length used for the national ID in Hakeem's `^DPT(` /
  patient-file customization. Jordan's national ID (الرقم الوطني) is
  publicly known (outside these sources) to be a 10-digit number, which is
  a reasonable **inference**, not a confirmed FileMan field spec.
- **Mapping implication (inferred, unverified):** unlike stock VA VistA
  (`.09 SOCIAL SECURITY NUMBER` at `^DPT(D0,0)` piece 9, per
  `docs/research/va-vs-ihs-fileman-structures.md`) or IHS RPMS (health
  record number in `^AUPNPAT(`), Hakeem almost certainly needs its **own**
  identifier field mapped — likely a Jordan-specific FileMan field added to
  (or repurposing a field in) `^DPT(`, since there is no evidence Hakeem
  forked in an IHS-style shadow patient file. A single `patient_id_info`
  DataMapper mapping tuned for VA SSN-in-piece-9 (see
  `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb:38-47`) **cannot** be
  assumed to carry a usable identifier for Hakeem without confirming which
  piece (if any) carries the national ID, or whether a Hakeem-specific RPC
  exposes it separately.

### 1.6 Packages and modules

- Public descriptions consistently describe "about 100 integrated software
  modules" (stock VistA's OSEHRA/VDL package count) with **VistA Imaging**
  called out specifically as implemented and linked to CPRS (EHS site via
  search snippet; Wikipedia).
- No public source itemizes which VA-distributed packages were customized
  vs. used as-is (e.g., Pharmacy, Order Entry, Lab). The ConsultUs MENA
  feasibility-study page confirms "VistA Information System with select
  modules" for the 2011–2012 USTDA-funded phase but does not name them.
- **No public source documents Hakeem-specific new FileMan files** analogous
  to IHS's `9000001` (`^AUPNPAT(`) family. This is a meaningful contrast
  with the VA-vs-IHS comparison: IHS's divergence is well-documented and
  *additive* (new files layered on VA FileMan); Hakeem's divergence, as far
  as public sources show, is **narrower and more localization-focused**
  (encoding, identifier, date/name validation) rather than new clinical
  file structures. This could mean either (a) Hakeem genuinely made fewer
  structural FileMan additions, or (b) such additions exist but are not
  publicly documented — cannot distinguish these from outside sources.

---

## 2. Inferred / Expected Divergence (Unverified Hypotheses)

These follow from §1 by extension, not from direct Hakeem documentation.
Flagged explicitly as **inferred** so they are not mistaken for confirmed
facts when this document is read later.

| Area | Stock VA VistA (`vista-rpc` baseline) | Expected Hakeem divergence | Confidence |
|---|---|---|---|
| Patient identifier | SSN, piece 9 of `^DPT(D0,0)`; `ORWPT SELECT`/`ORWPT ID INFO` return SSN in a fixed piece | National ID likely replaces or supplements SSN in an equivalent piece, OR a Hakeem-specific RPC surfaces it; piece position not guaranteed to match | Medium — identifier fact is confirmed, exact wire shape is not |
| Character encoding | ASCII/CP1252-ish, `$L`/`$E` character-oriented broker framing assumed by most VistA RPC clients | UTF-8 (or historically CP1256) framing; broker may use `$ZL`/`$ZE` byte-oriented framing for Arabic text fields (TIU notes, provider/name free text) | Medium-high — directly documented for Hakeem's own 2009-era work, but current production state unconfirmed |
| Name fields | `LAST,FIRST MIDDLE SUFFIX`, Latin script, comma-separated | Arabic-script names likely stored as multi-byte UTF-8; comma-separated `LAST,FIRST` convention may not map cleanly onto Arabic naming order/components | Medium — Plan VI's later CJK name-order work suggests this class of bug is real for non-US name orders generally; Arabic specifically not directly documented |
| Date fields | FileMan internal date format (`$H`-based), same on every VistA | Same internal FileMan date storage almost certainly unchanged (M-level date math is locale-independent); **display** formatting in CPRS may differ, not relevant to RPC wire data | Low risk — this is a client display concern, not an RPC/FileMan wire-format concern |
| New clinical files | N/A | No IHS-style major new file family expected (contrast with `9000001`); more likely narrow field additions to existing VA files (if any) | Low confidence, absence-of-evidence based |
| Package customization (Pharmacy/Orders/Labs) | Stock VA logic | Formulary, drug terminology, and possibly order-check content likely localized (Jordan drug formulary ≠ VA National Drug File), but RPC *shapes* (piece layout) may be unchanged since these are usually data-content, not schema, changes | Low-medium |
| Multiple deployments | N/A | MoH, Royal Medical Services, King Hussein Cancer Centre may run **independently configured** instances with potentially different customization levels — "Hakeem" is not guaranteed to mean one homogeneous target | Medium (directly stated in YottaDB source, but customization *differences between the four* are not documented) |

---

## 3. Verification Checklist (For When a Hakeem Test Instance Is Available)

Structured to be run incrementally, cheapest/lowest-risk checks first. Use
only synthetic test patients/providers if the instance under test contains
any real data — **do not run these checks against a production Hakeem
system with real patient data present** without an explicit, documented
authorization and PHI-handling agreement; this repo's PHI-safety rules
(AGENTS.md §1) apply regardless of whose system is being queried.

1. **Broker handshake / signon** (shared with `lakeraven-vista-yottadb-protocol-check`
   — do not duplicate that card's protocol-level work here, but note pass/
   fail so this doc's identifier/localization checks have a baseline).
   - Confirm `XUS SIGNON SETUP` and a trivial round-trip RPC succeed.
2. **Byte- vs. character-length framing.**
   - Send/receive a payload containing multi-byte UTF-8 (Arabic) text via
     a free-text field RPC (e.g., a TIU note title or provider comment) and
     confirm the client's length-prefix parsing does not truncate or
     misalign the payload. This directly tests whether the `$ZL`/`$ZE`
     (Habiel) framing is in effect. If `vista-rpc`'s broker client assumes
     character-count framing, this is the single highest-risk break point.
3. **Patient identifier field mapping.**
   - Call `ORWPT SELECT` / `ORWPT ID INFO` (or whatever Hakeem's equivalent
     RPC is — confirm name is unchanged) against a synthetic test patient
     with a known synthetic national-ID-shaped value (e.g. `9999999999`)
     and record which piece position (if any) carries it. Compare against
     the VA-baseline piece position (`patient_select`/`patient_id_info` in
     `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`).
   - Confirm whether SSN piece is empty, repurposed, or absent entirely.
4. **RPC name inventory.**
   - Enumerate installed RPCs available to a test broker context (via
     `XWB` context/menu introspection RPCs, same technique used for the VA
     baseline) and diff against the RPC names `vista-rpc`'s stock mapping
     file assumes (`ORWPT*`, `ORQQ*`, `TIU`, `XUS`, `XU`, `XM`, `XQAL`,
     `PSO`, `GMTS`). Flag any missing or renamed RPCs.
5. **FileMan file/field diffs for the five audited domains** (mirror the
   VA-vs-IHS audit's scope for direct comparability):
   - Patient (`^DPT(`, file #2) — any added fields, especially around
     national ID, that a `DataMapper` mapping would need to reference by
     field number for direct global reads.
   - New Person (`^VA(200,`, file #200) — any Arabic name-component
     handling changes.
   - Orders (file #100) — order-check/status field parity.
   - Hospital Location (file #44) — department structure parity.
   - Pharmacy (file #52) — formulary/order field parity; expect
     *content* (drug list) divergence more than *schema* divergence.
6. **Arabic name round-trip.**
   - Store and retrieve a synthetic Arabic-script patient name (e.g. the
     ADR/fixture equivalent of `PATIENT,SYNTHETIC ONE` but in Arabic
     script, clearly marked as fixture data) through the mapping layer and
     confirm no mangling, and confirm `LAST,FIRST` component splitting
     still behaves sanely for Arabic naming conventions (patronymic /
     multi-part given names are common and may not map to a two-part
     Western name split).
7. **Multi-deployment scoping.**
   - Before generalizing any finding, confirm and record *which* of the
     (at least) four known Hakeem-branded deployments (MoH / Royal Medical
     Services / King Hussein Cancer Centre / other) the test instance
     represents — findings from one may not transfer to the others.
8. **Record every divergence found using the existing citation convention**
   — per ADR 0002, any new/changed mapping must cite its M source (routine
   + tag) as a comment *and* via `m.source "ROUTINE.m TAG"` in the
   `DataMapper.define` block (see `vista-rpc/lib/vista_rpc/data_mapper.rb`
   for the `source` method), exactly like existing mappings in
   `stock_vista.rb` and the IHS mapping file. Do not add speculative
   Hakeem mappings from this research doc alone — only from confirmed
   instance behavior.

---

## 4. Open Access Question

**No Hakeem test instance was reachable or referenced as available during
this research pass.** The parent epic (`lakeraven-vista-jordan-hakeem`)
explicitly lists "Test connection to a Hakeem-compatible instance if
available" as a success criterion, phrased conditionally — this document
does not resolve that condition. Whether EHS/USTDA can provide sandbox
access, or whether a WorldVistA/YottaDB Docker image approximates Hakeem
closely enough to substitute (see `lakeraven-vista-docker-setup` and
`docs/research/docker-vista-setup.md`), is a decision for Kimball /
maintainers, not something this research resolves. No public GitHub
repository or downloadable source specific to Hakeem's own customizations
was found (only the generic OSEHRA `plan-vi` branch, which is explicitly
not confirmed to be what Hakeem itself runs).

---

## 5. Summary of Confidence Levels

| Claim | Confidence |
|---|---|
| WorldVistA lineage (not IHS-derived) | High — multiple independent, consistent sources |
| YottaDB as current DB platform | High — YottaDB's own case study, direct vendor relationship |
| National ID as patient identifier | High — repeated across independent sources |
| Facility count (462 vs. 482 vs. other) | Medium — real but time-varying, exact figure not load-bearing |
| Patient record count (3M vs 7M+) | Medium — same caveat, likely reflects different report dates |
| UTF-8/`$ZL`/`$ZE` broker framing change | Medium-high for *some* point in Hakeem's history; **not confirmed for current production** |
| Exact national-ID FileMan field/piece position | None — no public source found; must be verified against a live instance |
| Hakeem-specific new FileMan files (IHS-style) | None found publicly; absence of evidence, not evidence of absence |
| Package-level (Pharmacy/Orders) RPC shape changes | None found publicly; inferred low-risk (content vs. schema divergence assumed) |
