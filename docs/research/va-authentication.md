# VA VistA Authentication: XUS SIGNON, Cipher, Security Keys

Research notebook for roadmap task 2.6 / kanban `lakeraven-vista-va-authentication`.
Documents how `rpms-rpc` implements the XWB/CIA broker's signon sequence
(`XUS SIGNON SETUP` → `XUS AV CODE`), the `$$ENCRYP^XUSRB1` cipher used to
protect access/verify codes on the wire, the security-key and option-context
requirements for the mapped CPRS RPC surface, the strict-by-default credential
guard, and the live verification already performed against a local WorldVistA
VEHU container.

Only synthetic, publicly-documented VEHU test credentials appear below
(`PROGRAMMER,ONE` / access `PRO1234` / verify `PRO1234!!`, DUZ 1). No real
patient, provider, or production credential data is referenced anywhere in
this document, per the workspace PHI safety rules in `AGENTS.md`.

## 1. Scope and sources read

- `rpms-rpc/lib/rpms_rpc/client.rb` — base broker client: connection
  lifecycle, `authenticate`, `create_context`, `resolve_credentials`,
  `xwb_encrypt`.
- `rpms-rpc/lib/rpms_rpc/cia_client.rb` — XWB wire protocol subclass
  (`[XWB]1130` packet framing) used against RPMS and stock VistA (VEHU)
  alike, since the XWB broker protocol is shared.
- `rpms-rpc/lib/rpms_rpc/api/authentication.rb` — symbolic
  `RpmsRpc::Authentication` API wrapping the `av_code` / `signon_setup` /
  `user_info` / `user_has_key` / `user_keys` / `cvc_verify` RPC mappings.
- `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb` (AUTHENTICATION (XUS*)
  section, lines ~505–775) — the `DataMapper` response-shape definitions
  for `XUS GET USER INFO`, `XUS SIGNON SETUP`, `XUS AV CODE`, `XUS CVC`,
  `ORWU HASKEY`, `ORWU USERKEYS`.
- `rpms-rpc/lib/rpms_rpc/security_keys.rb` / `vista-rpc/lib/vista_rpc/security_keys.rb`
  — the `SecurityKeys::REGISTRY` symbol↔RPMS-key-string table, including
  `cprs_gui_chart: "OR CPRS GUI CHART"`.
- `rpms-rpc/lib/rpms_rpc/server_capabilities/stock_vista.rb` — capability
  probes gating optional auth-adjacent surface (`user_security_keys_list`
  via `ORWU USERKEYS`, `xu_key_admin` via `XU KEY LIST`).
- `rpms-rpc/test/rpms_rpc/credential_strict_test.rb` — behavioral spec for
  the strict-by-default credential guard.
- `rpms-rpc/docs/rpcs.md` — the ADR 0002 verified-routine audit trail for
  `XUS SIGNON SETUP`, `XUS AV CODE`, `XWB CREATE CONTEXT`.
- `rpms-rpc/docs/adr/0002-verified-routine-policy.md` — the M-source
  verification policy this document follows.
- `docs/research/docker-vista-setup.md` and `receipts.edn` — the local
  WorldVistA VEHU environment and the live-login evidence recorded there.

## 2. The XUS SIGNON SETUP / XUS AV CODE flow

### 2.1 Sequence as implemented

`RpmsRpc::Client#authenticate` (`rpms-rpc/lib/rpms_rpc/client.rb:139-165`)
implements the two-RPC signon handshake used by every CIA/XWB-protocol
VistA and RPMS instance:

1. **`XUS SIGNON SETUP`** — a no-argument RPC, called via
   `Client#signon_setup` (`client.rb:131-135`) and, at the symbolic-API
   layer, memoized once per session by
   `RpmsRpc::Authentication#signon_setup`
   (`rpms-rpc/lib/rpms_rpc/api/authentication.rb:96-98`, backed by the
   `DataMapper.define(:signon_setup)` mapping in
   `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb:740-744`). It must be
   called before `XUS AV CODE` will be honored by the broker; it returns
   the broker's signon/environment data (a scalar "OK"/status line in the
   mapping, an array of environment lines at the raw-RPC level per
   `rpms-rpc/docs/rpcs.md:16`).
   - **M source:** `XUS^XUSRB` (FOIA-RPMS `XUSRB.m`), per
     `rpms-rpc/docs/rpcs.md:16,52` (ADR 0002 citation).
