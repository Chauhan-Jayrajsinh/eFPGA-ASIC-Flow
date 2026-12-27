#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
# Do not overwrite a prepared or completed workspace.
test ! -e reports/prepared.ok
test ! -e netlist/riscv_efpga_soc_mapped.v
sha256sum -c --quiet reference/source_inputs.sha256
sha256sum -c --quiet reference/stage03_inputs.sha256
if [[ -z "${SKY130_LIBERTY:-}" ]]; then
  read -r -p "Absolute path to the Sky130A TT 1.80 V 25 C Liberty: " SKY130_LIBERTY
fi
test -f "$SKY130_LIBERTY"
[[ "$(basename "$SKY130_LIBERTY")" == sky130_fd_sc_hd__tt_025C_1v80.lib ]]
# The official PDK Verilog functional models are used only for the Icarus boot test.
MODEL_DIR=${SKY130_VERILOG_DIR:-$(dirname "$SKY130_LIBERTY")/../verilog}
mkdir -p tech verification/cell_models netlist build logs reports
cp -- "$SKY130_LIBERTY" tech/sky130_fd_sc_hd__tt_025C_1v80.lib
sha256sum -c --quiet reference/liberty_manifest.sha256
cp -- "$MODEL_DIR/sky130_fd_sc_hd.v" "$MODEL_DIR/primitives.v" verification/cell_models/
sha256sum -c --quiet reference/pdk_models.sha256
choose_yosys
{
  "${YOSYS[@]}" -V
  printf 'Yosys execution: %s\n' "$YOSYS_ID"
  verilator --version
  iverilog -V | sed -n '1p'
} > reports/tool_versions.txt
verilator --version | grep -q 'Verilator 5\.050'
cp reference/source_inputs.sha256 reports/source_inputs.sha256
cp reference/stage03_inputs.sha256 reports/stage03_inputs.sha256
cp reference/liberty_manifest.sha256 reports/liberty_manifest.sha256
cp reference/pdk_models.sha256 reports/pdk_models.sha256
touch reports/prepared.ok
echo "PASS: Stage 04 inputs prepared."
