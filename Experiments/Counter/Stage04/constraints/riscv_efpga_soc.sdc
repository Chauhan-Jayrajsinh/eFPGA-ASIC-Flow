# Sky130A — Preliminary timing constraints
# Top: riscv_efpga_soc
# Time unit: ns

# Processor and eFPGA operation clock: 50 MHz
create_clock -name clk -period 20.000 [get_ports clk]

# Internally generated configuration clock: 25 MHz
create_generated_clock -name prog_clk \
  -source [get_ports clk] \
  -edges {1 3 7} \
  [get_pins u_efpga_wrapper/efpga_prog_clk]