2. **`XUS AV CODE`** — takes one parameter: the access code and verify
   code joined with `;` (`"AC;VC"`), **encrypted** through the same cipher
   used for option-context creation (see §3). `Client#authenticate`
   builds this at `client.rb:148`:
   `av_encrypted = xwb_encrypt("#{ac};#{vc}")` then
   `call_rpc_raw("XUS AV CODE", av_encrypted)`. The symbolic API builds
   the same `"AC;VC"` shape at
   `rpms_rpc/api/authentication.rb:29-38` (`normalize_code` upcases and
   strips both codes before joining) and dispatches it through
   `DataMapper.av_code.fetch_lines`, backed by
   `DataMapper.define(:av_code)` in `stock_vista.rb:753-761`.
   - **M source:** `AVCODE^XUSRB` (FOIA-RPMS `XUSRB.m`), per
     `rpms-rpc/docs/rpcs.md:17,52` (ADR 0002 citation).

Response shape (line-based, not caret-delimited — both the raw-client
path and the `av_code` mapping agree):

| Line | Meaning | Raw-client field (`client.rb:151-164`) | Mapping field (`stock_vista.rb:753-761`) |
|---|---|---|---|
| 0 | DUZ, or `"0"` on failure | `duz_str` | `duz` (`:integer`) |
| 1 | error code | — (not read raw) | `error_code` (`:integer`) |
| 2 | verify-code-change flag | — | `verify_needs_change` (`:integer`) |
| 3 | message / greeting | `err_msg` on failure | `message` |
| 5 | user class (auth-class code) | — | `user_class` (`:integer`) |

`RpmsRpc::Authentication#parse_auth_response`
(`authentication.rb:100-119`) turns this into
`{ success:, duz:, error:, error_code:, verify_needs_change: }`, mapping
numeric error codes to messages via the `ERROR_MESSAGES` table
(`authentication.rb:12-21`): `1` invalid access/verify, `2` logins
inhibited, `3` account locked, `4` authentication failure, `5` other
error, `7` IP address locked (three-strike), `12` verify code expired —
must be changed. On success it also calls `XUS GET USER INFO` (see §2.2)
to attach `name`, and classifies `user_class` into a coarse
`user_type` (`3` → provider, `4` → nurse, `5` → clerk;
`authentication.rb:23-27`).

The raw-client path (`client.rb:139-165`) is deliberately terser: it only
inspects line 0 (DUZ) and, on failure, line 3 (message), and raises
`AuthenticationError` (sanitized via `RpmsRpc.sanitize_error`) rather than
returning a structured error hash. Both paths agree that `"0"` or a blank
line 0 means authentication failed.

### 2.2 XUS GET USER INFO

Called post-signon (no parameters — it returns the *authenticated
session's* user, not an arbitrary DUZ's) to fetch the user's name and
site. Mapped by `DataMapper.define(:user_info)`
(`stock_vista.rb:521-529`) as line-based, not caret-delimited:

```
[0] DUZ                                       (integer)
[1] NAME (FAMILY,GIVEN)
[2] display_name
[3] current_site (IEN^NAME^ABBR)
[4]-[6] reserved
[7] user_class_ien (pointer into file #8932.1 — NOT the auth-class
    code XUS AV CODE line 5 returns; the mapping comment at
    stock_vista.rb:517-520 explicitly warns these two "user class"
    values are different fields from different RPCs)
```

`RpmsRpc::Authentication#user_info(duz)` (`authentication.rb:40-50`)
validates the passed `duz` only as an API guard (it is not sent to the
broker) and rejects the response if the fetched session DUZ doesn't match
the caller's expectation — cheap defense against a stale/mismatched
session cache.

- **M source:** RPC name `XUS GET USER INFO`; not yet given a row in
  `rpms-rpc/docs/rpcs.md`'s Authentication table (only `XUS SIGNON SETUP`,
  `XUS AV CODE`, `XWB CREATE CONTEXT` have rows there as of this writing —
  see §6 "Open / uncertain" below).

