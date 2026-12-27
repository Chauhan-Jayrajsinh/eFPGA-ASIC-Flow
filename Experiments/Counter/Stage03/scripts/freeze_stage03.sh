#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
test ! -e stage03_frozen
# Refuse to mark partitioned verification PASS without the regression evidence.
grep -Fxq 'PASS: All 4700 configuration outputs match.' logs/stage03_integrity_dual_regression.log
grep -Fxq 'PASS: Configuration tail check' logs/stage03_integrity_dual_regression.log
grep -Fxq 'PASS: Isolated serial configuration completed.' logs/stage03_integrity_dual_regression.log
for message in 'PASS: GPIO direction' 'PASS: Initial reset' 'PASS: Increment and rollover' 'PASS: Mid-run reset' 'OVERALL STATUS: PASS'; do
  grep -Fxq "$message" logs/stage03_ctri_operation_regression.log
done
grep -Fxq 'Found and expected 0 SCCs.' logs/stage03_ctri_config_scc.log
grep -Fxq 'Found and reported 0 problems.' logs/stage03_final_structural.log
: "${ORFS_IMAGE:?Set ORFS_IMAGE to the recorded Docker image ID}"
mkdir -p stage03_frozen/verification
cp -a rtl_ctri cell_lib logs scripts stage03_frozen/
cp stage03_input_checksums.txt stage03_frozen/
cp verification/counter_architecture_bitstream.xml stage03_frozen/verification/
cp verification/*.sv verification/*.svh verification/fabric_bitstream_clean.txt stage03_frozen/verification/
{
  verilator --version
  docker image inspect "${ORFS_IMAGE:?Set ORFS_IMAGE to the recorded Docker image ID}" --format='Docker image ID: {{.Id}}'
  docker run --rm --entrypoint /OpenROAD-flow-scripts/tools/install/yosys/bin/yosys "${ORFS_IMAGE:?Set ORFS_IMAGE to the recorded Docker image ID}" -V
} > stage03_frozen/tool_versions.txt
cat > stage03_frozen/STATUS.md <<'STATUS'
# Stage 03 — eFPGA Functional Regression

Partitioned functional verification: PASS
Serial configuration outputs: 4700/4700 matched
Counter operational regression: PASS
Constant-isolation SCC analysis: 0 SCCs
Structural verification: 0 problems
Combined dynamic configuration and operation: UNRESOLVED
Conditional acceptance: Pending supervisor approval
STATUS
cd stage03_frozen
find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
sha256sum -c SHA256SUMS --quiet && echo 'PASS: Stage 03 checkpoint verified.'
