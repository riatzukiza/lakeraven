# TANF-app Context for Tribal Interoperability

Deep research synthesis extracted from the HHS/raft TANF-app repository for the Lake Raven engagement. This report distills lessons about tribal government data reporting, user pain points, federal compliance constraints, and interoperability patterns that are transferable to Lake Raven, Corvid, and the broader eta-mu-sol vision.

---

## Executive Summary

The Temporary Assistance for Needy Families (TANF) Data Reporting System (TDRS) and its modern replacement, the TANF Data Portal (TDP), illustrate how federal grant programs collect highly structured, personally identifiable data from States, Tribes, and Territories (STTs). The research synthesized here reveals a recurring pattern: tribal and state grantees must translate case-management reality into rigid, fixed-width flat files, submit them through brittle legacy channels, wait days or weeks for feedback, and reconcile errors using institutional knowledge rather than clear machine guidance.

For Lake Raven, the transferable value is not TDP's Django/React implementation. It is the set of design, governance, and interoperability pressures that any tribal data-sovereignty or case-management system must accommodate if it hopes to feed federal reporting pipelines without replicating their pain:

- **Tribal grantees are real, distinct users** with smaller teams, vendor-dependent workflows, terminology gaps, and heightened security concerns.
- **Data reporting is a cross-system translation problem** between case-management systems, analytics tools, legacy formats, and federal schemas.
- **Compliance is non-negotiable and multi-layered**: FISMA moderate, NIST SP 800-53, FedRAMP, records-management (NARA), encryption at rest and in transit, MFA/PIV, and granular access controls.
- **Interoperability gains come from reducing translation friction**, not from adding new silos: clearer error feedback, machine-readable validation, status visibility, and respectful migration paths from legacy tools.

---

## Tribal TANF / STT Data Reporting Context

### What Is Reported

TANF is a $16.5 billion annual block grant administered by the Office of Family Assistance (OFA) within ACF/HHS. Grantees report on families and individuals receiving assistance. There are two report families:

- **ACF-199 (TANF data report)** — characteristics about families receiving federally-funded TANF assistance.
- **ACF-209 (SSP-MOE data report)** — characteristics about families receiving MOE-funded assistance.

Each report is divided into **four sections**:

| Section | Contents | Tribal Notes |
|---|---|---|
| Section 1 | Active cases and individuals | Tribal layout differs from state layout |
| Section 2 | Closed / no-longer-receiving cases | Tribal participants often call this "Negative" |
| Section 3 | Aggregate quarterly counts | Smallest file; often submitted manually or via Excel |
| Section 4 | Stratum counts | Only for grantees that submit sample data; tribes do not currently submit Section 4 |

STTs may report **universe data** (all cases) or **sample data** (a stratified sample). About half of states and territories submit sample data. Tribal grantees generally submit universe data.

### How Often and To Whom

- Reports are due **within 45 days of the end of each fiscal quarter**:
  - Q1 (Oct–Dec): February 14
  - Q2 (Jan–Mar): May 15
  - Q3 (Apr–Jun): August 14
  - Q4 (Jul–Sep): November 14
- Grantees may submit corrections and revisions throughout the fiscal year, but an end-of-year closeout locks the data.
- Data flows to OFA, which uses it for caseload reports, characteristics reports, work-participation rate (WPR) calculations, time-limits reports, and the annual report to Congress.

### The Legacy Pipeline

Historically, grantees prepared data using fTANF.exe (a deprecated Windows desktop application) or their own case-management exports, produced fixed-width text files, and transmitted them via SFTP to an ACF server. An OCIO engineer manually moved files to a processing server, where they were validated, parsed, and loaded into a national database. OFA data staff ran SQL/SAS queries to generate feedback reports. This pipeline was opaque, slow, and dependent on a few individuals.

### Tribal Specifics

- Tribal TANF programs have their own transmission-file layout, distinct from the state/territory layout.
- Many tribal programs submit by email to a dedicated OFA mailbox (FTANF) rather than SFTP, making confirmation and status tracking especially weak.
- Tribal grantees frequently rely on case-management vendors whose systems also support other public programs (childcare, SNAP, Medicaid-like modules).
- Tribal staff expressed a top priority: a more secure, trustworthy way to transfer data files and receive confirmation.

