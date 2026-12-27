# Stage 04 | Sky130A Technology Mapping and Synthesis

**Objective:** Map the verified counter eFPGA + PicoRV32 SoC (`riscv_efpga_soc`) to Sky130A cells and verify firmware-driven configuration.

## Prerequisites

- A fresh Counter workspace with the matching `stage03_frozen/` checkpoint.
- Yosys 0.68+153 (e0bf46ebc), native or the recorded Docker image; Verilator 5.050, Icarus Verilog, Python 3, Git, C++ compiler and make.
- Sky130A PDK version `8afc8346a57fe1ab7934ba5a6056ea8b43078e71`: Sky130HD TT 25 °C, 1.80 V Liberty and functional Verilog models.
- Authorized access to the private [eFPGA-ASIC-Flow](https://github.com/Chauhan-Jayrajsinh/eFPGA-ASIC-Flow) repository.

All commands run in Ubuntu (WSL 2). Stop on failure. Use a fresh Counter reproduction directory; never overwrite the completed project.

## Step 0 — Obtain scripts

Clone the repository if not already cloned:

```bash
git clone https://github.com/Chauhan-Jayrajsinh/eFPGA-ASIC-Flow.git "$HOME/eFPGA-ASIC-Flow"
```

Open the **fresh Counter workspace** containing `stage03_frozen/`. Obtain the Stage 04 revision specified in the accompanying runbook; the repository README can also be used with an explicitly selected commit. Do not overwrite an existing `stage04_synthesis/`.

```bash
REPO="$HOME/eFPGA-ASIC-Flow"
git -C "$REPO" fetch origin main
REV=$(git -C "$REPO" rev-parse origin/main)
(
  set -e
  set -o pipefail
  mkdir stage04_synthesis
  git -C "$REPO" archive "$REV:Experiments/Counter/Stage04" |
    tar -x -C stage04_synthesis
  printf '%s\n' "$REV" > stage04_synthesis/reference/git_revision.txt
)
```

```bash
cd stage04_synthesis
```

Run all remaining commands here. **SC:** No.

## Step 1 — Prepare inputs

```bash
bash scripts/prepare.sh
```

Enter the absolute path to `sky130_fd_sc_hd__tt_025C_1v80.lib`. The script verifies the Stage 03 RTL/checker, normalizes the known equivalent Stage 03 formatting in a separate synthesis-only copy (without modifying the checkpoint), and checks the working SoC RTL, firmware and PDK hashes; it records tool versions. If the PDK simulation models are not in the Liberty directory's sibling `verilog/` directory, set `SKY130_VERILOG_DIR` to the directory containing `sky130_fd_sc_hd.v` and `primitives.v` before execution.

Expected: `PASS: Stage 04 inputs prepared.` **SC:** No.

## Step 2 — Elaborate the SoC

```bash
bash scripts/elaborate.sh
```

Uses the real frozen eFPGA fabric, PicoRV32, AXI wrapper and bus mux. Excludes testbenches, template/stub modules and behavioral firmware RAM from synthesis; RAM is an external interface.

Expected: `PASS: SoC elaboration completed.` **SC:** No.

## Step 3 — Technology mapping

```bash
bash scripts/synthesize.sh
```

Maps flip-flops, then combinational logic using Sky130HD cells, retains hierarchy, and checks unmapped cells, latches and structural problems.

Expected:
```text
Found and reported 0 problems.
Chip area for top module '\riscv_efpga_soc': 216592.729600
netlist/riscv_efpga_soc_mapped.v: OK
PASS: Sky130A technology mapping completed.
```

**SC:** Yes — successful mapping, structural checks and cell area.

## Step 4 — Gate-level processor boot

```bash
bash scripts/verify_boot.sh
```

Icarus Verilog executes the short processor boot smoke test on the production mapped netlist with simulation-only external RAM and PDK cell models.

Expected: `PASS: Gate-level processor boot smoke test` and nonzero instruction fetches.

**SC:** Yes — processor boot and instruction fetches.

## Step 5 — Configuration integrity

```bash
bash scripts/verify_configuration.sh
```

Generates functional cell models and a separate diagnostic netlist with all 176 routing isolation gates held active. Verilator runs the firmware-driven configuration and checks all 4,700 primary/complementary outputs using the Stage 03 checker.

Expected:
```text
Configuration bits shifted: 2350
PASS: All 4700 configuration outputs match.
PASS: Gate-level configuration completed.
```

**SC:** Yes — completed configuration and integrity result.

## Step 6 — Freeze synthesis results

```bash
bash scripts/freeze_stage04.sh
```

Creates and verifies the production netlist and separate simulation manifests.

Expected: `PASS: Stage 04 checkpoint verified.`

**SC:** Yes — successful checksum verification.

Use **`netlist/riscv_efpga_soc_mapped.v`** for subsequent physical design; never use the diagnostic `verification/soc_config_only.v`.

## Recorded results

| Check | Original result |
|---|---|
| Standard-cell count | 23,392 |
| Standard-cell area | 216,592.7296 µm² |
| Structural problems | 0 |
| Configuration | 2,350/2,350 bits; 4,700/4,700 outputs |
| Diagnostic simulation | PASS (approximately 229 µs) |

**Engineering issue:** Partial programming caused combinational non-convergence (Icarus stalled around bit 1,480; Verilator reported non-convergence around bit 1,740). The configuration-only diagnostic copy holds routing isolation active and allows all checks to pass. It does not fix or establish full dynamic configuration-to-operation on the production netlist. The earlier processor boot smoke test passed; this runbook requires repeating it on the final mapped revision. Stage 03 independently verified counter operation. The DFFSRQ complex asynchronous reset warning remains a reset/set semantics consideration. SDC is preliminary; its generated clock edges `{1 3 7}` represent a 60 ns period from a 20 ns source, despite the archived 25 MHz comment. No timing or physical sign-off is claimed.

**Reproduction status:** Source and final netlist checksums verified against the uploaded originals; regenerated diagnostic netlist and checker match the archived successful files byte-for-byte. The new shell/Python scripts were syntax checked, but the whole EDA flow has not been rerun independently. The exact PDK and tool image are required. The repo contains source/scripts and the original firmware image, not PDK libraries, generated mapped netlists or compiled simulation output.

**Next:** Stage 05 — Floorplan, subject to supervisor acceptance of the unresolved dynamic regression.