## 3. The cipher step (`$$ENCRYP^XUSRB1`)

Both the access/verify pair sent to `XUS AV CODE` and the option name sent
to `XWB CREATE CONTEXT` (see §4) must be encrypted with VistA's classic
Kernel broker cipher before transmission. `Client#xwb_encrypt`
(`client.rb:263-277`) implements this:

- A 20-row substitution table, `CIPHER_TABLE` (`client.rb:41-62`), each
  row a distinct printable-ASCII permutation, sourced from "the
  traditional VistA/Kernel cipher table (from XUSRB1.m)"
  (comment at `client.rb:40`).
- Two distinct random row indices `ra` (0..19) and `rb` (1..19, `rb != ra`)
  are chosen per call (`client.rb:265-267`).
- The wire format is: `chr(ra+32)` + ciphertext + `chr(rb+32)` — i.e. the
  two row indices are embedded (offset by 32, keeping them in printable
  ASCII) as a one-byte prefix and suffix around the transformed text
  (`client.rb:270,275`).
- Each plaintext character is looked up by *position* in row A
  (`row_a.index(ch)`) and the character at that same position in row B is
  substituted; characters absent from row A pass through unchanged
  (`client.rb:271-274`).
- This is a **symmetric, position-substitution cipher**, not real
  cryptography — it obscures the access/verify pair from casual packet
  inspection on the legacy XWB wire protocol, matching the historical
  VistA broker's own weak-obfuscation design; it is not a substitute for
  transport-layer security (TLS/VPN) in any production deployment.

- **M source:** `$$ENCRYP^XUSRB1` (FOIA-RPMS `XUSRB1.m`), cited at
  `client.rb:263` and `rpms-rpc/docs/rpcs.md:25,52` (ADR 0002 citation).
  `rpms-rpc/docs/rpcs.md` credits both `XUS AV CODE`'s access/verify
  encryption and `XWB CREATE CONTEXT`'s option-name encryption to this
  same cipher routine (`docs/rpcs.md:24-27`).

Every value passed through `xwb_encrypt` in this codebase is either a
synthetic test access/verify pair or (in production) an operator-supplied
credential resolved by `resolve_credentials` — never a hardcoded secret.

## 4. Option context: `OR CPRS GUI CHART` and security keys

### 4.1 Why a context is required

Per `Client#create_context` (`client.rb:181-199`), most RPCs will not
respond correctly (or at all) until the broker session has an active
**option context** — VistA's RPC-registration and menu-security boundary.
`create_context` requires `authenticated?` to be true (raises
`AuthenticationError` otherwise), encrypts the option name with the same
`xwb_encrypt` cipher (§3), and calls `XWB CREATE CONTEXT`. A reply other
than the literal string `"1"` is treated as failure and raises `RpcError`
with the (sanitized) broker reply.

- **Default option:** `"OR CPRS GUI CHART"` (`client.rb:182`) — this is
  the CPRS GUI's own registered option, and it is what the mapped RPC
  surface in `vista-rpc`'s `stock_vista.rb` mappings (patient
  demographics, allergies, vitals, consults, lab, reports, etc.) is
  registered under. `rpms-rpc/lib/rpms_rpc/security_keys.rb:27` /
  `vista-rpc/lib/vista_rpc/security_keys.rb:27` register the symbol
  `cprs_gui_chart` for the same string in `SecurityKeys::REGISTRY`, so
  application code can check/report on this option via the same registry
  used for clinical security keys rather than a hardcoded string.
- **M source:** `CREATE^XWBSEC` (FOIA-RPMS, per
  `rpms-rpc/docs/rpcs.md:18,26-27` — the XWBSEC option-security routine).
- **Context is scoped, not permanent:** creating a new context
  invalidates any cached RPC-capability probe results
  (`client.rb:195-198`, `@capability_cache = nil`) — RPC registration is
  option-scoped, so a capability answer collected under one context (e.g.
  a prior `OR CPRS GUI CHART` session) cannot be assumed to hold once a
  different context is created. `ServerCapabilities.probe` results are
  cached per `Client#supports?` (`client.rb:174-179`) exactly to avoid
  repeated round-trips, and this cache is invalidated on both
  reconnect (`open_socket`, `client.rb:337`) and re-context
  (`create_context`, `client.rb:197`).

