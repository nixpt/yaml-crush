#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-/workspace/bin/release/crush-run}"
CRUSH_PKG="${CRUSH_PKG:-/workspace/bin/release/crush-pkg}"

CAPS="$("$CRUSH_RUN" caps "$ROOT/src/yaml.crush")"
if echo "$CAPS" | grep -qE "needs these grants to run:"; then
    echo "FAIL: yaml.crush must require zero capabilities"
    exit 1
fi
echo "OK: yaml.crush requires zero capabilities"
"$CRUSH_RUN" run -L "$ROOT/src" --max-steps 50000000 "$ROOT/tests/test_yaml.crush" < /dev/null
(cd "$ROOT" && "$CRUSH_PKG" check)
