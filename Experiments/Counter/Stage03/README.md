# Stage 03 | eFPGA Functional Regression

**Objective:** Verify the 8-bit counter eFPGA using partitioned functional verification and configuration-time routing isolation (CTRI).

## Prerequisites

- Fresh Stage 02 workspace containing `rtl/`, `cell_lib/`, `verification/tb_fabric_counter.sv` and `verification/fabric_bitstream_clean.txt` (2350 bits).
- Original counter architecture bitstream XML, Python 3, Verilator 5.050 and Docker with the recorded ORFS image.
- GitHub access to this private repository. No ZIP is needed.
- Use a fresh Stage 02 working copy, not the existing completed Counter workspace or backup. A script failure exits the script, not the parent shell.

## Obtain the scripts (Ubuntu / WSL 2)

Clone once (if not already cloned):

```bash
git clone https://github.com/Chauhan-Jayrajsinh/eFPGA-ASIC-Flow.git "$HOME/eFPGA-ASIC-Flow"
```

In the **fresh Stage 02 Counter working directory** (substitute its actual path), run:

```bash
test ! -e scripts && cp -a "$HOME/eFPGA-ASIC-Flow/Experiments/Counter/Stage03/scripts" scripts
```

The scripts operate in their parent directory. Do not execute them directly in the GitHub checkout, which does not contain the Stage 02 inputs. Record the Git revision using `git -C "$HOME/eFPGA-ASIC-Flow" rev-parse HEAD`. This is the script version used for reproduction.
- Before the Yosys steps, set `ORFS_IMAGE` to the exact recorded Docker image ID (available in the original frozen checkpoint's `tool_versions.txt`). Example syntax: `export ORFS_IMAGE=sha256:YOUR_RECORDED_ID` (replace the placeholder).

Execute in order. Stop on any error. Each script runs in a separate Bash process; its failure does not intentionally exit the interactive shell.

## Step 1 — Prepare CTRI RTL

```bash
bash scripts/prepare_ctri.sh
```

Expected: `PASS: 176 routing signals isolated.`

Screenshot: Not required.

## Step 2 — Generate configuration verification files

Enter the original counter architecture bitstream XML path when prompted.

```bash
bash scripts/generate_config.sh
```

Expected: `PASS: 4700 configuration outputs prepared.`

Screenshot: Not required.

## Step 3 — Generate verification testbenches

```bash
bash scripts/generate_testbenches.sh
```

Expected: `PASS: Both verification testbenches generated.`

Screenshot: Not required.

## Step 4 — Verify serial configuration integrity

```bash
bash scripts/verify_serial.sh
```

Expected:

```text
Loaded 2350 bits
PASS: Configuration tail check
PASS: All 4700 configuration outputs match.
PASS: Isolated serial configuration completed.
```

Pass criterion: Successful exit and all 4700 configuration outputs matched without backdoor forcing.

Screenshot: Required.

## Step 5 — Verify counter operation

```bash
bash scripts/verify_operation.sh
```

Expected:

```text
PASS: GPIO direction
PASS: Initial reset
PASS: Increment and rollover
PASS: Mid-run reset
OVERALL STATUS: PASS
```

Pass criterion: Successful exit and all operational tests pass with backdoor configuration and isolation disabled.

Screenshot: Required.

## Step 6 — Configuration-mode combinational loop analysis

Start Docker Desktop and enable WSL 2 integration for Ubuntu. Set `ORFS_IMAGE` in the same Ubuntu session to the exact Docker image ID recorded for the original experiment.

```bash
bash scripts/check_scc.sh
```

Expected: `Found and expected 0 SCCs.`

Pass criterion: Zero SCCs in the constant-isolation optimized model.

Screenshot: Required.

## Step 7 — Structural verification

```bash
bash scripts/check_structure.sh
```

Expected: `Found and reported 0 problems.`

Pass criterion: Successful Yosys exit with zero reported structural problems.

Screenshot: Required.

## Step 8 — Freeze RTL and results

```bash
bash scripts/freeze_stage03.sh
```

Expected: `PASS: Stage 03 checkpoint verified.`

Screenshot: Required.

## Final results (original experimental run)

| Verification | Result |
|---|---|
| Serial configuration | 2350 bits loaded |
| Configuration integrity | 4700/4700 outputs matched |
| Counter operation (backdoor) | PASS |
| Constant-isolation SCCs | 0 |
| Structural problems | 0 |
| Frozen checkpoint | PASS |
| Combined dynamic regression | Unresolved |

**Conclusion:** Partitioned verification passed. Conditional progression to Stage 04 requires supervisor approval. Full dynamic operation and timing closure are not established.

**Reproducibility limitation:** Scripts were consolidated from the documented workflow. GitHub packaging adds input checksums, XML preservation and expected-result guards; it does not change the CTRI or verification algorithms. The scripts were checked for Bash syntax and embedded Python syntax, but have not been run end-to-end on the original RTL. The original Stage 02 RTL, bitstream, original testbench, architecture XML, exact Docker image and PDK identification are not included; obtain them through the preceding project stages/records. The PDK is not used for this RTL-only regression. All generated RTL, build objects, logs and checkpoints stay in the local working copy. This is a candidate runbook, not a clean-run validated release.