### 4.2 Security keys vs. option context

Two related but distinct authorization mechanisms appear in this code:

1. **Option context** (`XWB CREATE CONTEXT` / `OR CPRS GUI CHART`) — gates
   *which RPCs the broker will accept at all* for the session.
2. **Security keys** (VistA's KEY file #19.1, held per-user) — gate
   *specific business actions* once the RPC is reachable; e.g.
   `has_security_key?(duz, key_name)` (`authentication.rb:52-56`) calls
   `ORWU HASKEY` (mapped `DataMapper.define(:user_has_key)`,
   `stock_vista.rb:729-733`, a boolean scalar) to check a single named
   key, and `user_security_keys(duz)` (`authentication.rb:58-63`) calls
   `ORWU USERKEYS` (mapped `DataMapper.define(:user_keys)`,
   `stock_vista.rb:771-775`, multi-line — one key name per line) to list
   all keys held.
   - `user_security_keys` is gated behind
     `RpmsRpc.client.supports?(:user_security_keys_list)`
     (`authentication.rb:60`) because `ORWU USERKEYS` was found absent on
     a staging dump (`rpms-rpc/lib/rpms_rpc/server_capabilities/stock_vista.rb:8-14`,
     comment dated 2026-06-07); callers must gate via `supports?` and fall
     back to per-key `ORWU HASKEY` probes when the bulk-list RPC isn't
     registered.
   - The `SecurityKeys::REGISTRY` table
     (`rpms-rpc/lib/rpms_rpc/security_keys.rb:5-28`) enumerates the
     domain-specific keys this codebase's callers care about beyond CPRS
     itself: PRC/CHS supervisory keys, clinical keys (consult manager,
     eligibility verify, scheduling admin), 42 CFR Part 2 behavioral
     health keys, dental keys, and the CPRS GUI chart option key itself.
     These are IHS/RPMS-domain key names (e.g. `PRCFA SUPERVISOR`,
     `BGOZ CHS APPROVE`) layered on top of the shared VA-origin CPRS
     `OR CPRS GUI CHART` option — RPMS extends the VA's CPRS/Kernel
     security model rather than replacing it.

## 5. VA access/verify conventions vs RPMS, and the strict-credential guard

### 5.1 Access/verify code format

Both VA VistA and IHS RPMS use the same Kernel-derived access/verify code
pair concept (this is a shared Kernel/CPRS lineage, not a VA-specific vs.
RPMS-specific protocol difference at the wire level): a short
alphanumeric **access code** and a longer, complexity-checked **verify
code**, joined with `;` and passed through `xwb_encrypt` to `XUS AV CODE`
(§2.1, §3). `RpmsRpc::Authentication#normalize_code`
(`authentication.rb:140-142`) upcases and strips both codes before
building the `"AC;VC"` payload — this codebase does not attempt to
validate code length/composition client-side (e.g. VA-documented rules
about verify code minimum length or character-class requirements); the
codebase defers entirely to the broker's own `AVCODE^XUSRB` acceptance
logic and the ADR-cited `ERROR_MESSAGES` table for rejecting bad input
(§2.1). Verify-code-expiry (error code `12`,
"Verify code expired — must be changed") is surfaced but changing it is a
separate RPC, `XUS CVC`, exercised by
`RpmsRpc::Authentication#change_verify_code`
(`authentication.rb:65-88`), mapped by `DataMapper.define(:cvc_verify)`
(`stock_vista.rb:764-768`) reading a single `result_code` line; a value of
literal `"0"` means success (`authentication.rb:82-87` — a comment there
notes a prior bug where `nil.to_i == 0` masked timeouts as success; the
code now requires an explicit present `"0"` string, not just falsy-to-int).

- **M source:** `XUS CVC` — RPC name only; no FOIA-RPMS routine/tag row
  exists yet in `rpms-rpc/docs/rpcs.md`'s Authentication table (see §6).

### 5.2 Strict-by-default credential rule (no dev creds in production)

`Client#resolve_credentials` (`client.rb:216-247`) is the single place
access/verify codes are resolved before any `authenticate` call, and it
enforces a **strict-by-default** policy:

1. Explicit method arguments win, then `ENV["RPMS_ACCESS_CODE"]` /
   `ENV["RPMS_VERIFY_CODE"]`.
2. `development_environment?` (`client.rb:249-255`) checks, in order:
   `Rails.env.development?` if Rails is loaded and `Rails.env` is set;
   otherwise `ENV["VISTA_RPC_ENV"] == "development"`. **Anything else
   (including unset) is treated as production** — this is the
   strict-by-default behavior confirmed by
   `credential_strict_test.rb:143-149`
   (`test_unset_environment_defaults_to_strict_production`) and
   `credential_strict_test.rb:193-202`
   (`test_rails_env_nil_falls_back_to_vista_rpc_env_check`).
3. **Only in a confirmed development environment** does the code fall
   through to `DEV_DEFAULT_ACCESS = "PROV123"` /
   `DEV_DEFAULT_VERIFY = "PROV123!!"` (`client.rb:203-204,220-224`) when a
   value is still unset.
4. **Outside development**, `resolve_credentials` raises
   `Client::CredentialError` (a subclass of `AuthenticationError`,
   `client.rb:31`) in three cases, each covered by a test:
   - Either code is blank/unset
     (`credential_strict_test.rb:48-56,91-108`).
   - Either code **equals its literal dev-default value**, even if the
     other is a real credential — "a half-copied config (one real value,
     one PROV123 placeholder) is just as broken as the all-defaults case"
     (`client.rb:236-238`, tested at
     `credential_strict_test.rb:58-78,110-119`).
   - This check applies identically whether the dev-default values arrive
     via explicit method arguments or via ENV
     (`credential_strict_test.rb:110-119`,
     `test_production_env_raises_when_explicit_args_are_dev_defaults`) —
     there is no bypass path.
