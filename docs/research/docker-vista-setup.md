# Local VistA Test Environment (WorldVistA VEHU)

Provides a reproducible local VistA instance for integration testing without
production credentials.

## Quick start

Start the pre-built WorldVistA VEHU image:

```bash
docker compose -f docker-compose.vehu.yml up -d
```

Wait for the container to finish starting (YottaDB recovery, TaskMan, etc.).
The XWB broker on port `9430` is usually ready within 30–60 seconds.

## Ports

| Host port | Container port | Purpose |
|-----------|----------------|---------|
| 9430      | 9430           | XWB RPC broker (used by `vista-rpc` / `rpms-rpc`) |
| 8002      | 8001           | VistALink (mapped away from host 8001 to avoid conflicts) |
| 9081      | 9080           | M Web Server |

Port 8001 is avoided on the host because many local Node/development servers
already bind it.

## Default synthetic credentials

VEHU ships with publicly documented synthetic users. The most useful one for
RPC work is:

```
NAME           ACCESS    VERIFY
PROGRAMMER,ONE PRO1234   PRO1234!!
```

These are development-only credentials. Do not use them outside local test
containers.

## Verify connectivity with `rpms-rpc`

The XWB broker protocol is the same for VistA and RPMS, so `RpmsRpc::CiaClient`
connects to VEHU on port `9430`:

```ruby
require "rpms_rpc/client"
require "rpms_rpc/cia_client"

client = RpmsRpc::CiaClient.new(host: "127.0.0.1", port: 9430)
client.connect
result = client.authenticate("PRO1234", "PRO1234!!")
puts result.inspect
# => { success: true, duz: 1 }
client.disconnect
```

Run from the `rpms-rpc` directory with `bundle exec ruby ...`.

## Synthetic probe patient and coverage

Use bundled synthetic patient DFN `100022` for live read-only probes. As of
2026-07-16 it has non-empty demographics (`ORWPT SELECT`, `ORWPT ID INFO`),
allergies (`ORQQAL LIST`, `ORQQAL DETAIL`), vitals (`ORQQVI VITALS`), and
consults (`ORQQCN LIST`, `ORQQCN GET CONSULT`). As of 2026-07-17 it also has
medications: `ORQQPS LIST` returns 4 active meds with blank dates (current
profile) and 17 with a wide FileMan date range — outpatient pharmacy is
installed and usable on the VEHU image.

### Required RPC parameters (not context or patch issues)

Two RPCs that previously looked like context failures are actually missing
required parameters. VistA M routines read RPC parameters as local variables
without `$GET` guards, so an omitted parameter raises an M error
(`%YDB-E-LVUNDEF`), not a soft empty response:

- `ORQQPL LIST` is `LIST(ORPY,DFN,STATUS)` in `ORQQPL.m`. `STATUS` selects
  `(A)ctive`, `(I)nactive`, or `""` for all, and must always be sent.
  With it, DFN `100022` returns a clean reachable-empty
  `^No problems found.` response.
- `ORQQPS LIST` is `LIST(ORY,ORPT,ORSTRTDT,ORSTOPDT)` in `ORQQPS.m`. Both
  FileMan date params must always be sent; `""` for both means the current
  medication profile (`OCL^PSOORRL` defaults).
- `ORWLRR INTERIM` (and the other `SELECT^LR7OGM`-backed lab report RPCs)
  take their date range **most-recent-first**: `SELECT^LR7OGM` inverts
  `SDATE`/`EDATE` itself (`9999999-date`) and iterates reverse-
  chronologically, so `(DFN, 3991231, 2990101)` returns data while the
  forward order silently returns `No Data Found` for every patient. Note the
  response is a human-readable interim report (header lines, test rows,
  `===` separators), not caret-delimited records.

`RpmsRpc::Problem.for_patient` and `RpmsRpc::Medication.for_patient` send
these parameters as of the `vista-support` branch. `VistaRpc::Lab.for_patient`
no longer uses `ORWLRR INTERIM` at all — structured results come from the
CPRS graphing pair `ORWGRPC ITEMS` (enumerate the patient's lab tests) +
`ORWGRPC ITEMDATA` (datapoints per test from the `^PXRMINDX(63)`
verified-results index); the interim report text is exposed separately as
`VistaRpc::Lab.interim_report` (see
`kanban/lakeraven-vista-lab-interim-shape.md`).

### No seeding needed — data locations (verified 2026-07-17)

A full scan of all 1109 bundled patients showed every mapped domain already
has synthetic demo data; no FileMan seed routine is required:

- **Labs:** present for DFN `100022` (44-line interim report) once the date
  order above is used.
- **Radiology:** `ORWRA IMAGING EXAMS1` returns exams for DFNs `69`, `78`,
  `83`, `101`, `104`, `105`, `100863`, `100895`, `101043` (e.g. DFN 69 has
  3 verified exams at CAMP MASTER). `ORWRA REPORT LIST` and `ORWRA REPORT`
  are **not registered** to `OR CPRS GUI CHART` on this image — that is an
  option/context limitation, not missing data.
- **Problems:** DFNs `100001`–`100003` (5 entries each); `100022` has none.

The shape probe uses `VEHU_PROBLEMS_DFN` (default `100001`) and
`VEHU_RAD_DFN` (default `69`) for those domains.

## Live integration tests

`rpms-rpc/test/integration/vehu_cprs_workflows_test.rb` runs read-only
CPRS-style workflows (auth, patient search/demographics, problems, allergies,
vitals, medications, consult list + detail) against the local VEHU container
and validates response shapes through the DataMapper mappings. The tests are
double-gated: they skip unless `VEHU_INTEGRATION=1` is set, and skip when the
container is unreachable, so the default `rake test` stays hermetic.

```bash
cd rpms-rpc
VEHU_INTEGRATION=1 bundle exec rake test
```

Host/port/credentials and probe DFNs default to the values in this document
and can be overridden with `VEHU_HOST`, `VEHU_PORT`, `VEHU_ACCESS_CODE`,
`VEHU_VERIFY_CODE`, `VEHU_DFN`, and `VEHU_PROBLEMS_DFN`.

## Stop / reset

```bash
# Stop
docker compose -f docker-compose.vehu.yml down

# Stop and remove data (start fresh next time)
docker compose -f docker-compose.vehu.yml down -v
docker rm lakeraven-vehu
```

## Platform notes

- The image is ~1.6 GB compressed and expands to several GB.
- First boot runs YottaDB journal recovery and starts TaskMan/Rocto; this can
take 30–60 seconds depending on the machine.
- On Linux, Docker bind to `0.0.0.0` may conflict with host services. If port
`8002` is also taken, change the mapped host port in `docker-compose.vehu.yml`.

## References

- WorldVistA/docker-vista: https://github.com/WorldVistA/docker-vista
- WorldVistA VEHU image: https://hub.docker.com/r/worldvista/vehu
