#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
CONTEXT="$PWD/build/stage04_context/stage04_synthesis"
choose_yosys "$CONTEXT"
(cd "$CONTEXT" && "${YOSYS[@]}" -Q -T -s scripts/elaborate.ys) > logs/elaborate.log 2>&1
test -s netlist/elaborated.il
grep -Fx 'Found and reported 0 problems.' logs/elaborate.log
echo "PASS: SoC elaboration completed."
