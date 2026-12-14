#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_RUN="${CRUSH_RUN:-/workspace/bin/release/crush-run}"
CRUSH_PKG="${CRUSH_PKG:-/workspace/bin/release/crush-pkg}"
PROJECTS="$(cd "$ROOT/../.." && pwd)"

CAPS="$("$CRUSH_RUN" caps "$ROOT/src/yaml.crush")"
if echo "$CAPS" | grep -qE "needs these grants to run:"; then
    echo "FAIL: yaml.crush must require zero capabilities"
    exit 1
fi
echo "OK: yaml.crush requires zero capabilities"
"$CRUSH_RUN" run -L "$ROOT/src" --max-steps 50000000 "$ROOT/tests/test_yaml.crush" < /dev/null
if [ -d "$PROJECTS/squadron" ] && [ -d "$PROJECTS/crush-ast" ]; then
    "$CRUSH_RUN" run --fs --fs-root "$PROJECTS" --max-steps 50000000 -L "$ROOT/src" "$ROOT/tests/check_real.crush" < /dev/null
else
    echo "skip: real fleet YAML check (no $PROJECTS/squadron)"
fi
(cd "$ROOT" && "$CRUSH_PKG" check)
