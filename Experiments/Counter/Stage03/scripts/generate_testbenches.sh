#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
python3 - <<'PY'
from pathlib import Path
v = Path('verification')
original = (v / 'tb_fabric_counter.sv').read_text()
assert original.count('fpga_top dut (') == 1
assert original.count('module tb_fabric_counter;') == 1
s = original.replace('module tb_fabric_counter;', 'module tb_fabric_counter_integrity_dual;')
s = s.replace('fpga_top dut (', "fpga_top dut (\n    .config_enable(1'b1),")
assert s.count('\n    op_reset = 0;') == 1
s = s.replace('\n    op_reset = 0;', '\n    `include "check_config_dual.svh"\n    $display("PASS: Isolated serial configuration completed.");\n    $finish;\n    op_reset = 0;', 1)
with (v / 'tb_fabric_counter_integrity_dual.sv').open('x') as f:
    f.write(s)
s = original.replace('module tb_fabric_counter;', 'module tb_fabric_counter_ctri_operation;')
s = s.replace('fpga_top dut (', "fpga_top dut (\n    .config_enable(1'b0),")
start = s.index('$display("Starting configuration...");')
end = s.index('op_reset = 0;', start)
s = s[:start] + '$display("Starting backdoor configuration...");\n    `include "backdoor_config_dual.svh"\n    #100;\n    $display("Backdoor configuration applied.");\n    ' + s[end:]
with (v / 'tb_fabric_counter_ctri_operation.sv').open('x') as f:
    f.write(s)
print('PASS: Both verification testbenches generated.')
PY
