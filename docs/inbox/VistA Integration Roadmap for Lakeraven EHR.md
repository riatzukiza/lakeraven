# VistA Integration Roadmap for Lakeraven EHR

## Executive Summary

Lakeraven EHR is positioned to become a standards-based FHIR R4 interface for VistA, the comprehensive healthcare IT system used by the VA, IHS, and healthcare organizations worldwide. The architecture is already in place: lakeraven-ehr provides SMART-on-FHIR Rails engine capabilities, rpms-rpc speaks the VistA RPC Broker protocol, and vista-rpc is being extracted to handle stock VistA namespaces. This roadmap addresses the technical work needed to prove Oracle wrong about VistA's modernization potential and enable FHIR interoperability across 170+ VA medical centers, IHS facilities, and international VistA deployments including Jordan's Hakeem system.[^1][^2]

The strategic opportunity is significant: Congressional pressure on the VA's $37B Oracle Cerner contract creates a scenario where VA medical centers may revert to VistA while still requiring FHIR interoperability for ONC/CMS mandates. Jordan's Hakeem system serves 462 facilities and 7M+ patient records on VistA. Combined with IHS RPMS deployments, this represents a massive addressable market for standards-based EHR modernization.

## Current Architecture

### Lakeraven EHR Foundation

Lakeraven-ehr is a Rails 8.1+ engine designed as a SMART-on-FHIR interface for RPMS/VistA backends. The gemspec describes it as providing "FHIR R4 Patient/Practitioner reads against RPMS/VistA backends via rpms-rpc" with US Core conformance, SMART auth, and PHI audit logging. Key dependencies include:

- Rails 8.1.0+ for the engine framework
- Doorkeeper 5.8 for OAuth2/SMART authorization
- Pundit 2.4 for authorization policies
- rpms-rpc 0.1 for VistA RPC communication

The current implementation is minimal but functional, with the core infrastructure in place as a Ruby gem that can be mounted into Rails applications.

### RPC Communication Layer

The rpms-rpc gem provides pure Ruby RPC client capabilities for VistA/RPMS, speaking both CIA/XWB (port 9100) and BMX (port 9200) broker protocols. The gem is designed to be Rails-independent, making it reusable across workers, scripts, and engines.

Key components include:

- **Connection lifecycle**: `connect`, `disconnect`, `connected?` methods
- **Authentication**: XUS SIGNON SETUP, XUS AV CODE, cipher encrypt
- **Application context**: XWB CREATE CONTEXT for namespace activation
- **Parameter encoding**: VistA's `1{len}00f{value}\x04` wire format
- **Response parsing**: Caret-delimited and XML response parsing
- **FileMan date conversions**: Ruby Date/Time ↔ FileMan format
- **PHI sanitization**: HIPAA-aligned log line sanitizer
- **DataMapper**: Declarative RPC-to-Ruby field mappings
- **MockClient**: Hermetic test double with seeded data
- **SecurityKeys/UserRoles/Capabilities**: Symbolic RPMS authorization API

The gem enforces strict-by-default credential handling, raising errors if production environments attempt to use development credentials like PROV123/PROV123!!.

### VistA RPC Extraction

The vista-rpc gem is being extracted from rpms-rpc to handle stock VistA and kernel RPC namespaces. The extraction plan includes:

**Stock VistA namespaces**:
- ORWPT, ORWU, ORWPCE, ORWLRR, ORWRA, ORWRP, ORWOR, ORWORR, ORWDAL32, ORQQ*
- XUS, XU, XQAL, XM
- TIU, GMTS, GMV, MAG, PXRM, PSO, ORWDXC
- CIAVMRPC, CIAVMCFG, CIAVCXUS (CIA Broker session bootstrap)

Pull request #1 moves shared infrastructure utilities into vista-rpc with proper namespace rewrites. The IHS-specific RPC namespaces (BHD, BIPC, BMC, BEHO, BPHR, BQI, BGO, MAGG) remain in rpms-rpc.

