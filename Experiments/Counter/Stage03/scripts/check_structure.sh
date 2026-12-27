#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
docker run --rm -v "$PWD:/work" -w /work \
  --entrypoint /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys \
  "${ORFS_IMAGE:?Set ORFS_IMAGE to the recorded Docker image ID}" -Q -p '
    read_verilog -sv rtl_ctri/fabric_netlists.v
    hierarchy -check -top fpga_top
    proc
    opt
    check -assert
    stat
  ' > logs/stage03_final_structural.log 2>&1 \
  && grep -Fx 'Found and reported 0 problems.' logs/stage03_final_structural.log