---

## User Pain Points and Personas

### Core Personas

The TDP research identified three primary personas:

1. **Awinita — Grantee Data Analyst** (STT/Tribal). Prepares, cleans, validates, and submits data. Often the only person on her team who understands the full reporting workflow.
2. **Grace — OFA Data Analyst**. Reviews submitted data, produces reports, and answers STT questions.
3. **Elliott — OFA System Admin**. Manages access requests, troubleshoots, and audits.

In practice, the grantee side also includes **program directors**, **third-party business analysts / contractors**, and **technical/IT staff** who handle SFTP transmission or build data exports.

### Pain Points Relevant to Tribal and Interoperability Work

#### 1. The "Perfect File" Is Hard to Produce

Data submitters must resolve errors originating in case-management systems, meet rigid formatting rules, and wait a long time for feedback. Participants asked for **real-time, case-level feedback** rather than aggregate error reports delivered weeks later.

> *"I would like it to catch more things when I enter them. Like if there is no TANF, tell me now."* — 2020 Spring research

> *"It'd be good if instead of looking through a book, something will pop up and say, this is what's missing, or this is what you need to correct."* — 2020 Fall research

#### 2. Error Correction Is Opaque and Labor-Intensive

Grantees often cross-reference cryptic error codes against printed OFA coding guides. Different teams use different lookup keys: case numbers, internal client IDs, TANF item numbers, line numbers, last-four SSN, or DOB. An error message that helps one team may be useless to another.

> *"What can be a little challenging is it's going to give you the element number... Then it says if item 14 equals one to two item 22 must equal one to two. So what I have to do is on our ACF instructional guide, look for what is item 14. So I have to go to my book."* — 2020 Fall research

This suggests that future interoperability layers should expose **pluggable, grantee-specific error identifiers** rather than assume a single lookup key.

#### 3. Status and Transmission Visibility Are Poor

Grantees cannot easily confirm that a file was received, parsed, accepted, or rejected. Some received only an auto-reply from the FTANF mailbox. Auditors and program directors need proof of submission, but it is often missing or delayed.

> *"I never received something that I got back that said you've received your transmission. I need that for my auditor. Otherwise, I'm invisible to my office."* — 2020 Spring research

> *"I have never received confirmation that my data has been validated."* — 2021 Spring Tribal MVP research

The three notification events validated as "must-be" needs are: submission received, submission requires changes, and submission accepted.

#### 4. Terminology Gaps Between Federal and Grantee Staff

OFA staff refer to reports by section number (Section 1, Section 2, Section 3). STTs use terms like "active," "negative," "disagg," or "aggregate." Tribal participants uniformly recognized Section 2 as "Negative" because their vendor systems label it that way. Confusion over fiscal-year vs. calendar-year quarters caused real data-misalignment errors in pilot testing.

Lesson: any shared system must support **multiple user-facing labels for the same underlying data concept** and validate reporting-period selections against file contents.

#### 5. Legacy Tool Anxiety and Vendor Lock-In

Grantees have invested years in vendor case-management systems and fTANF workflows. They fear new systems will duplicate data entry, require IT resources they do not have, or force them to abandon trusted tools.

> *"If [the new TANF Data Portal] doesn't align with our current system, we would be duplicating data-entry."* — 2021 Spring Tribal MVP research

> *"I wouldn't change much about aggregate or stratum, what I would like to change is the TANF sampling process. It's really complicated, time consuming."* — 2020 Spring research

Migration strategy must be **additive and parallel**, not abrupt replacement.

#### 6. Small Teams and Knowledge Concentration

Many tribal and small-state teams depend on one or two long-tenured staff. Turnover or absence creates severe disruption.

> *"One person [a consultant] knows how to do something and we're just giving that to that one person — it's a bad thing if something happens."* — 2020 Fall research

> *"My goal is to try and get it where more than one person knows what's going on."* — 2020 Fall research

Systems should reduce training burden, make error guidance self-documenting, and support delegation without creating shared passwords or group accounts.

#### 7. Multiple Systems, Manual Handoffs

A typical grantee journey spans a case-management system, a data-mart or analytics tool, fTANF.exe or a vendor export, Excel, a text editor, and SFTP/email. Some participants copy and paste entire flat files together for year-end revisions.

