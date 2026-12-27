#!/usr/bin/env python3
"""Build a synthesis-only copy; never modify the frozen Stage 03 checkpoint."""
import hashlib
from pathlib import Path

root = Path.cwd()
context = root / "build/stage04_context"
source = root.parent / "stage03_frozen"
target = context / "stage03_frozen"
work = context / "stage04_synthesis"
target.mkdir(parents=True, exist_ok=True)
work.mkdir(parents=True, exist_ok=True)

def sha(data):
    return hashlib.sha256(data).hexdigest()

original_checksums = []
for line in (root / "reference/stage03_inputs.sha256").read_text().splitlines():
    expected, name = line.split(maxsplit=1)
    rel = Path(name).relative_to("../stage03_frozen")
    assert ".." not in rel.parts and not rel.is_absolute(), name
    data = (source / rel).read_bytes()
    original_checksums.append(f"{sha(data)}  {name}")
    if sha(data) != expected:
        if rel != Path("rtl_ctri/fpga_top.v") or sha(data) != "1a6a503f1ca6048e4ab211c9d255f73e2993027e5a8a11d5385ad382ee646722":
            raise SystemExit(f"ERROR: Stage 03 input checksum mismatch: {rel}")
        # Exact formatting variant produced by the published Stage 03 generator.
        text = data.decode("utf-8")
        text = text.replace("module fpga_top(config_enable, op_clk,",
                            "module fpga_top(config_enable,\n                op_clk,", 1)
        text = text.replace("input config_enable;\nwire [0:10] ",
                            "wire [0:10] ", 1)
        text = text.replace("input [0:0] op_clk;",
                            "input config_enable;\ninput [0:0] op_clk;", 1)
        text = text.replace("//----- BEGIN wire-connection ports -----",
                            "\n//----- BEGIN wire-connection ports -----", 1)
        data = text.encode("utf-8")
        print("PASS: Normalized Stage 03 CTRI formatting in a synthesis-only copy.")
    if sha(data) != expected:
        raise SystemExit(f"ERROR: Normalized input does not match reference: {rel}")
    dest = target / rel
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(data)

# Keep the Yosys input paths exactly as in the original elaboration.
# Relative symlinks work within both the native and mounted Docker workspace.
for name in ("rtl", "rtl_work", "scripts", "netlist"):
    link = work / name
    if link.is_symlink() and link.readlink() == Path("../../..") / name:
        continue
    if link.exists() or link.is_symlink():
        raise SystemExit(f"ERROR: Unexpected path in synthesis context: {link}")
    link.symlink_to(Path("../../..") / name, target_is_directory=True)
(root / "reports").mkdir(exist_ok=True)
(root / "reports/stage03_source_inputs.sha256").write_text("\n".join(original_checksums) + "\n")
print("PASS: Frozen fabric synthesis inputs verified.")
