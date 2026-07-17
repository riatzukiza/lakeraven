I've created a comprehensive strategic roadmap for integrating lakeraven-ehr with VistA. The good news: you're already 60% there.

## Key Findings

**Your architecture is solid**: lakeraven-ehr is already designed as a SMART-on-FHIR Rails engine for RPMS/VistA, rpms-rpc speaks the VistA RPC Broker protocol, and vista-rpc extraction is underway. The battle cry to prove Oracle wrong about VistA has a clear technical path.

**Five-phase roadmap**:

1. **Complete vista-rpc extraction** - Merge PR #1, separate stock VistA namespaces from IHS-specific ones
2. **Map VA VistA RPCs** - Document File #2/200/100 differences, create DataMapper definitions for ORWPT/ORQQAL/GMRCOR
3. **Extend lakeraven-ehr backend abstraction** - Support both RPMS and VistA via configuration, FHIR resource adapters
4. **Jordan Hakeem support** - Verify YottaDB compatibility, prepare USTDA partnership materials
5. **WorldVistA Docker testing** - CI/CD integration with docker-vista [va](https://www.va.gov/vdl/documents/Infrastructure/Kernel/krn_8_0_sm_kids_ug.pdf)

**Strategic opportunity**: Congressional pressure on VA's $37B Oracle Cerner contract creates reversion scenarios where 170+ VA medical centers need FHIR interoperability for existing VistA. Jordan's Hakeem system serves 462 facilities and 7M+ patients on VistA/YottaDB. The VA has already validated SMART-on-FHIR on VistA with their Covid-19 Patient Manager pilot. [github](https://github.com/WorldVistA/docker-vista)

**Immediate next steps**:
- Merge vista-rpc PR #1 to establish shared infrastructure
- Set up docker-vista local test environment  
- Begin VA RPC audit using WorldVistA as reference
- Document File #2 (Patient) differences between VA and RPMS

The full report covers architecture diagrams, DataMapper patterns, FHIR resource mapping strategies, testing approaches, risk mitigation, and deployment documentation requirements. Everything you need to prove Oracle wrong about VistA modernization.