> *"I don't want to have to use multiple software packages to groom the data to get just the way you guys want it."* — 2020 Fall research

> *"if I'm submitting multiple quarters, then I basically merge the files... on the note pad [copy/paste of multiple flat files]."* — 2020 Fall research

An interoperability layer that sits between a tribal case-management system and a federal portal must **accept the case-management system's native data shape** and handle the federal-format translation, rather than forcing users into yet another manual tool.

---

## Compliance and Security Constraints

TDP is a **FISMA moderate** system. The constraints below are binding for any system that stores or processes federal information, including information derived from tribal TANF programs.

### Authority to Operate (ATO)

- TDP received ATO from the ACF CIO on May 18, 2021, with an extension through May 24, 2024.
- ATO requires a risk-management and compliance assessment process coordinated with ACF OCIO.

### NIST SP 800-53 Controls Implemented

| Control | Topic | TDP Implementation Relevant to Interoperability |
|---|---|---|
| AC-2 | Account management | Role-based accounts (OFA Admin, OFA Analyst, Regional Staff, OCIO, STT Data Analyst); approval workflow; 180-day access reviews |
| AC-5 | Separation of duties | OFA System Admin grants roles; privileged functions separated from data-analyst functions |
| AC-6 | Least privilege | No privileges on account creation; access granted only to needed functions |
| AC-7 | Unsuccessful logon | Inherited from Login.gov / ACF AMS |
| AU-2 | Audit events | Logs for login/logout, data submissions, user management, privilege changes; inherited from Cloud.gov, Login.gov/AMS, and Django Admin |
| IA-8 | Identification and authentication (non-organizational users) | Login.gov for non-ACF users; ACF AMS with PIV/CAC for ACF users |
| SC-4 | Information in shared resources | Prevents unauthorized access to information in shared resources |
| SC-8 | Transmission confidentiality/integrity | TLS for all data in transit, including file uploads/downloads |
| SC-20 | Secure name/address resolution | DNS controls |
| SC-28 | Protection of information at rest | AES-256 encryption for S3, RDS, and Elasticsearch |
| SI-12 | Information handling | Proper handling of information according to its classification |

### Authentication and Identity

- **Non-ACF users** (tribal and state grantees) originally used Login.gov with MFA.
- **ACF users** authenticate via ACF AMS with PIV/CAC.
- A 2026 architecture update introduces **Keycloak as an OIDC broker** to decouple the application from individual identity-provider protocols, centralize credentials, and enable non-browser clients (CLI tools, API testing, CI/CD) to authenticate while still routing through Login.gov/AMS.

### Encryption and Data Handling

- Data at rest: AES-256 (S3, RDS, Elasticsearch).
- Data in transit: TLS 1.2+ via AWS load balancers and Cloud.gov.
- Files are scanned for viruses (ClamAV) before storage.
- PII/SSN handling is tightly controlled; some legacy STT files encrypted SSNs via fTANF.exe, and TDRS had a decryption script keyed to a header flag.

### Records Management (NARA)

- Maintain and store records according to NARA disposition schedules.
- Capture all NARA-required metadata for each record.
- Support litigation and FOIA holds.
- Ensure reliability, authenticity, integrity, usability, content, context, and structure of records.
- Provide audit trails and prevent unauthorized destruction or alienation of records.

### White House Cybersecurity Executive Order 14208

Key requirements mapped in TDP documentation:

- **MFA** for all users and HSPD-12/PIV for privileged users.
- **Encryption** at rest and in transit, FIPS 140-2 compliant.
- **Patch management** aligned to BOD 19-02 (15-day critical remediation).
- **TIC 3.0** / M-19-26 equivalent protections for systems not traversing the agency TIC.
- **NIST SP 800-53r5** controls and privacy controls for systems containing PII.

### Implications for Lake Raven

Any Corvid or eta-mu-sol component that touches federal reporting or tribal case-management data must plan for:

- FISMA categorization and ATO if it stores or processes federal information.
- NIST 800-53 controls, especially AC-2, AC-5, AC-6, AU-2, IA-8, SC-8, SC-28.
- Encryption at rest and in transit by default.
- Strong MFA; preference for PIV/CAC for federal users and phishing-resistant MFA for external users.
- Granular audit logging of data access, submissions, and user-management actions.
- Records-management lifecycle, disposition schedules, and hold capabilities.
- Minimal collection of PII; tokenization or pseudonymization where possible, consistent with Corvid's existing `*_token` pattern.

