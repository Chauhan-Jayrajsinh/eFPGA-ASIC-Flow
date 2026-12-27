#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
test -s netlist/riscv_efpga_soc_mapped.v
# Compile only mapped design, standard-cell models, external RAM and testbench.
iverilog -g2012 -DFUNCTIONAL '-DUNIT_DELAY=' -s tb_soc_gate \
  -o build/soc_boot.vvp verification/cell_models/primitives.v \
  verification/cell_models/sky130_fd_sc_hd.v netlist/riscv_efpga_soc_mapped.v \
  verification/soc_memory.sv verification/tb_soc_gate.sv > logs/gate_boot_build.log 2>&1
# RAM reads firmware/firmware.hex relative to the verification directory.
(cd verification && timeout "${BOOT_TIMEOUT:-600}" vvp -n ../build/soc_boot.vvp) > logs/gate_boot.log 2>&1
grep -E '^Instruction fetches: [1-9][0-9]*$' logs/gate_boot.log
need_message logs/gate_boot.log 'PASS: Gate-level processor boot smoke test'
