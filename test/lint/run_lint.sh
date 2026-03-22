#!/bin/bash
# Verilator --Wall lint for generated RTL modules
set -euo pipefail
RTL_DIR="$(cd "$(dirname "$0")/../../rtl/gen" && pwd)"

PASS=0; FAIL=0; SKIP=0
FAILED=""

for vfile in "$RTL_DIR"/*.v; do
    module=$(basename "$vfile" .v)
    # Skip Sim variants and external IP
    case "$module" in
        *Sim|litedram*|liteeth*|HandshakeSync) SKIP=$((SKIP+1)); continue ;;
    esac

    echo -n "Lint $module ... "
    if verilator --lint-only -Wall \
        -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CASEINCOMPLETE \
        -Wno-UNUSEDSIGNAL -Wno-UNDRIVEN -Wno-UNUSEDPARAM \
        "$vfile" 2>/dev/null; then
        echo "OK"
        PASS=$((PASS+1))
    else
        echo "FAIL"
        FAILED="$FAILED $module"
        FAIL=$((FAIL+1))
    fi
done

echo ""
echo "=== Lint Summary ==="
echo "PASS=$PASS FAIL=$FAIL SKIP=$SKIP"
[ -n "$FAILED" ] && echo "Failed:$FAILED"
exit $FAIL
