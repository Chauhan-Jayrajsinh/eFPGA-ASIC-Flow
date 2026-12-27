#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
choose_yosys
# Recreate the Verilator-compatible functional models from the same Liberty.
"${YOSYS[@]}" -Q -T -p 'read_liberty -ignore_miss_func tech/sky130_fd_sc_hd__tt_025C_1v80.lib; write_verilog -noattr verification/cells_vl.v' > logs/gate_models.log 2>&1
python3 scripts/prepare_config.py
verilator --binary --timing -j "${JOBS:-2}" -Wno-fatal \
  --converge-limit 10000 --top-module tb_soc_gate_config \
  --Mdir build/obj_config -o sim_config verification/cells_vl.v \
  verification/soc_config_only.v verification/soc_memory.sv \
  verification/tb_soc_gate_integrity.sv > logs/gate_config_build.log 2>&1
(cd verification && timeout "${CONFIG_TIMEOUT:-600}" ../build/obj_config/sim_config) > logs/gate_config.log 2>&1
need_message logs/gate_config.log 'Configuration bits shifted: 2350'
grep -E '^Instruction fetches: [1-9][0-9]*$' logs/gate_config.log
need_message logs/gate_config.log 'PASS: All 4700 configuration outputs match.'
need_message logs/gate_config.log 'PASS: Gate-level configuration completed.'
