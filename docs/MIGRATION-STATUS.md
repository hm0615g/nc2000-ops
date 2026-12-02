# Migration status

- Native release: bot-policy-v7, 4a54e99043e0ce98825f8bc3046a7065027cb973.
- Binary SHA256: f31976cdfe1d71e35a2cbf15a6da5cc4e18a2c7bb235b7d5fcce120ebcbfa0d7.
- Stage 1 operator test PASS: checksums, dynamic loader, GLIBC_2.34, policy-v7,
  castle-policy-v7, self-test ok, 15 v4 teams, 4096 preview iterations,
  78.6 ms, 52136 iterations/s, castle-free, total 404 ms.
- Known packaging notes: seven AppleDouble entries excluded; manifest raw scan
  omitted ld-linux-x86-64.so.2; actual ELF and loader verified.
- Duplicate team signature warnings observed; self-test passed.
- Stage 2: native pool length exactly 260 verified by index-boundary probe,
  byte-identical migration, private config, fixed log salt, offline adapter tests,
  and three launch scripts verified. No production connection made by stage 2.
- Old fork untouched. Log remote not configured by migration. No log push.
- Production cutover, live battles, full parity, log privacy review: PENDING.

## Post-cutover Git and live-test status

- Three native-based bots started successfully as reported by the operator.
- Castle live match completed: 2026-12-01T21-19-20-611Z-K-g1; 48 decisions.
  Forced-switch PositionSpec defect reported upstream; fix pending.
- Log repository: private nc2000-logs, main, initial verified push
  32850093e15a858ff2be08ed4a5524d6922df52b. Upstream invitation sent or granted;
  acceptance not independently verified.
- Ops repository: private nc2000-ops, main, initial verified push
  b7c937074aeb8472eec9256aee24ef5ebd5e2055.
- Both upstream reference documents remain local-only due to a matching
  pbsPass value; private config, salt, binary and legacy raw logs stay local.
- Discord role-mention fix requested upstream; operator confirmed delivery.
- PS live tests optional at operator request, not performed or certified.
  PS log-sharing prerequisite waived because the local PS is operator-only.
- Manual push-logs.sh installed; completed-match and known-secret checks
  tested offline. New anomaly text requires manual review. No cron setup.

## PS live-test and publication update

- PS completed four live matches: gati 3, mazi 1; 145 decision logs.
  Provenance matched all 149 PS records. All four zero-iteration decisions
  were forced switches with exactly one legal request input and matching
  forced/submitted choices. Native search and log publication verified.
- Log main verified at 0401b7115881d7ddf7d46f9d37885b6a6804f1d7.
- Both repositories approved for public visibility by the operator after
  the history audit reported no flags. Public visibility is an operator
  decision, not an upstream requirement. Runtime publication checks must
  require the approved public log repository. Verify actual visibility
  after the transition. No private config, salt, or raw legacy logs.

## Native release update

- New release: bot-policy-v7, engine 296ecf5f6b1460704a58079b46149e4c6e958152.
- Binary SHA256: b22a0feb68f39469966c68b2cc704b1a16a831b5a3962229ad6aa7d23df93c18.
- Operator preflight PASS: release checksums, ELF, GLIBC_2.34 on 2.36,
  policy-v7 / castle-policy-v7, self-test 4096 iterations at 50223/s,
  Castle preview 64 iterations, upstream Discord offline tests 4/4.
- PS startup probes PASS: adaptive 243000 / preview 720000; mazi pool 260.
- Includes upstream forced-switch active-slot fix and Castle observation,
  HTTP recovery, Discord process lifecycle, and Showdown TXT import fixes.
- Discord role-mention support is still absent from this release.
- Installed-file version, checksums, and self-test verified before commit.
- Production restart and live regression of this release: PENDING.
- Existing teams, secrets, logs, old fork, and local PS server preserved.