## Strategic Context

### Battle Cry: Prove Oracle Wrong

Oracle's 2023 blog post "Veterans Deserve Better than VistA" argued that VistA is outdated and must be replaced. The lakeraven community's battle cry is to demonstrate that VistA can be modernized through standards-based FHIR interfaces without replacing the battle-tested clinical core.

The VA's experience with Oracle Cerner validates this approach. Multiple Congressional bills (Budzinski bill, Termination Act) pressure VA on the $37B EHR contract. The VA paused all future roll-outs in April 2023, and has cut support work after canceling hundreds of contracts. If the Cerner contract is terminated, VA's 170+ medical centers will need FHIR interoperability for existing VistA installations to meet ONC/CMS mandates.[^1]

### Market Opportunity

**VA VistA**: 170+ VA medical centers represent the largest VistA deployment globally. Same rpms-rpc gem, different DataMapper mappings for VA-specific file structures.

**Jordan Hakeem**: Jordan's national EHR runs on VistA/YottaDB serving 462 facilities and 7M+ patient records. Electronic Health Solutions operates the system, and 15 new facilities joined in 2026. USTDA has an established US-Jordan health IT funding pipeline.

**IHS RPMS**: Resource and Patient Management System serves Indian Health Service facilities with VistA-descended infrastructure. Already supported by rpms-rpc.

**WorldVistA Community**: Open source VistA distributions used by hundreds of enterprises worldwide. The 43rd VistA Community Meeting occurred in February 2026, demonstrating continued active development.[^3][^1]

### SMART-on-FHIR Validation

The VA has successfully deployed SMART-on-FHIR applications on VistA, including the Covid-19 Patient Manager pilot. This demonstrates that:[^4]

1. VistA can expose FHIR R4 APIs with real-time data access[^4]
2. SMART launch protocols work with legacy CPRS systems[^4]
3. Standards-based CDS tools can integrate without EHR replacement[^4]
4. The approach enables an ecosystem of clinical applications across EHRs[^4]

The VA's architecture uses a SMART-on-FHIR container that handles launch, context sync, authentication, and authorization, providing access to patient data via FHIR R4 API.[^4]

## Technical Roadmap

### Phase 1: Complete vista-rpc Extraction

**Objective**: Establish vista-rpc as the canonical stock VistA RPC client, separating IHS-specific namespaces into rpms-rpc.

**Tasks**:

1. **Merge PR #1**: Move shared infrastructure utilities (PhiSanitizer, FilemanDateParser, ParameterEncoder, ResponseParser, XmlResponseParser, SecurityKeys, UserRoles, DataMapper) to vista-rpc with namespace rewrites

2. **Extract stock VistA RPC definitions**: Move DataMapper mappings for ORWPT, ORWU, XUS, XU, TIU, GMTS, and other stock VistA namespaces from rpms-rpc to vista-rpc

3. **Update rpms-rpc dependency**: Make rpms-rpc depend on vista-rpc for shared infrastructure, eliminating code duplication

4. **Verify against M source**: Every RPC mapping must reference actual M source in the CIVITAS FOIA-RPMS repository per ADR 0002

5. **Document RPC coverage**: Update docs/rpcs.md with audit trail of verified stock VistA RPCs

**Success criteria**:
- vista-rpc gem publishes to RubyGems
- rpms-rpc successfully requires vista-rpc for shared utilities
- All tests pass with hermetic MockClient coverage
- RPC coverage matrix generated via `rake coverage:matrix`

### Phase 2: Map VA VistA RPCs to DataMapper

**Objective**: Support VA-specific RPC patterns and file structures that diverge from IHS RPMS.

**Tasks**:

1. **Audit VA vs IHS file structure differences**:
   - File #2 Patient: Document field differences between VA and RPMS
   - File #200 User: VA access/verify patterns vs RPMS
   - File #100 Orders: VA-specific order check logic
   - File #44 Hospital Location: VA department structures
   - File #52 Pharmacy: VA formulary vs RPMS formulary

