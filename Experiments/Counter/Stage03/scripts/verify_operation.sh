#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
verilator --binary --timing -j 4 -Wno-fatal -Iverification \
  --top-module tb_fabric_counter_ctri_operation \
  --Mdir verification/obj_ctri_operation \
  rtl_ctri/fabric_netlists.v verification/tb_fabric_counter_ctri_operation.sv \
  > logs/stage03_ctri_operation_build.log 2>&1 \
  && timeout 120s verification/obj_ctri_operation/Vtb_fabric_counter_ctri_operation \
  2>&1 | tee logs/stage03_ctri_operation_regression.log
grep -Fxq 'PASS: GPIO direction' logs/stage03_ctri_operation_regression.log
grep -Fxq 'PASS: Initial reset' logs/stage03_ctri_operation_regression.log
grep -Fxq 'PASS: Increment and rollover' logs/stage03_ctri_operation_regression.log
grep -Fxq 'PASS: Mid-run reset' logs/stage03_ctri_operation_regression.log
grep -Fxq 'OVERALL STATUS: PASS' logs/stage03_ctri_operation_regression.log
