#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
test ! -e rtl_ctri
test ! -e stage03_frozen
test ! -e stage03_input_checksums.txt
test -f rtl/fabric_netlists.v
test -f rtl/fpga_top.v
test -d cell_lib
test -f verification/tb_fabric_counter.sv
test -f verification/fabric_bitstream_clean.txt
find rtl cell_lib -type f -print0 | sort -z | xargs -0 sha256sum > stage03_input_checksums.txt
sha256sum verification/tb_fabric_counter.sv verification/fabric_bitstream_clean.txt >> stage03_input_checksums.txt
mkdir -p logs
cp -a rtl rtl_ctri
python3 - <<'PY'
from pathlib import Path
import re
p = Path('rtl_ctri/fpga_top.v')
s = p.read_text()
s, n = re.subn(r'(module\s+fpga_top\s*\()', r'\1config_enable, ', s, count=1)
assert n == 1
marker = '//----- BEGIN wire-connection ports -----'
assert marker in s
signals = []
def isolate(m):
    signals.append(m.group(2))
    return m.group(1) + m.group(2) + '_raw' + m.group(3)
s = re.sub(r'(\.chan[xy]_\w+_out\()(\w+)(\[0:10\]\))', isolate, s)
assert len(signals) == len(set(signals)) == 16
logic = '\n'.join(f'wire [0:10] {n}_raw;\nassign {n} = config_enable ? 11\'b0 : {n}_raw;' for n in signals)
s = s.replace(marker, 'input config_enable;\n' + logic + '\n' + marker, 1)
p.write_text(s)
print('PASS: 176 routing signals isolated.')
PY
sed 's|rtl/|rtl_ctri/|g' rtl/fabric_netlists.v > rtl_ctri/fabric_netlists.v
