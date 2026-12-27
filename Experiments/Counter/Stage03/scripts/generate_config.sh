#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
read -r -p 'Architecture bitstream XML path: ' XML
test -f "$XML"
test ! -e verification/counter_architecture_bitstream.xml
python3 - "$XML" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
entries = {}
for block in ET.parse(sys.argv[1]).getroot().iter('bitstream_block'):
    hierarchy = block.find('hierarchy')
    bitstream = block.find('bitstream')
    if hierarchy is None or bitstream is None:
        continue
    names = [x.attrib['name'] for x in sorted(hierarchy.findall('instance'), key=lambda x: int(x.attrib['level']))]
    if names and names[0] == 'fpga_top':
        names.pop(0)
    for bit in bitstream.findall('bit'):
        port = bit.attrib['memory_port']
        value = int(bit.attrib['value'])
        assert value in (0, 1) and port.startswith('mem_out[')
        path = '.'.join(['dut'] + names + [port])
        assert path not in entries
        entries[path] = value
assert len(entries) == 2350
with Path('verification/backdoor_config_dual.svh').open('x') as f, Path('verification/check_config_dual.svh').open('x') as c:
    for path, value in entries.items():
        for signal, expected in [(path, value), (path.replace('.mem_out[', '.mem_outb['), 1-value)]:
            f.write(f"force {signal} = 1'b{expected};\n")
            c.write(f"if ({signal} !== 1'b{expected}) $fatal(1, \"Mismatch: {signal}\");\n")
    c.write('$display("PASS: All 4700 configuration outputs match.");\n')
print('PASS: 4700 configuration outputs prepared.')
PY
cp -- "$XML" verification/counter_architecture_bitstream.xml
sha256sum verification/counter_architecture_bitstream.xml >> stage03_input_checksums.txt
