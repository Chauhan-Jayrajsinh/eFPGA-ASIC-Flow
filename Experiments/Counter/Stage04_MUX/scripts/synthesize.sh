#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
test -s netlist/elaborated.il
yosys -Q -T -l logs/synth.log scripts/synth.ys
test -s reports/cell_area.rpt
need_message logs/synth.log 'Found and reported 0 problems.'
grep -F "Chip area for top module" reports/cell_area.rpt
# Exact same output as the recorded successful mapped design.
sha256sum -c reference/mapped.sha256
echo 'PASS: Sky130A technology mapping completed.'