5. Real, non-default credentials (explicit or via ENV) are always
   accepted in any environment
   (`credential_strict_test.rb:121-139`).

This directly satisfies the kanban acceptance criterion "no dev
credentials in production": a misconfigured or unconfigured production
deploy cannot silently authenticate to a live broker as the `PROV123`
debug account — it hard-fails with a distinguishable `CredentialError`
instead.

## 6. Live verification evidence

- **Environment:** local WorldVistA VEHU container, XWB broker on
  `127.0.0.1:9430`, brought up via `docker-compose.vehu.yml` per
  `docs/research/docker-vista-setup.md`. The XWB wire protocol is
  identical between VA VistA (VEHU) and IHS RPMS, so `RpmsRpc::CiaClient`
  — written against the RPMS broker — connects to VEHU without
  modification (`docker-vista-setup.md`, "Verify connectivity with
  `rpms-rpc`" section).
- **Synthetic credentials used:** `PROGRAMMER,ONE`, access `PRO1234`,
  verify `PRO1234!!` — a publicly documented VEHU stock-image account,
  explicitly labeled "development-only credentials. Do not use them
  outside local test containers." in `docker-vista-setup.md`.
- **Result:** authentication succeeded with **DUZ = 1**. Recorded in
  `receipts.edn`:
  - `2026-07-15T21:11:07.614Z` (line 6): "VEHU container boots and
    RpmsRpc::CiaClient authenticates via XUS SIGNON (DUZ=1)."
  - `2026-07-16T17:01:34.211Z` (line 15): "Container smoke test against
    127.0.0.1:9430 authenticated successfully (DUZ 1) using VEHU
    synthetic credentials," alongside a full hermetic-test run (vista-rpc
    122, rpms-rpc 1001, lakeraven-ehr 2746, all 0 failures).
  - Later same-day receipts (lines 16, 19, 20, 26, 27) record follow-on
    RPC-shape probing against the same authenticated session (patient
    DFN `100022`) for demographics, allergies, vitals, consults, labs,
    and reports under the `OR CPRS GUI CHART` context — i.e. the
    authenticate → create_context → domain-RPC sequence this document
    describes was exercised end-to-end, not just the signon step in
    isolation.
