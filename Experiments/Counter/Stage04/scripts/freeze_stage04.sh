#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
need_message logs/elaborate.log 'Found and reported 0 problems.'
need_message logs/synthesis_ctri.log 'Found and reported 0 problems.'
need_message logs/gate_boot.log 'PASS: Gate-level processor boot smoke test'
need_message logs/gate_config.log 'Configuration bits shifted: 2350'
need_message logs/gate_config.log 'PASS: All 4700 configuration outputs match.'
need_message logs/gate_config.log 'PASS: Gate-level configuration completed.'
sha256sum netlist/riscv_efpga_soc_mapped.v netlist/synth_mapped.il \
  scripts/synth.ys constraints/riscv_efpga_soc.sdc reports/cell_area.rpt \
  logs/synthesis_ctri.log > reports/stage04_final.sha256
sha256sum verification/soc_config_only.v verification/cells_vl.v \
  verification/tb_soc_gate_integrity.sv logs/gate_boot.log logs/gate_config.log \
  > reports/stage04_simulation.sha256
sha256sum -c reports/stage04_final.sha256
sha256sum -c --quiet reports/stage04_simulation.sha256
echo "PASS: Stage 04 checkpoint verified."
