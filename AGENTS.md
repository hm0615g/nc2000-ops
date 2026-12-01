# NC2000 operator guide

Root: /home/hm/nc2000-ops
Upstream: puniu3/nc2000-engine
Read docs/OPERATOR-MIGRATION-HANDOFF.md, docs/BOT-BINARY-BOUNDARY.md,
and docs/MIGRATION-STATUS.md before changes.

- Upstream owns native PS/Castle code, policy, assets, builds and adapter source.
- Do not merge, rebuild Rust/WASM, or depend on the old fork or PS_ROOT.
- Keep old environment intact; the local PS server remains under poke_gsc/pokemon-showdown.
- Run start-gati.sh, start-mazi.sh, start-discord.sh in separate terminals.
- Keep adaptive blind search, no fixed iterations or seed; gati uses embedded v4,
  mazi uses teams-nc2000, Discord uses upstream tier defaults and Room K.
- Verify release hashes, version, ELF compatibility, and self-test before upgrades.
- Do not start a second bot with the same PS account or Discord token.
- Keep private/ outside git, mode 700; secrets mode 600. Never print tokens,
  passwords, salt, raw config, or command lines that could contain secrets.
- Do not run a real-credential Discord dry-run challenge: adapter can log argv.
- No unauthorized backups or overwrites. Use private temporary files within
  this root or /tmp, with cleanup. No old pbs-work restriction here.
- Only logs/ is a dedicated git repository. Verify log sanitization and the
  explicitly approved remote before any push. Never mix legacy raw logs.
- Give one complete ASCII-only copy-paste block per operation, runnable from
  any directory. Check shell and embedded-language syntax, no nested fences.
- Record actual tests, failures, deployment and live-match status in docs/MIGRATION-STATUS.md.
- Do not mark untested behavior as certified; report upstream bugs upstream.
