#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime.}"

run_timed() {
  /usr/bin/time -p "$@"
}

run_timed mkdir -p "$CAPTURE_DIR"
# The runtime handles desktop/mobile viewports, waits for navigation/render readiness,
# captures both PNGs, closes its own browser, and maps transient browser failures to 75.
run_timed env CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" CAPTURE_STRICT=1 CAPTURE_READY_SELECTOR='#world' node "$RUNTIME_DIR/scripts/default-capture.mjs"
run_timed test -s "$CAPTURE_DIR/final-desktop.png"
run_timed test -s "$CAPTURE_DIR/final-mobile.png"
