from pathlib import Path
import re

# Use the same diagnostic-only clamp as the archived successful simulation.
# The production netlist must remain untouched.
mapped = Path("netlist/riscv_efpga_soc_mapped.v").read_text()
match = re.search(r"(?ms)^module fpga_top\b.*?^endmodule\b", mapped)
assert match is not None, "Missing fpga_top"
fabric = match.group()
signals = re.findall(r"(?m)^  assign (\w+) = config_enable;$", fabric)
assert len(signals) == 1, "Unexpected isolation connection"
signal = signals[0]
assert len(re.findall(r"\.SLEEP\(" + re.escape(signal) + r"\)", fabric)) == 176, "Expected 176 isolation gates"
old = f"  assign {signal} = config_enable;"
assert fabric.count(old) == 1
diagnostic = mapped[:match.start()] + fabric.replace(old, f"  assign {signal} = 1'b1;", 1) + mapped[match.end():]
Path("verification/soc_config_only.v").write_text(diagnostic)

# Reuse all 4700 Stage 03 expectations, changing only hierarchy prefix.
checker = Path("../stage03_frozen/verification/check_config_dual.svh").read_text()
assert len(re.findall(r"(?m)^if \(dut\..*? !== 1'b[01]\)", checker)) == 4700
checker = checker.replace("dut.", "dut.u_openfpga_fabric.")
template = Path("verification/tb_soc_gate_ctri_monitor.sv").read_text()
marker = '    $display("PASS: Gate-level configuration completed.");'
assert template.count(marker) == 1
Path("verification/tb_soc_gate_integrity.sv").write_text(
    template.replace(marker, "    " + checker + "\n" + marker.lstrip(), 1))
print("PASS: Diagnostic isolation and configuration checker generated.")
