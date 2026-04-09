#!/bin/zsh
# Launch app and capture stdout/stderr and unified log output in one run.

set -euo pipefail

APP_NAME="YourApp"
APP_BIN_NAME="YourApp"  # matches the actual process name
LOG_DIR="${LOG_DIR:-$HOME/Desktop/${APP_NAME}-logs}"
TS="$(date +%Y%m%d-%H%M%S)"

# Args: [path-to-app] [-- app args...]
APP_PATH="dist/${APP_NAME}.app"
if [[ $# -gt 0 && "$1" != "--" ]]; then
  APP_PATH="$1"
  shift
fi
if [[ $# -gt 0 && "$1" == "--" ]]; then
  shift
fi
APP_ARGS=("$@")

# Resolve to absolute app path and binary
APP_PATH="$(cd "$(dirname "$APP_PATH")" && pwd)/$(basename "$APP_PATH")"
APP_BIN="$APP_PATH/Contents/MacOS/$APP_BIN_NAME"

STDOUT_LOG="$LOG_DIR/app-stdout-$TS.log"
SYSLOG_LOG="$LOG_DIR/system-$TS.log"

mkdir -p "$LOG_DIR"

echo "App:        $APP_BIN"
echo "App args:   ${APP_ARGS[*]:-<none>}"
echo "Stdout log: $STDOUT_LOG"
echo "System log: $SYSLOG_LOG"
echo

if [[ ! -x "$APP_BIN" ]]; then
  echo "Error: binary not found or not executable at $APP_BIN" >&2
  exit 1
fi

# Start unified log stream for this process name
/usr/bin/log stream --predicate "process == \"$APP_BIN_NAME\"" --style compact --info --debug > "$SYSLOG_LOG" &
LOG_PID=$!

cleanup() {
  kill "$LOG_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# Run the app, capturing stdout/stderr
"$APP_BIN" "${APP_ARGS[@]}" >"$STDOUT_LOG" 2>&1

echo
echo "Run complete. Logs saved to:"
echo "  $STDOUT_LOG"
echo "  $SYSLOG_LOG"
