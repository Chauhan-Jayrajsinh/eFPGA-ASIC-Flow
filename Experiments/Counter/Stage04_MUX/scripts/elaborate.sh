#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
yosys -Q -T -l logs/elaborate.log scripts/elaborate.ys
test -s netlist/elaborated.il
need_message logs/elaborate.log 'Found and reported 0 problems.'
echo 'PASS: SoC elaboration completed.'
