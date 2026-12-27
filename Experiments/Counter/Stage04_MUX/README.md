# Stage 04 — corrected MUX-isolated flow (validation candidate)

Use Ubuntu (WSL 2), Yosys 0.68+153 e0bf46ebc and Icarus 11.0 stable.

Extract this package into a NEW, empty workspace, separate from the original
stage04_synthesis and stage04_mux_resynthesis checkpoints. Keep the exact
Stage04_MUX_Inputs.tar.gz supplied with the verified experiment at
$HOME/Stage04_MUX_Inputs.tar.gz (or export MUX_INPUT_ARCHIVE).

The default STAGE04_BASE is $HOME/OpenROAD/Sky130A/Counter/stage04_synthesis;
override it if your frozen original checkpoint is in another directory.
The exact Sky130HD Liberty, functional models, external RAM and firmware
are copied from that original checkpoint and checked against the existing repository's
reference hashes. The uploaded archive is SHA-256 pinned and is not distributed in this package.
If an input hash differs, stop and investigate rather than disabling the check.

Run in order:
```bash
bash scripts/prepare.sh
bash scripts/elaborate.sh
bash scripts/synthesize.sh
bash scripts/verify_configuration.sh
bash scripts/freeze_stage04.sh
```

The mapping guard compares the two new mapped outputs with the hashes recorded
in the validated local experiment. Gate-level verification uses the production
netlist directly and checks firmware-driven configuration (2,350 shifts), positive
instruction fetch count, initial reset, increment/rollover and mid-run reset.
Neither dedicated boot smoke nor the separate 4,700-output comparison is claimed.

This package includes the original successful Yosys scripts, new Bash wrappers,
reference checksums and no firmware, HDL source archive or PDK models.
The wrappers are syntax-checked; an independent full EDA run is still pending.
Do not publish the uploaded source archive to the public GitHub repository
without explicit authorization. No GitHub changes have been made.
