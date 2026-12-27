#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
test -s netlist/elaborated.il
choose_yosys
"${YOSYS[@]}" -Q -T -s scripts/synth.ys > logs/synthesis_ctri.log 2>&1
test -s netlist/synth_mapped.il
test -s netlist/riscv_efpga_soc_mapped.v
grep -Fx 'Found and reported 0 problems.' logs/synthesis_ctri.log
grep -F "Chip area for top module '\\riscv_efpga_soc':" reports/cell_area.rpt
# Exact same mapped netlist required for this reference reproduction.
awk '$2 == "netlist/riscv_efpga_soc_mapped.v"' reference/stage04_final.sha256 |
  sha256sum -c -
echo "PASS: Sky130A technology mapping completed."
