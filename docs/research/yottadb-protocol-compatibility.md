# CIA/XWB RPC Broker Protocol Compatibility: YottaDB vs Caché/IRIS

**Task:** `kanban/lakeraven-vista-yottadb-protocol-check.md` (roadmap 4.1)
**Status of evidence:** Live, on a WorldVistA VEHU container running on
YottaDB. Not yet tested against a real Hakeem instance — see
[What remains untested](#what-remains-untested-without-a-real-hakeem-instance).

## Summary

`rpms-rpc`'s `RpmsRpc::CiaClient` — the client this project uses to speak the
XWB RPC Broker wire protocol — successfully authenticates and calls roughly
twenty distinct VistA GUI RPCs against a **YottaDB-backed** VEHU container.
This is direct, reproducible evidence that the CIA/XWB broker protocol as
implemented in `rpms-rpc` is compatible with a YottaDB M runtime, not just
Caché/IRIS. No YottaDB-specific wire-protocol incompatibility was observed.
The differences that do show up are below the RPC Broker layer: M
runtime/error-trap idioms and platform-specific broker deployment
(listener startup), not the packet format itself.

## What was run

- **Environment:** `docker-compose.vehu.yml` — WorldVistA's published VEHU
  image (`worldvista/vehu`), confirmed by its own boot log to run YottaDB
  (first boot performs "YottaDB journal recovery" before TaskMan/Rocto start;
  see `docs/research/docker-vista-setup.md`).
- **Client:** `RpmsRpc::CiaClient` (`rpms-rpc/lib/rpms_rpc/cia_client.rb`),
  which implements the `[XWB]1130` packet format, S-PACK/L-PACK parameter
  encoding, the `TCPConnect` handshake, and `#BYE#` disconnect, per
  `FOIA-RPMS/Packages/RPC Broker/Routines/XWBTCPM.m`.
- **Target:** `127.0.0.1:9430` (host port mapped to the VEHU container's XWB
  broker), context `OR CPRS GUI CHART`, synthetic credential
  `PROGRAMMER,ONE` / `PRO1234` / `PRO1234!!` (publicly documented VEHU
  fixture credentials, development-only).
- **Script:** `docs/research/vehu-shape-probe.rb`, producing
  `docs/research/vehu-shape-probe-report.md` (generated 2026-07-16T18:40:32,
  20 OK / 7 missing / 2 errors across ~29 RPC calls).
- **Receipts:** `receipts.edn`, entries timestamped 2026-07-16T17:01:34Z
  ("Container smoke test against 127.0.0.1:9430 authenticated successfully
  (DUZ 1)") and 2026-07-16T17:07:19Z / 23:42:20Z (successive shape-probe
  runs), confirming the run was live against the container, not a mock.

Acceptance-criterion evidence: this constitutes a successful `XUS SIGNON
SETUP`-equivalent authentication (`client.authenticate`, DUZ 1 returned) plus
many successful read RPCs (`ORWPT SELECT`, `ORQQAL LIST`, `ORQQVI VITALS`,
`ORQQCN LIST`, etc.) against a YottaDB listener.

## Wire-protocol level: no incompatibility found

The XWB broker protocol (`[XWB]1130` prefix, S-PACK/L-PACK length-prefixed
parameter encoding, EOT-terminated frames, `\x00\x00` SNDERR response prefix)
worked unmodified against the YottaDB-backed VEHU listener. `CiaClient` needed
no YottaDB-specific branch to connect, authenticate, set a broker context, or
invoke RPCs. This matches the expectation from the XWB Broker's own design:
the packet format is generated and parsed by the `XWBTCPM` M routine, which
is the same routine (modulo minor OS-integration differences noted below)
across GT.M/YottaDB and Caché/IRIS distributions of VistA
([Package RPC Broker — ViViaN](https://vivian.worldvista.org/dox/Package_RPC_Broker.html)).

## Known/expected XWB listener differences across GT.M/YottaDB vs Caché/IRIS

These are **documented in the broader VistA community literature**, not
independently re-derived here; they did not need to be exercised by our
client because they live below the client/socket boundary (broker listener
startup), but they are worth recording since they are exactly the kind of
"YottaDB-specific difference" this task was scoped to catalog:

- **Listener startup mechanism.** On Caché/IRIS, the RPC Broker listener is
  typically started as a Caché "Job"/superserver-managed process tied to the
  instance. On GT.M/YottaDB, the broker is conventionally started as an
  OS-level service (e.g. via `xinetd` on Linux) that execs
  `GTMLNX^XWBTCPM`, with the `mumps -r GTMLNX^XWBTCPM` invocation launched
  per-connection or via a listener process managed outside the M runtime
  ([InitializeVistA, Hardhats](https://www.hardhats.org/projects/New/InitializeVistA.html);
  [GT.M vs Cache, hardhats mailing list](https://groups.google.com/g/hardhats/c/d6Ki_on9Zrg)).
  This is an operational/deployment difference in how the socket is bound and
  handed to the M process, not a difference in the bytes exchanged once
  connected — consistent with what we observed (the client connects the same
  way regardless of backend).
- **TCPConnect hostname semantics.** Community notes describe the
  `TCPConnect` client-hostname field being populated differently depending on
  platform — a Caché instance name on Caché vs. the actual machine hostname
  on GT.M/YottaDB. `CiaClient#build_connect_message` sends `local_ip` and a
  fixed app name (`"rpms-rpc"`) rather than relying on any instance-name
  convention, which sidesteps this distinction; VEHU (YottaDB) accepted it
  without issue.
- **Verification utility.** GT.M/YottaDB-oriented documentation points to
  `DO ^XWBTCPMT` as the in-M diagnostic for confirming the broker is actually
  listening — a debugging aid specific to that platform's startup path,
  not something a wire client like `CiaClient` needs to invoke.

We found no primary-source claim, in the VA RPC Broker technical manual or
community documentation, that the *frame format* itself differs between
platforms; all cited differences are about how the listener process/socket
is stood up, which is orthogonal to what `CiaClient` implements.

## M-runtime / error-trap idioms observed in the probe

The live probe surfaced M-runtime-level detail that is directly attributable
to YottaDB, via error strings returned over the RPC channel when required
context variables were missing. From
`docs/research/vehu-shape-probe-report.md`:

```
ORQQPL LIST → exception →
  M  ERROR=LIST+10^ORQQPL, Undefined local variable: STATUS,150373850,-%YDB-E-LVUN...

ORQQPS LIST → exception →
  M  ERROR=LIST+3^ORQQPS, Undefined local variable: ORSTRTDT,150373850,-%YDB-E-LVU...
```

(Text is truncated at 80 characters by the probe report generator; the error
code visible before truncation is `%YDB-E-LVUNDEF`, YottaDB's "local variable
undefined" condition.)

Two things worth noting for anyone extending the broker client or mapping
layer:

- **`%YDB-` error-code prefix is a YottaDB-specific naming convention.**
  Caché/IRIS surfaces the equivalent runtime error as an `<UNDEFINED>`
  ObjectScript exception (or, in legacy M-error-code form, `%SYSTEM`-style
  text), not `%YDB-E-LVUNDEF`. Any code that tries to pattern-match on the
  *text* of an M runtime error (rather than just detecting "this was an
  error, not data") would need a YottaDB-specific branch. `CiaClient` does
  not attempt this — `call_rpc` treats any well-formed response as data and
  leaves interpretation to the caller (`vehu-shape-probe.rb` here does a
  narrow heuristic check for a leading `\x16` byte or a `"doesn't exist"`
  substring, both of which are RPC Broker-level markers, not M-runtime-error
  text, so it is not sensitive to the `%YDB-` vs Caché-style prefix
  difference).
- **The underlying M error-trap idiom that produced these strings is
  YottaDB's `$ETRAP`/`$ZTRAP` mechanism**, YottaDB's recommended current
  practice being `$ETRAP` for new code
  ([YottaDB Programmer's Guide, Error Processing](https://docs.yottadb.com/ProgrammersGuide/errproc.html)).
  Community sources note VistA M code is expected to use `$ETRAP`
  exclusively under GT.M/YottaDB, and that mixed `$ZTRAP`/`$ETRAP` use across
  a call stack is a known source of "intermittent" error-trap display
  problems on this platform lineage
  ([Bug #333538, OpenVista/GT.M Integration](https://bugs.launchpad.net/openvista-gtm-integration/+bug/333538)).
  These exceptions were raised inside VistA-native RPC routines
  (`ORQQPL`/`ORQQPS`) reacting to missing CPRS context variables the probe
  script did not set — not a broker-layer failure and not something
  `rpms-rpc` triggered by malformed wire framing. They are cataloged in
  `docker-vista-setup.md` as "current gaps on the stock VEHU image" and have
  follow-up bug cards (`lakeraven-vista-orqqpl-status-context.md`,
  `lakeraven-vista-orqqps-orstrtdt-context.md`).
- **No socket/device-handling anomaly was observed.** `CiaClient`'s framing
  (EOT-terminated reads via `read_until_eot_raw`, `\x00\x00` SNDERR prefix
  stripping) worked without adjustment against the YottaDB listener across
  ~29 RPC calls including large multi-line list responses (`ORWPT LIST ALL`,
  44 lines; `ORWU NEWPERS`, 44 lines), suggesting YottaDB's TCP device
  handling for the broker's socket I/O (governed by `$ZTRAP`/`EXCEPTION`
  device-error semantics per the
  [YottaDB I/O Processing guide](https://docs.yottadb.com/ProgrammersGuide/ioproc.html))
  did not surface any framing differences visible to a client that only
  reads to EOT and doesn't inspect socket-level M device status.

## What remains untested without a real Hakeem instance

This task's acceptance criteria were scoped to "a YottaDB VistA instance,"
and VEHU satisfies that. It does **not** satisfy the separate, still-open
goal in `lakeraven-vista-jordan-hakeem.md` / `lakeraven-vista-hakeem-rpc-research.md`
of validating against Jordan's actual Hakeem deployment. Explicitly untested:

- **Hakeem-specific RPC names, contexts, or option registrations.** VEHU is
  a stock WorldVistA/VA build; Hakeem may register different RPCs to
  different broker contexts, or omit/rename ones this probe exercised.
- **Hakeem's actual M runtime and version.** We know Hakeem targets
  YottaDB (per the epic's framing), but we have not confirmed its specific
  YottaDB version, patch level, or any Hakeem-side broker configuration
  (e.g. non-default listener port, TLS wrapping, custom `$ZTRAP` handling in
  Hakeem-authored routines) against this probe's assumptions.
- **Network/latency/production-scale conditions.** VEHU is a local Docker
  container on loopback; a real Hakeem instance would involve real network
  paths, and possibly a load balancer or VPN in front of the broker port,
  none of which this probe can characterize.
- **Non-read RPCs (writes).** The probe and this task are scoped to
  read-only RPCs; write-path behavior (order entry, signing, FileMan writes)
  under YottaDB was not exercised and is out of scope here.
- **Caché/IRIS side-by-side comparison.** We did not run the same probe
  against a live Caché- or IRIS-backed VistA instance in this task, so all
  "Caché/IRIS differs by doing X" statements above are sourced from public
  VistA-community documentation, not a controlled side-by-side run in this
  workspace. Treat those specific claims as secondary-sourced, not
  independently reproduced here.

Any of the above should be re-verified the moment a real Hakeem test
instance becomes available, per `lakeraven-vista-hakeem-rpc-research.md`.

## PHI safety note

All credentials, patient identifiers, and sample data referenced in this
document and in the underlying probe report are the publicly documented
WorldVistA VEHU synthetic fixtures (development-only credentials; synthetic
patient DFN `100022`). No real patient or facility data appears here or in
the linked probe report, which additionally redacts uppercase name-like runs
in its sample output.

## Test command / script reference

```bash
# Start the local YottaDB-backed VistA container:
docker compose -f docker-compose.vehu.yml up -d

# Re-run the live shape/compatibility probe (read-only, synthetic creds):
RBENV_VERSION=4.0.5 VISTA_RPC_ENV=development \
  bundle exec ruby docs/research/vehu-shape-probe.rb
```

Script: `docs/research/vehu-shape-probe.rb`
Report: `docs/research/vehu-shape-probe-report.md`

## References

- `docs/research/docker-vista-setup.md` — VEHU container setup, YottaDB
  journal-recovery boot detail, synthetic credentials.
- `docs/research/vehu-shape-probe-report.md` — the live RPC probe results
  cited above (20 OK / 7 missing / 2 errors).
- `rpms-rpc/lib/rpms_rpc/cia_client.rb` — `CiaClient` XWB protocol
  implementation this evidence is based on.
- `receipts.edn` (2026-07-16 entries) — receipts for the container smoke
  test and shape-probe runs.
- [Package RPC Broker — ViViaN, WorldVistA](https://vivian.worldvista.org/dox/Package_RPC_Broker.html)
- [InitializeVistA — Hardhats](https://www.hardhats.org/projects/New/InitializeVistA.html)
- ["GT.M vs Cache" — hardhats mailing list](https://groups.google.com/g/hardhats/c/d6Ki_on9Zrg)
- [YottaDB GT.M Compatibility](https://yottadb.com/use-cases/gt-m-compatibility/)
- [YottaDB Programmer's Guide — Error Processing](https://docs.yottadb.com/ProgrammersGuide/errproc.html)
- [YottaDB Programmer's Guide — I/O Processing](https://docs.yottadb.com/ProgrammersGuide/ioproc.html)
- [Bug #333538, OpenVista/GT.M Integration — "Error Trap display intermittent problems"](https://bugs.launchpad.net/openvista-gtm-integration/+bug/333538)
- `kanban/lakeraven-vista-jordan-hakeem.md`, `kanban/lakeraven-vista-hakeem-rpc-research.md`
  — follow-on scope this document explicitly does not cover.