---

## Interoperability and Data-Standardization Lessons Learned

### 1. Federal Formats Are Legacy Constraints, Not User-Centered Designs

The fixed-width flat file is a byproduct of 1990s mainframe processing. It is not human-readable, requires character-perfect layout, and is error-prone. TDP's most successful early features were those that let users upload existing files and receive clearer feedback, not those that asked users to learn a new format.

**Transferable lesson:** Design for the user's existing data shape first; translate to the federal format as an engine concern.

### 2. Validation Should Be Two-Phase: Cleansing and Validating

TDP research clarified that users distinguish between:

- **Data cleansing** — correcting raw case data before it becomes a report.
- **Data validation** — verifying that a report file meets federal formatting and consistency rules.

Supporting the cleansing phase upstream (in the case-management or analytics tool) reduces fatal errors downstream. Validation feedback must be **actionable, case-specific, and expressed in the user's vocabulary**.

### 3. Status and Provenance Must Be First-Class

Grantees and auditors need a durable, queryable record of what was submitted, when, and whether it was accepted. TDP's Submission History and transmission reports address this, but research showed that even basic confirmation emails were inconsistently received.

**Transferable lesson:** An interoperability layer should emit structured, auditable events for every submission, parse, validation, and acceptance, with user-visible status and downloadable artifacts.

### 4. Error Reporting Must Be Customizable by Lookup Key

Because grantees use different internal identifiers, a single error presentation will not fit all. The TDP team generated the user story: *"As a grantee data analyst I only want to see data attributes useful for looking up records in my system."*

**Transferable lesson:** Error payloads should be rich enough to support multiple lookup keys (case number, internal client ID, SSN/DOB fragments, line/item number) and allow grantees to configure which keys are displayed.

### 5. Terminology and Reporting-Period Confusion Cause Real Data Errors

Fiscal vs. calendar quarters, "Closed" vs. "Negative," and section numbers vs. local names all created confusion. In the 2023 pilot, users selected the wrong year/quarter and would have caused downstream data misalignment if not caught.

**Transferable lesson:** User interfaces should validate selections against file contents and display familiar labels alongside canonical ones. Canonical identifiers should be validated at the API boundary.

### 6. Vendor Systems Are the Real Source of Truth

Grantees' case-management systems (often vendor-provided, government-wide "green screen" systems) are the source of truth. TDP was not going to replace them. The highest-value integrations were those that accepted vendor exports and returned clearer feedback.

**Transferable lesson:** Do not compete with the source-of-truth system; interoperate with it. Provide adapters, validators, and feedback loops that make the existing system a better federal-reporting citizen.

### 7. Security Must Be Visible and Trustworthy

Tribal participants identified secure data transfer as their top priority. They also feared adding another password, another VPN, and another portal. Successful designs emphasized transparent security, minimal account burden, and confirmation that data was received safely.

**Transferable lesson:** Security architecture should be explainable to users. Use federation where possible, minimize new credentials, and provide immediate confirmation of secure receipt.

### 8. Authentication Should Be Brokered, Not Hard-Coded

TDP's move from direct OIDC integrations to a Keycloak broker illustrates the value of decoupling an application from identity-provider protocols. This supports future IdP swaps, non-browser clients, and centralized observability.

**Transferable lesson:** Plan for an identity-broker layer if the system will serve multiple federal agencies, tribes, or authentication methods over time.

---

## Implications for Lake Raven / Corvid / eta-mu-sol

### For Corvid (Case Management / Workflow Engine)

- **No PHI at rest constraint remains absolute.** Any federal-reporting adapter must resolve identity-bearing fields in-memory only and use the established `*_token` pattern. The TANF experience reinforces why this rule exists: federal systems do store PII, and the boundary between case-management and reporting systems must be carefully governed.
- **Corvid should not become the source of truth for clinical or case-content data.** It should orchestrate workflows and hand structured data to reporting adapters, consistent with the tribal vendor-system pattern.
- **Error-handling and validation UX should be designed for tribal analysts.** Corvid adapters should produce clear, actionable, case-level feedback in vocabulary familiar to the local team, not just generic HTTP errors or raw schema messages.
- **Status and auditability are tribal data-sovereignty features.** A tribal grantee should be able to prove what was submitted, when, and to whom, without depending on a federal email auto-reply.

