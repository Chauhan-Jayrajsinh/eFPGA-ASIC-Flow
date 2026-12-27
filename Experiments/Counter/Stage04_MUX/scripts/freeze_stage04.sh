#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
require_prepared
sha256sum -c --quiet reference/mapped.sha256
need_message logs/elaborate.log 'Found and reported 0 problems.'
need_message logs/synth.log 'Found and reported 0 problems.'
need_message logs/gate_func.log 'Configuration bits shifted: 2350'
grep -E '^Instruction fetches: [1-9][0-9]*$' logs/gate_func.log
need_message logs/gate_func.log 'PASS: SoC configuration completed.'
need_message logs/gate_func.log 'PASS: Initial reset'
need_message logs/gate_func.log 'PASS: Increment and rollover'
need_message logs/gate_func.log 'PASS: Mid-run reset'
need_message logs/gate_func.log 'OVERALL SoC STATUS: PASS'
sha256sum netlist/{riscv_efpga_soc_mapped.v,synth_mapped.il,elaborated.il,synth_generic.il} \
  constraints/riscv_efpga_soc.sdc scripts/*.ys scripts/*.sh tech/*.lib \
  reports/{cell_area.rpt,tool_versions.txt} logs/{elaborate.log,synth.log,gate_func.log} \
  reference/{archive.sha256,mux_sources.sha256,external_inputs.sha256,mapped.sha256} \
  > reports/stage04_final.sha256
sha256sum -c --quiet reports/stage04_final.sha256
{ cat reports/tool_versions.txt; cat reference/mux_sources.sha256 reference/external_inputs.sha256 reports/stage04_final.sha256; } > checkpoint_manifest.txt
echo 'PASS: Stage 04 checkpoint verified.'
