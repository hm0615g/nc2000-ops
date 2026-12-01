#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT=/home/hm/nc2000-ops
cd "$ROOT"
source "$ROOT/private/env"
: "${NC2000_LOG_SALT:?Missing local log salt}"
unset DISCORD_TOKEN PBS_NAME PBS_PASS PBS_MSG APPROVED_CHANNEL_ID
unset REPLY_TRIGGER_TEXT REPLY_MODE ROOM_ENTER_GREET_TEXT POST_MATCH_THANKS_TEXT HOST_TIMEOUT_SEC
unset NC2000_BOT_BIN NC2000_LOG_DIR NC2000_STATE_DIR PBS_TEAM_DIR
exec node "$ROOT/discord/pbs-discord-bot.js" --config "$ROOT/private/pbs-bot.config.json" --bot-bin "$ROOT/bin/nc2000-bot" --log-dir "$ROOT/logs"