### For Rook (Population Health / Quality Measures)

- **Quality measures are analogous to TANF's WPR and caseload reports.** They aggregate case-level data into federally meaningful indicators. The TANF research shows that grantees want to see these reports quickly, compare themselves to peers, and use them for local policy improvement.
- **CQL → DEQM reporting can learn from TDP's error-feedback gaps.** If a measure calculation fails or a data element is missing, the error should point to the specific case or encounter, not dump a raw CQL exception.
- **Terminology mismatches will exist** between local tribal concepts (e.g., specific program names, service categories) and federal measure definitions. Rook should support local aliases and mapping layers.

### For lakeraven-ehr (SMART-on-FHIR / RPMS / VistA)

- **EHR is a source-of-truth system, like the tribal case-management vendors.** It should expose data via adapters, not be reimplemented.
- **FHIR R4 provides a more modern interoperability substrate than fixed-width files.** However, the TANF experience warns that the existence of a standard does not eliminate translation, validation, and status-visibility problems. A FHIR-to-federal-reporting pipeline will still need case-level validation, error feedback, and submission provenance.
- **Authentication and access control will be scrutinized.** SMART-on-FHIR already has OAuth2/OIDC patterns; the Keycloak-broker lesson suggests centralizing identity concerns rather than embedding IdP-specific logic in each engine.

### For eta-mu-sol (Sovereign AI / Infrastructure Layer)

- **Do not design sovereign infrastructure in isolation from real federal-reporting workflows.** TANF-app is a concrete example of the governance, latency, and accountability constraints that any sovereign data layer must serve.
- **Data sovereignty is not just about custody; it is about visibility.** Tribal grantees wanted to know what happened to their data after submission. A sovereign layer should provide durable, tribal-controlled logs of access, transformation, and transmission.
- **Interoperability is political, not merely technical.** The fact that tribes had different workflows, different vendor systems, and weaker communication channels than states is a governance gap. Technical design should reduce the burden of proving compliance and catching errors, which disproportionately affects smaller jurisdictions.

---

## Citations and References

All citations are to files within the cloned TANF-app repository at `/home/err/spaces/lakeraven/TANF-app/`.

### Background and Program Context

- `docs/Background/Project-Glossary.md` — Definitions of STT, TDRS, fTANF.exe, flat files, 477 tribes, ATO, and other key terms.
- `docs/Background/TANF-Program.md` — Program history, $16.5B block grant, four purposes, MOE.
- `docs/Background/Agency-Background.md` — ACF/OFA/OCIO/OPRE structure.
- `docs/Background/Current-TDRS.md` — Legacy data flow, file layouts, due dates, file sizes, encryption, parsing, validation, and OFA publications.

### Product Strategy and Stakeholders

- `docs/Product-Strategy/Vision-and-Stakeholders.md` — TDP mission, vision, theory of change, stakeholder map.
- `docs/Product-Strategy/Considerations-and-Planning.md` — Product considerations (user need, mission, feasibility), privacy/security principles, planning levels.
- `docs/Product-Strategy/README.md` — Product strategy directory overview.

### User Experience Research

