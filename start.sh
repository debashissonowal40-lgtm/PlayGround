#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
DIST_DIR="$PROJECT_DIR/dist"

run_timed() {
  /usr/bin/time -p "$@"
}

if [[ ! "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
  echo "PORT must be a valid TCP port, got: $PORT" >&2
  exit 1
fi

# This project is dependency-free static HTML/CSS/JS; there is no package install step.
run_timed test -f "$PROJECT_DIR/public/index.html"
run_timed mkdir -p "$DIST_DIR"
run_timed cp -R "$PROJECT_DIR/public/." "$DIST_DIR/"

# Publish the built static directory for the preview controller.
metadata_dir="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
run_timed mkdir -p "$metadata_dir"
run_timed env PROJECT_DIR="$PROJECT_DIR" DIST_DIR="$DIST_DIR" METADATA_DIR="$metadata_dir" node -e 'const fs=require("node:fs");const path=require("node:path");const file=path.join(process.env.METADATA_DIR,"deployment-output.json");fs.writeFileSync(file,JSON.stringify({project:process.env.PROJECT_DIR,directory:process.env.DIST_DIR},null,2)+"\n");'

# Keep the server attached to this process so the controller can supervise it.
run_timed python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
