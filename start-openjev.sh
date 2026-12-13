#!/usr/bin/env bash
# Own launcher glue: start an upstream OpenJev checkout locally (CPU, localhost).
# Usage: OPENJEV_DIR=/path/to/openjev ./start-openjev.sh
set -u
OJ_DIR="${OPENJEV_DIR:-$HOME/openjev}"
PORT="${OPENJEV_PORT:-8080}"
LOG="${OPENJEV_LOG:-$HOME/.local/state/openjev.log}"
mkdir -p "$(dirname "$LOG")"
# httpx crashes on bracketed IPv6 entries in no_proxy; normalise to bare form.
for _var in no_proxy NO_PROXY; do
  _clean="$(python3 - "$_var" <<'EOF'
import os, re, sys
out=[]
for e in os.environ.get(sys.argv[1],"").split(","):
    e=e.strip()
    if not e: continue
    m=re.fullmatch(r"\[([0-9a-fA-F:]+)\]", e)
    out.append(m.group(1) if m else e)
print(",".join(out))
EOF
)"
  export "$_var=$_clean"
done
if curl -sf "http://127.0.0.1:${PORT}/v1/models" >/dev/null 2>&1; then
  echo "openjev: already running on 127.0.0.1:${PORT}"; exit 0
fi
[ -x "$OJ_DIR/.venv/bin/python" ] || { echo "openjev: venv missing at $OJ_DIR/.venv" >&2; exit 1; }
cd "$OJ_DIR"
export HF_HUB_DISABLE_XET="${HF_HUB_DISABLE_XET:-1}"
OPENJEV_BACKEND="${OPENJEV_BACKEND:-verdict}" OPENJEV_DEVICE="${OPENJEV_DEVICE:-cpu}" \
OPENJEV_HOST=127.0.0.1 OPENJEV_PORT="$PORT" OPENJEV_LOG_LEVEL=warning \
  nohup "$OJ_DIR/.venv/bin/python" -m openjev >>"$LOG" 2>&1 &
echo "openjev: starting (pid $!), logging to $LOG"
for i in $(seq 1 60); do
  curl -sf "http://127.0.0.1:${PORT}/v1/models" >/dev/null 2>&1 && { echo "openjev: up on 127.0.0.1:${PORT}"; exit 0; }
  sleep 10
done
echo "openjev: did not answer within 10 min, check $LOG" >&2; exit 1
