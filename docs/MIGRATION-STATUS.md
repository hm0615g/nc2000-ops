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