2. **Map VA CPRS RPC namespaces**:
   - ORWPT (Patient selection, demographics)
   - ORQQAL (Allergies)
   - GMRCOR (Consults/Requests)
   - ORWLR (Lab results)
   - ORWRA (Radiology)
   - ORWDX (Orders)
   - ORWDBA (Discharge summary)
   - GMRV (Vitals)
   - PXRM (Clinical reminders)

3. **Create VA-specific DataMapper mappings**:
   - Define field-based mappings for caret-delimited responses
   - Define text_blob mappings for narrative sections
   - Define scalar mappings for simple values
   - Document VA file structure nuances in comments

4. **Add VA authentication support**:
   - Same XUS SIGNON protocol
   - Different access/verify code patterns
   - VA-specific security key requirements
   - Document credential requirements

5. **Test against WorldVistA/OSEHRA**:
   - Use docker-vista for local testing[^5][^3]
   - Verify RPC calls against open source VA VistA
   - Document any VA-specific response format variations

**Success criteria**:
- DataMapper mappings for core VA CPRS RPCs (ORWPT, ORQQAL, GMRCOR)
- Authentication works against WorldVistA docker instance
- Hermetic test coverage with MockClient seeded VA data
- Documentation of VA vs RPMS file structure differences

### Phase 3: Extend Lakeraven EHR for VistA Backend

**Objective**: Enable lakeraven-ehr to work with both RPMS and VA VistA backends through configuration.

**Tasks**:

1. **Backend configuration abstraction**:
   ```ruby
   Lakeraven::EHR.configure do |c|
     c.backend = :vista # or :rpms
     c.client = VistaRpc::CiaClient.new(host: "vista.va.gov", port: 9100)
   end
   ```

2. **FHIR resource adapters**:
   - Patient resource: Map VistA File #2 to FHIR Patient
   - Practitioner resource: Map VistA File #200 to FHIR Practitioner
   - Observation resource: Map VistA vitals to FHIR Observation
   - Condition resource: Map VistA problems to FHIR Condition
   - MedicationStatement: Map VistA meds to FHIR MedicationStatement[^2]

3. **US Core conformance validation**:
   - Ensure Patient resource meets US Core Patient profile
   - Ensure Practitioner meets US Core Practitioner profile
   - Include required extensions (race, ethnicity, birthsex)
   - Validate search parameter support

