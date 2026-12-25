#!/usr/bin/env bash
set -euo pipefail

: "${RUNTIME_DIR:?RUNTIME_DIR must point to the runtime scripts}"
: "${CAPTURE_URL:?CAPTURE_URL must be the exact preview URL}"
: "${CAPTURE_DIR:?CAPTURE_DIR must point to the evidence directory}"

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
export CAPTURE_STRICT=1
export CAPTURE_START_SELECTOR="${CAPTURE_START_SELECTOR:-#deploy}"

set +e
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e
exit "$status"
