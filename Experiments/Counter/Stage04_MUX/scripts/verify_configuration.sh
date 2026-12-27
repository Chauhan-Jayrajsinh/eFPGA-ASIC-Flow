#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
sha256sum -c --quiet reference/mapped.sha256
iverilog -g2012 -DFUNCTIONAL '-DUNIT_DELAY=' \
  -s tb_soc_counter_func \
  -o netlist/soc_gate_func.vvp \
  verification/cell_models/primitives.v \
  verification/cell_models/sky130_fd_sc_hd.v \
  netlist/riscv_efpga_soc_mapped.v \
  verification/soc_memory.sv \
  verification/tb_soc_counter_func.sv
(cd verification && timeout 300s vvp -n ../netlist/soc_gate_func.vvp) \
  2>&1 | tee logs/gate_func.log
need_message logs/gate_func.log 'Configuration bits shifted: 2350'
grep -E '^Instruction fetches: [1-9][0-9]*$' logs/gate_func.log
need_message logs/gate_func.log 'PASS: SoC configuration completed.'
need_message logs/gate_func.log 'PASS: Initial reset'
need_message logs/gate_func.log 'PASS: Increment and rollover'
need_message logs/gate_func.log 'PASS: Mid-run reset'
need_message logs/gate_func.log 'OVERALL SoC STATUS: PASS'
