#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
# Defaults refer to the recorded WSL paths; override for another machine.
ARCHIVE=${MUX_INPUT_ARCHIVE:-"$HOME/Stage04_MUX_Inputs.tar.gz"}
BASE=${STAGE04_BASE:-"$HOME/OpenROAD/Sky130A/Counter/stage04_synthesis"}
test -f "$ARCHIVE"
test -d "$BASE"
for path in rtl_ctri cell_lib rtl rtl_work constraints tech verification netlist reports logs; do
  if [[ -e "$path" ]]; then
    echo "ERROR: $path already exists. Use a fresh workspace." >&2
    exit 1
  fi
done
expected=$(<reference/archive.sha256)
actual=$(sha256sum "$ARCHIVE" | cut -d ' ' -f 1)
[[ "$actual" == "$expected" ]] || { echo 'ERROR: MUX archive checksum differs.' >&2; exit 1; }
yosys_version=$(yosys -V)
iverilog_version=$(iverilog -V 2>/dev/null | sed -n '1p')
[[ "$yosys_version" == *'0.68+153'* && "$yosys_version" == *'e0bf46ebc'* ]]
[[ "$iverilog_version" == *'11.0 (stable)'* ]]
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
tar -xzf "$ARCHIVE" -C "$tmp"
# Retain the exact synthesis inputs, plus simulation-only TB.
cp -a "$tmp"/{rtl_ctri,cell_lib,rtl,rtl_work,constraints} .
mkdir -p tech verification/{cell_models,firmware} netlist reports logs
cp -- "$tmp/tb_soc_counter_func.sv" verification/
cp -- "$BASE/tech/sky130_fd_sc_hd__tt_025C_1v80.lib" tech/
cp -- "$BASE"/verification/cell_models/{sky130_fd_sc_hd.v,primitives.v} verification/cell_models/
cp -- "$BASE/verification/soc_memory.sv" verification/
cp -- "$BASE/verification/firmware/firmware.hex" verification/firmware/
sha256sum -c --quiet reference/mux_sources.sha256
sha256sum -c --quiet reference/external_inputs.sha256
{ printf '%s\n' "$yosys_version" "$iverilog_version"; printf 'Archive SHA256: %s\n' "$actual"; } > reports/tool_versions.txt
touch reports/prepared.ok
echo 'PASS: Stage 04 MUX-isolated inputs prepared.'
