#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
verilator --binary --timing -j 4 -Wno-fatal -Iverification \
  --top-module tb_fabric_counter_integrity_dual \
  --Mdir verification/obj_integrity_dual \
  rtl_ctri/fabric_netlists.v verification/tb_fabric_counter_integrity_dual.sv \
  > logs/stage03_integrity_dual_build.log 2>&1 \
  && timeout 120s verification/obj_integrity_dual/Vtb_fabric_counter_integrity_dual \
  2>&1 | tee logs/stage03_integrity_dual_regression.log
grep -Fxq 'PASS: Configuration tail check' logs/stage03_integrity_dual_regression.log
grep -Fxq 'PASS: All 4700 configuration outputs match.' logs/stage03_integrity_dual_regression.log
grep -Fxq 'PASS: Isolated serial configuration completed.' logs/stage03_integrity_dual_regression.log