4. **SMART authorization integration**:
   - OAuth2 flows via Doorkeeper
   - SMART scopes: patient/*.read, user/*.read
   - Launch context handling (patient, encounter)
   - Token introspection and refresh

5. **PHI audit logging**:
   - Log all FHIR resource access
   - Sanitize PHI in logs via PhiSanitizer
   - Timestamp and user attribution
   - Compliance with HIPAA audit requirements

**Success criteria**:
- lakeraven-ehr can switch between RPMS and VistA backends via config
- FHIR Patient and Practitioner resources read from VistA
- US Core validation passes
- SMART launch works with test authorization server
- PHI audit logs demonstrate proper sanitization

### Phase 4: Jordan Hakeem VistA Support

**Objective**: Verify compatibility with Jordan's Hakeem VistA deployment running on YottaDB.

**Tasks**:

1. **Protocol compatibility verification**:
   - Confirm CIA RPC protocol works with Hakeem's VistA listener
   - Document any YottaDB vs Cache/IRIS differences
   - Test against WorldVistA on YottaDB if Hakeem test instance unavailable

2. **Hakeem-specific RPC research**:
   - Document Hakeem RPC names if they differ from standard VistA
   - Map Hakeem file structures
   - Add DataMapper mappings for Hakeem-specific RPCs

3. **USTDA partnership materials**:
   - Create deployment guides for Hakeem integration
   - Document FHIR interoperability benefits for Jordan MoH
   - Prepare technical briefing on SMART-on-FHIR capabilities

**Success criteria**:
- Documented compatibility with YottaDB-based VistA
- Test connection to Hakeem-compatible instance if available
- Partnership materials prepared for USTDA discussions
- Hakeem-specific deployment documentation

### Phase 5: WorldVistA Docker Testing Environment

**Objective**: Establish reproducible testing infrastructure for VistA integration.

**Tasks**:

1. **Docker-based test environment**:
   - Use WorldVistA/docker-vista for CI/CD integration[^3][^5]
   - Document setup for developers
   - Automate container provisioning in test suite

2. **CPRS client integration testing**:
   - Test RPC calls used by CPRS client
   - Verify order entry workflows
   - Validate patient selection and demographics[^1]

3. **Continuous integration**:
   - GitHub Actions workflow for docker-vista tests
   - Automated RPC compatibility testing
   - FHIR resource validation against US Core profiles

4. **KIDS package development**:
   - Research KIDS distribution format[^6][^7]
   - Consider KIDS packages for VistA-side enhancements
   - Document KIDS installation procedures for sites

**Success criteria**:
- Reproducible docker-vista test environment
- CI/CD pipeline validates VistA integration
- Developer documentation for local testing
- Understanding of KIDS package distribution (if needed)

## Implementation Architecture

### Component Relationships

```
┌─────────────────────────────────────────────────────────────┐
│                      Lakeraven EHR                          │
│                 (Rails Engine - SMART-on-FHIR)              │
│                                                             │
│  ┌──────────────────┐  ┌──────────────────┐               │
│  │  FHIR Resources  │  │  SMART Auth      │               │
│  │  - Patient       │  │  - Doorkeeper    │               │
│  │  - Practitioner  │  │  - OAuth2        │               │
│  │  - Observation   │  │  - Scopes        │               │
│  └────────┬─────────┘  └──────────────────┘               │
│           │                                                 │
│           ▼                                                 │
│  ┌─────────────────────────────────────────┐               │
│  │         Backend Abstraction             │               │
│  │     (RPMS vs VistA Configuration)       │               │
│  └────────┬─────────────────────────────────┘              │
└───────────┼──────────────────────────────────────────────┘
            │
            │  depends on
            ▼
┌─────────────────────────────────────────────────────────────┐
│                      rpms-rpc                               │
│            (IHS-specific RPC namespaces)                    │
│  - BHD, BIPC, BMC, BEHO, BPHR, BQI, BGO, MAGG              │
│  - IHS-specific file structures                            │
│                                                             │
│           depends on                                        │
│           ▼                                                 │
└─────────────────────────────────────────────────────────────┘
            │
┌───────────┴──────────────────────────────────────────────────┐
│                      vista-rpc                               │
│         (Stock VistA / Kernel RPC namespaces)                │
│                                                              │
│  RPC Namespaces:                                             │
│  - ORWPT, ORWU, ORWPCE, ORWLRR, ORWRA, ORWRP               │
│  - XUS, XU, XQAL, XM                                        │
│  - TIU, GMTS, GMV, MAG, PXRM, PSO, ORWDXC                  │
│  - CIAVMRPC, CIAVMCFG, CIAVCXUS                            │
│                                                              │
│  Shared Infrastructure:                                      │
│  - Client (CIA/BMX)        - ParameterEncoder               │
│  - PhiSanitizer            - ResponseParser                 │
│  - FilemanDateParser       - XmlResponseParser              │
│  - DataMapper              - MockClient                     │
│  - SecurityKeys            - UserRoles                      │
│  - Capabilities                                             │
└──────────────────────────────────────────────────────────────┘
            │
            │  TCP/IP Socket
            ▼
┌──────────────────────────────────────────────────────────────┐
│                   VistA / RPMS Backend                       │
│                                                              │
│  RPC Broker:                                                 │
│  - CIA/XWB (port 9100)                                      │
│  - BMX (port 9200)                                          │
│                                                              │
│  MUMPS/M Runtime:                                            │
│  - GT.M / YottaDB / Cache / IRIS                            │
│                                                              │
│  FileMan Database:                                           │
│  - File #2 (Patient)                                        │
│  - File #200 (User)                                         │
│  - File #100 (Orders)                                       │
│  - Etc.                                                     │
└──────────────────────────────────────────────────────────────┘
```

### FHIR Resource Mapping Strategy

**Patient Resource**:
```ruby
# VistA File #2 → FHIR Patient
RPC: ORWPT SELECT
Fields: NAME^SEX^DOB^SSN^
FHIR mapping:
  name: HumanName from NAME (LAST,FIRST)
  gender: from SEX (M/F → male/female)
  birthDate: from DOB (FileMan date)
  identifier: SSN as Identifier
```

**Practitioner Resource**:
```ruby
# VistA File #200 → FHIR Practitioner  
RPC: XUS GET USER INFO
Fields: DUZ^NAME^TITLE^SERVICE^
FHIR mapping:
  identifier: DUZ as Identifier
  name: HumanName from NAME
  qualification: from TITLE
```

**Observation Resource** (Vitals):
```ruby
# VistA Vitals → FHIR Observation
RPC: GMRV VITAL/CAT/QUAL
Fields: DATE^TYPE^VALUE^UNIT^
FHIR mapping:
  effectiveDateTime: from DATE
  code: LOINC from TYPE
  valueQuantity: from VALUE^UNIT
```

### DataMapper Pattern

The DataMapper provides declarative RPC-to-Ruby field mappings:

```ruby
# Field-based mapping (caret-delimited)
RpmsRpc::DataMapper.define do
  mapping :patient_select do
    rpc "ORWPT SELECT"
    fields [:name, :sex, :dob, :ssn]
    parse_strategy :caret_delimited
  end
end

# Usage
patient = RpmsRpc::DataMapper.patient_select.fetch_one("123")
# => { name: "DOE,JOHN", sex: "M", dob: #<Date>, ssn: "123-45-6789" }
```

**Text blob mapping**:
```ruby
mapping :section_data do
  rpc "TIU GET RECORD TEXT"
  parse_strategy :text_blob
end
```

**Scalar mapping**:
```ruby
mapping :section_save do
  rpc "TIU SET DOCUMENT TEXT"
  parse_strategy :scalar
end
```

**Collection mapping with filtering**:
```ruby
mapping :patient_list do
  rpc "ORWPT LIST ALL"
  parse_strategy :collection
  filter_field :name
end
```

The MockClient auto-detects mapping type and stores data in the expected format for hermetic testing.

## Testing Strategy

### Hermetic Test Coverage

All RPC interactions use MockClient for hermetic testing with no live VistA dependency:

```ruby
RpmsRpc.mock! do |m|
  # Seed patient data
  m.seed(:patient_select, "123", {
    name: "DOE,JOHN",
    sex: "M",
    dob: Date.new(1980, 1, 15),
    ssn: "123-45-6789"
  })
  
  # Seed text blob
  m.seed(:section_data, "456", "NAME: DOE,JOHN\nSEX: M\nDOB: 01/15/1980")
  
  # Seed scalar
  m.seed(:section_save, "789", { success: true })
  
  # Seed collection with filter
  m.seed_collection(:patient_list, [
    { dfn: "123", name: "DOE,JOHN" },
    { dfn: "456", name: "SMITH,JANE" }
  ], filter_field: :name)
end

# Fetch through DataMapper - same API as production
patient = RpmsRpc::DataMapper.patient_select.fetch_one("123")
```

### Integration Test Levels

**Level 1: Wire Format Tests**
- Construct packet bytes and assert layout
- Verify CIA/BMX framing
- Test parameter encoding edge cases

**Level 2: DataMapper Tests**
- Field/text_blob/scalar round-trip
- Parse + format validation
- Error handling for malformed responses

**Level 3: Gateway Tests**
- Domain-specific RPC patterns (patient sections, health summary)
- Realistic mock data flows
- Full fetch chain validation

**Level 4: Docker-VistA Integration**
- Live RPC calls against docker-vista[^5][^3]
- CI/CD automated testing
- Protocol compatibility verification

### Continuous Integration

GitHub Actions workflow:
```yaml
name: VistA Integration Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      vista:
        image: worldvista/vxvista
        ports:
          - 9430:9430
          - 2222:22
    steps:
      - uses: actions/checkout@v3
      - name: Set up Ruby
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: 3.4
      - name: Bundle install
        run: bundle install
      - name: Run hermetic tests
        run: bundle exec rake test
      - name: Run integration tests
        run: bundle exec rake test:integration
        env:
          VISTA_RPC_HOST: localhost
          VISTA_RPC_PORT: 9430
```

## Documentation Requirements

### Developer Documentation

1. **Setup Guide**:
   - Installing vista-rpc and rpms-rpc gems
   - Configuring lakeraven-ehr for VistA vs RPMS
   - Docker-vista local development environment
   - Environment variables and credentials

2. **RPC Reference**:
   - DataMapper mapping catalog
   - RPC parameter formats
   - Response parsing examples
   - Error handling patterns

3. **FHIR Resource Mapping**:
   - VistA File → FHIR Resource mappings
   - US Core profile conformance
   - Search parameter support
   - Include/revinclude behavior

4. **Testing Guide**:
   - MockClient usage patterns
   - Seeding test data
   - Integration test setup
   - CI/CD pipeline configuration

### Deployment Documentation

1. **Production Deployment**:
   - Credential management (access/verify codes)
   - RPC broker firewall rules
   - SSL/TLS configuration
   - Load balancing considerations

2. **VA-Specific Deployment**:
   - VA file structure nuances
   - VA security key requirements
   - VA access/verify code patterns
   - VA network connectivity requirements

3. **Jordan Hakeem Deployment**:
   - YottaDB-specific considerations
   - Hakeem RPC differences
   - USTDA partnership materials
   - Arabic localization considerations

4. **SMART-on-FHIR Integration**:
   - Authorization server setup
   - SMART scope configuration
   - Launch context handling
   - Token management

### Compliance Documentation

1. **Security and Privacy**:
   - PHI sanitization in logs
   - HIPAA audit trail requirements
   - Access control via Pundit policies
   - Data encryption requirements

2. **Interoperability Standards**:
   - FHIR R4 conformance
   - US Core profile adherence
   - SMART-on-FHIR specification compliance
   - ONC certification considerations

3. **Clinical Safety**:
   - Data mapping validation
   - Known limitations
   - Clinical decision support considerations
   - Order safety checks

## Risk Mitigation

### Technical Risks

**Risk**: VA file structures differ significantly from documented RPMS structures  
**Mitigation**: Incremental DataMapper development with WorldVistA validation, document all differences

**Risk**: YottaDB behavior differs from Cache/IRIS for Hakeem deployment  
**Mitigation**: Test against WorldVistA on YottaDB, engage YottaDB community for support

**Risk**: RPC protocol undocumented edge cases  
**Mitigation**: Verify all RPCs against M source in FOIA-RPMS per ADR 0002

**Risk**: FHIR resource mappings lose clinical fidelity  
**Mitigation**: Clinical review of mappings, document transformation limitations, version all mappings

### Strategic Risks

**Risk**: VA commits to Oracle Cerner despite Congressional pressure  
**Mitigation**: Jordan Hakeem and IHS RPMS markets remain viable, open source VistA community continues

**Risk**: Regulatory changes impact SMART-on-FHIR adoption  
**Mitigation**: Track ONC rules, maintain US Core conformance, participate in standards development

**Risk**: Competition from IRIS for Health FHIR server  
**Mitigation**: Position as lightweight alternative, emphasize open source and portability[^8]

### Operational Risks

**Risk**: Production VistA instances have unexpected RPC restrictions  
**Mitigation**: Document known restrictions per site, provide configuration options, test against multiple environments

**Risk**: Access/verify code management complexity in production  
**Mitigation**: Strict credential validation per rpms-rpc design, clear deployment documentation, secret management integration

**Risk**: PHI exposure through logs or error messages  
**Mitigation**: PhiSanitizer active by default, audit log sanitization, developer training on PHI handling

## Success Metrics

### Technical Metrics

- **RPC Coverage**: 80%+ of CPRS RPC calls mapped in vista-rpc
- **Test Coverage**: 95%+ code coverage with hermetic tests
- **US Core Conformance**: 100% validation pass rate for implemented resources
- **Integration Tests**: All docker-vista integration tests passing in CI/CD

### Adoption Metrics

- **Deployments**: 3+ production VistA sites using lakeraven-ehr
- **GitHub Stars**: 100+ stars across lakeraven org repositories
- **Community Contributors**: 10+ external contributors
- **Documentation Completeness**: 100% of public API documented

### Strategic Metrics

- **VA Engagement**: Active dialogue with VA technical teams on VistA modernization
- **Jordan Partnership**: USTDA-facilitated discussions with Jordan MoH on Hakeem integration
- **IHS Adoption**: Production deployment at IHS facility
- **Oracle Rebuttal**: Published case study proving VistA modernization viability

## Conclusion

The technical foundation for VistA integration is substantially complete. Lakeraven-ehr provides the SMART-on-FHIR Rails engine, rpms-rpc speaks VistA RPC Broker protocol, and vista-rpc extraction isolates stock VistA namespaces. The primary remaining work is:

1. Complete vista-rpc gem extraction and publication
2. Map VA-specific RPC patterns and file structures
3. Extend lakeraven-ehr backend abstraction for VistA vs RPMS
4. Test against WorldVistA docker instances
5. Deploy pilot at VA, IHS, or Hakeem site

This work directly addresses Congressional concerns about VA EHR modernization costs, enables FHIR interoperability for Jordan's 7M+ patient Hakeem system, and proves that VistA can meet modern interoperability standards without wholesale replacement. The battle cry to prove Oracle wrong has a clear technical path forward with measurable deliverables and significant strategic impact.

---

## References

1. [Kernel Installation and Distribution System (KIDS) User Guide](https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_sm_kids_ug.pdf) - Kernel Installation and Distribution System (KIDS) is the Kernel module used to distribute and insta...

2. [WorldVistA/FHIR-on-VistA: To develop and promote ...](https://github.com/WorldVistA/FHIR-on-VistA) - Java FHIR API returns FHIR data as R4 (as of v2.0.0). The VistA FHIR Data Loader can generate high q...

3. [WorldVistA/docker-vista: Dockerfile for VistA instances](https://github.com/WorldVistA/docker-vista) - this repository enables you to create VistA or RPMS instances on IRIS. A working Docker installation...

4. [HIMSS PowerPoint Presentation](https://legacy.himss.org/sites/hde/files/handout-162-NEW_209.pdf)

5. [GitHub - KRMAssociatesInc/docker-vista: Dockerfile for VistA instances](https://github.com/KRMAssociatesInc/docker-vista) - Dockerfile for VistA instances. Contribute to KRMAssociatesInc/docker-vista development by creating ...

6. [KIDS (Kernel Installation and Distribution System)](http://vistaexpertise.net/vista/whitepapers/kids-v9-2020/) - It is a utility to export software and necessary companion data in a way that can be easily installe...

7. [Updating A VistA System](https://www.hardhats.org/projects/New/UpdatingAVistASystem.html) - The system that is used to update VistA is the Kernel Installation Distribution System (KIDS). KIDS ...

8. [Read gateways should migrate from RPC queries to IRIS for ...](https://github.com/lakeraven/lakeraven-ehr/issues/92) - With IRIS for Health as the target platform, these should be replaced with standard FHIR R4 API call...