- **Non-goal / caveat:** the login evidence above is a manual/scripted
  smoke test, not a repeatable hermetic test in the `rpms-rpc`/`vista-rpc`
  test suites (those exercise the same code paths against fixtures and
  mocks, not a live broker) — `receipts.edn` line 15 notes explicitly:
  "Existing test suites are hermetic; live container validation is done
  via direct RPC smoke tests. Full integration test suite against
  docker-vista is not yet implemented." Treat the DUZ=1 login as a
  point-in-time verification of the flow documented in §2–§4 against a
  real (if synthetic-data) VistA instance, not as ongoing CI coverage.

## 7. Known vs. uncertain (research-notebook boundary)

**Known / verified against source in this repo:**

- The two-RPC signon sequence, its parameter shapes, and its response
  parsing (§2).
- The cipher algorithm and its use for both `XUS AV CODE` and
  `XWB CREATE CONTEXT` (§3), matching the `rpms-rpc/docs/rpcs.md` ADR
  0002 audit trail.
- The `OR CPRS GUI CHART` option-context requirement and its
  cache-invalidation behavior (§4.1).
- The strict-by-default credential guard and its full test coverage (§5.2).
- The live VEHU login evidence and its receipt timestamps (§6).

**Uncertain / not independently verified here:**

- **M-source routine/tag citations for `XUS GET USER INFO`, `ORWU HASKEY`,
  `ORWU USERKEYS`, and `XUS CVC`** are *not* yet present as rows in
  `rpms-rpc/docs/rpcs.md`'s Authentication table (only `XUS SIGNON SETUP`
  → `XUS^XUSRB`, `XUS AV CODE` → `AVCODE^XUSRB`, and
  `XWB CREATE CONTEXT` → `CREATE^XWBSEC` have routine/tag rows there as of
  2026-07-16). This document cites the RPC *names* for those four calls
  from the code and comments, per ADR 0002's ADR-citation and
  M-source-verification requirements, but does not independently confirm
  their FOIA-RPMS routine/tag against source — that confirmation and the
  corresponding `docs/rpcs.md` rows are outstanding work, not something
  this documentation task performed. Flagging this gap rather than
  inventing routine names, consistent with ADR 0002's "PRs that cannot
  verify against M source must be marked `@unverified`" rule.
- **VA-specific vs. RPMS-specific access/verify *format* rules** (e.g.
  VA's own minimum verify-code length/complexity policy documents) were
  not sourced from an external VA reference in this pass — the codebase
  treats format validation as the broker's responsibility (§5.1) and no
  VA-published format spec was consulted. If a future task needs to
  enforce format client-side, that would need a cited external VA/Kernel
  source, not just this codebase's current behavior.
- The precise wire behavior of `xwb_encrypt` was **not** independently
  cross-checked byte-for-byte against a live capture of
  `$$ENCRYP^XUSRB1`'s M output in this pass; the Ruby implementation's
  comment attributes it to that routine and the algorithm (table lookup,
  two random row indices, 32-offset framing) is internally consistent
  with a classic VistA broker cipher, but this document did not fetch or
  read `XUSRB1.m` M source directly — it is transcribed from the existing
  Ruby comment and `docs/rpcs.md` citation, not re-derived here.

## 8. References

- `rpms-rpc/lib/rpms_rpc/client.rb`
- `rpms-rpc/lib/rpms_rpc/cia_client.rb`
- `rpms-rpc/lib/rpms_rpc/api/authentication.rb`
- `rpms-rpc/lib/rpms_rpc/security_keys.rb`
- `rpms-rpc/lib/rpms_rpc/server_capabilities/stock_vista.rb`
- `rpms-rpc/test/rpms_rpc/credential_strict_test.rb`
- `rpms-rpc/docs/rpcs.md`
- `rpms-rpc/docs/adr/0002-verified-routine-policy.md`
- `vista-rpc/lib/vista_rpc/mappings/stock_vista.rb`
- `vista-rpc/lib/vista_rpc/data_mapper.rb`
- `vista-rpc/lib/vista_rpc/security_keys.rb`
- `docs/research/docker-vista-setup.md`
- `receipts.edn` (2026-07-15/2026-07-16 entries)
- CIVITAS FOIA-RPMS: https://github.com/CivicActions/FOIA-RPMS
- WorldVistA/docker-vista: https://github.com/WorldVistA/docker-vista
- WorldVistA VEHU image: https://hub.docker.com/r/worldvista/vehu
