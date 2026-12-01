#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT=/home/hm/nc2000-ops
cd "$ROOT"
source "$ROOT/private/env"
: "${NC2000_LOG_SALT:?Missing local log salt}"
exec "$ROOT/bin/nc2000-bot" ps --server ws://127.0.0.1:8000/showdown/websocket --name puniu3mazi --team-dir "$ROOT/teams-nc2000" --no-validate-pool --team pool:random --accept any --games 0 --lobby lobby --log-dir "$ROOT/logs"