- `docs/User-Experience/README.md` — UX research approach and directory guide.
- `docs/User-Experience/Research-Syntheses/README.md` — Index of all research syntheses and Mural boards.
- `docs/User-Experience/Research-Syntheses/2020, Fall - Understanding STT and OFA painpoints.md` — Pain-point prioritization, data cleansing vs. validation, holidays/deadlines, persona refinement.
- `docs/User-Experience/Research-Syntheses/2020, Fall - Understanding STT Roles, Source of Truth, and Metadata.md` — Case-management systems, error-correction processes, transmission history, encryption terminology, file naming, team roles, fiscal-year confusion.
- `docs/User-Experience/Research-Syntheses/2020, Spring - Understanding the local experience.md` — fTANF pain points, manual entry vs. import, lack of shared language, TDRS extranet nostalgia, perfect-file difficulty, transmission confirmation needs.
- `docs/User-Experience/Research-Syntheses/2020, Summer - Understanding Stakeholders and creating personas.md` — Personas (Grace, Elliott, Awinita), grantee and ACF stakeholder types, role diversity.
- `docs/User-Experience/Research-Syntheses/2021, Spring - Tribal MVP (Release 2) Design Sprint.md` — Tribal workshops, secure-transfer priority, vendor systems, notification needs, download needs, OFA email communications, access fatigue.
- `docs/User-Experience/Research-Syntheses/2021, Summer - Communicating Errors in TDP & Validations With Regional Staff.md` — Error patterns, error content testing, grantee lookup methods, customization of error data points.
- `docs/User-Experience/Research-Syntheses/2022, Summer - TDP 2.0 Pilot Program.md` — Pilot results, Login.gov friction, tribal discoverability in STT dropdown, "Closed" vs. "Negative" terminology, Section 4 stratum confusion, status visibility bugs.
- `docs/User-Experience/Research-Syntheses/2023, Winter - TDP 3.0 Pilot Program.md` — Fiscal vs. calendar quarter confusion, generic error messages, system-admin scaling issues.

### Security and Compliance

- `docs/Security-Compliance/README.md` — FISMA moderate, ATO status, documentation overview.
- `docs/Security-Compliance/boundary-diagram.md` — Data flow, S3/ClamAV, Login.gov/AMS, Cloud.gov, SendGrid.
- `docs/Security-Compliance/records-management.md` — NARA disposition, reliability, authenticity, integrity, usability, content, context, structure.
- `docs/Security-Compliance/WH_CybersecurityEO.md` — EO 14208 compliance: IPv6, TIC 3.0, BOD 19-02, MFA, encryption, HSPD-12, NIST 800-53r5.
- `docs/Security-Compliance/Security-Controls/README.md` — Control catalog overview.
- `docs/Security-Compliance/Security-Controls/ac-2/index.md` — Account management implementation.
- `docs/Security-Compliance/Security-Controls/ac-6/index.md` — Least privilege implementation.
- `docs/Security-Compliance/Security-Controls/au-2/index.md` — Audit events implementation.
- `docs/Security-Compliance/Security-Controls/sc-8/index.md` — Transmission confidentiality and integrity.
- `docs/Security-Compliance/Security-Controls/sc-28/index.md` — Encryption at rest.

### Technical Architecture and Data

- `docs/Technical-Documentation/Architecture-Decision-Record/002-Application-architecture.md` — Django/REST backend, React frontend.
- `docs/Technical-Documentation/Architecture-Decision-Record/005-application-authentication.md` — Login.gov/AMS, later Keycloak OIDC broker rationale.
- `docs/Technical-Documentation/Architecture-Decision-Record/007-object-storage.md` — Cloud.gov S3, AES-256, retention risks.
- `docs/Technical-Documentation/Architecture-Decision-Record/018-versioning-and-releases.md` — Gitflow and SemVer.
- `docs/Technical-Documentation/High-Level-Database-Documentation.md` — Postgres on Cloud.gov, file sizes, update frequency.
- `docs/Technical-Documentation/README.md` — Technical documentation directory overview.

---

## Bottom Line for the Lake Raven Engagement

The TANF-app research validates that tribal and small-jurisdiction data reporting is not a technology problem alone; it is a **translation, trust, and governance problem**. Lake Raven's engines can serve tribal data sovereignty best by:

1. **Respecting the source-of-truth system** (RPMS/VistA, vendor case-management, EHR) and providing adapters that translate to federal formats without forcing users to duplicate data entry.
2. **Making validation and error feedback case-level and local-vocabulary-aware**, so tribal analysts spend less time decoding federal error codes and more time fixing real data quality issues.
3. **Building submission provenance and status visibility as first-class features**, giving tribal programs the evidence they need for auditors, leadership, and federal partners.
4. **Designing security and access control from the start** against FISMA moderate / NIST 800-53 expectations, while minimizing new credential burden for tribal users.
5. **Keeping PHI out of Corvid's persistent storage** and resolving identity-bearing fields only at the adapter boundary, preserving the sovereignty and privacy of the people whose data flows through these systems.
