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
- Two separate public Git repositories, both main: nc2000-ops for operator
  code and nc2000-logs for native logs. The logs/ repository is independent.
- Verify the configured origin for each repository before pushing. The log
  publisher compares origin with its approved local Git setting and requires
  public visibility. All published content is world-readable, including history.
- Do not use git add -A or git add . in either repository. Stage only approved
  files. Never track logs/ as an ops submodule or gitlink. Keep private/, bin/,
  teams-nc2000/, node_modules/, upstream reference docs, and legacy raw logs
  out of the ops repository. Never push credentials or raw player names.
- Use /home/hm/nc2000-ops/push-logs.sh for manual native log collection.
  Completed Castle and PS matches are eligible. Keep opponent-db.json local.
  Review new anomaly text for private data before using
  push-logs.sh --include-reviewed-anomalies. No scheduled push by default.
- Preserve the distributed Discord adapter without local patches; request
  upstream fixes and verify adapter checksums on updates. PS live matches
  remain optional; the operator waived them as a log-sharing prerequisite.
- Give one complete ASCII-only copy-paste block per operation, runnable from
  any directory. Check shell and embedded-language syntax, no nested fences.
- Record actual tests, failures, deployment and live-match status in docs/MIGRATION-STATUS.md.
- Do not mark untested behavior as certified; report upstream bugs upstream.
