// Top-level integration for PicoRV32 + RAM + AXI eFPGA wrapper + OpenFPGA fabric.
//
// Compile this file together with:
//   picorv32.v
//   design_soc.sv                 (bus_mux and soc_memory)
//   axi_efpga_wrapper.v
//   the generated OpenFPGA fabric netlists (including fpga_top.v)
//
// Do NOT compile design.sv with this file: design.sv contains a duplicate
// axi_efpga_wrapper and a behavioral fpga_top placeholder.
//
// Address map:
//   0x0000_0000 - 0x0000_0FFF : 4 KiB instruction/data RAM
//   0x0300_0000 -             : eFPGA register window (wrapper decodes addr[7:0])



module riscv_efpga_soc #(
  parameter integer RAM_WORDS = 1024,
  parameter integer MAX_CONFIG_BITS = 4096
)(
  input  wire clk,
  input  wire resetn,
  output wire trap,
  input  wire [31:0] gpio_in,
  output wire [31:0] gpio_out,
  output wire [31:0] gpio_oe,
  output wire [31:0] gpio_conflict,
  output wire        ram_mem_valid,
  output wire        ram_mem_instr,
  input  wire        ram_mem_ready,
  output wire [31:0] ram_mem_addr,
  output wire [31:0] ram_mem_wdata,
  output wire [3:0]  ram_mem_wstrb,
  input  wire [31:0] ram_mem_rdata
);


  wire [31:0] wrapper_out, wrapper_oe;
  wire [31:0] fabric_out, fabric_oe;
  wire [31:0] gpio_bus;
  wire efpga_config_enable;

  assign gpio_oe = wrapper_oe | fabric_oe;
  assign gpio_conflict = wrapper_oe & fabric_oe;

  assign gpio_out = (wrapper_out & wrapper_oe)
                  | (fabric_out & fabric_oe);

  assign gpio_bus = (gpio_out & gpio_oe)
                  | (gpio_in & ~gpio_oe);

  // PicoRV32 native memory interface.
  wire        cpu_mem_valid;
  wire        cpu_mem_instr;
  wire        cpu_mem_ready;
  wire [31:0] cpu_mem_addr;
  wire [31:0] cpu_mem_wdata;
  wire [3:0]  cpu_mem_wstrb;
  wire [31:0] cpu_mem_rdata;

  // RAM branch of native bus.








  // eFPGA branch of native bus.
  wire        efpga_mem_valid;
  wire        efpga_mem_instr;
  wire        efpga_mem_ready;
  wire [31:0] efpga_mem_addr;
  wire [31:0] efpga_mem_wdata;
  wire [3:0]  efpga_mem_wstrb;
  wire [31:0] efpga_mem_rdata;

  // AXI signals between native-to-AXI bridge and eFPGA wrapper.
  wire        axi_awvalid;
  wire        axi_awready;
  wire [31:0] axi_awaddr;
  wire [2:0]  axi_awprot;
  wire        axi_wvalid;
  wire        axi_wready;
  wire [31:0] axi_wdata;
  wire [3:0]  axi_wstrb;
  wire        axi_bvalid;
  wire        axi_bready;
  wire        axi_arvalid;
  wire        axi_arready;
  wire [31:0] axi_araddr;
  wire [2:0]  axi_arprot;
  wire        axi_rvalid;
  wire        axi_rready;
  wire [31:0] axi_rdata;

  // Physical/logical interface between wrapper and generated fabric.
  wire        efpga_op_clk;
  wire        efpga_op_reset;
  wire        efpga_op_set;
  wire        efpga_pReset;
  wire        efpga_prog_clk;
  wire        efpga_ccff_head;
  wire        efpga_ccff_tail;

  // RISC-V processor. Firmware reset vector is address zero.
  picorv32 #(
    .PROGADDR_RESET (32'h0000_0000),
    .STACKADDR      (RAM_WORDS * 4)
  ) u_cpu (
    .clk       (clk),
    .resetn    (resetn),
    .trap      (trap),
    .irq       (32'b0),
    .mem_valid (cpu_mem_valid),
    .mem_instr (cpu_mem_instr),
    .mem_ready (cpu_mem_ready),
    .mem_addr  (cpu_mem_addr),
    .mem_wdata (cpu_mem_wdata),
    .mem_wstrb (cpu_mem_wstrb),
    .mem_rdata (cpu_mem_rdata)
  );

  // Native memory requests are routed to RAM or eFPGA address space.
  bus_mux u_bus_mux (
    .cpu_mem_valid   (cpu_mem_valid),
    .cpu_mem_instr   (cpu_mem_instr),
    .cpu_mem_ready   (cpu_mem_ready),
    .cpu_mem_addr    (cpu_mem_addr),
    .cpu_mem_wdata   (cpu_mem_wdata),
    .cpu_mem_wstrb   (cpu_mem_wstrb),
    .cpu_mem_rdata   (cpu_mem_rdata),

    .ram_mem_valid   (ram_mem_valid),
    .ram_mem_instr   (ram_mem_instr),
    .ram_mem_ready   (ram_mem_ready),
    .ram_mem_addr    (ram_mem_addr),
    .ram_mem_wdata   (ram_mem_wdata),
    .ram_mem_wstrb   (ram_mem_wstrb),
    .ram_mem_rdata   (ram_mem_rdata),

    .efpga_mem_valid (efpga_mem_valid),
    .efpga_mem_instr (efpga_mem_instr),
    .efpga_mem_ready (efpga_mem_ready),
    .efpga_mem_addr  (efpga_mem_addr),
    .efpga_mem_wdata (efpga_mem_wdata),
    .efpga_mem_wstrb (efpga_mem_wstrb),
    .efpga_mem_rdata (efpga_mem_rdata)
  );

  // Firmware and data RAM. design_soc.sv initializes firmware.hex.
  

  // Convert PicoRV32 native transactions into AXI transactions.
  picorv32_axi_adapter u_native_to_axi (
    .clk             (clk),
    .resetn          (resetn),

    .mem_axi_awvalid (axi_awvalid),
    .mem_axi_awready (axi_awready),
    .mem_axi_awaddr  (axi_awaddr),
    .mem_axi_awprot  (axi_awprot),
    .mem_axi_wvalid  (axi_wvalid),
    .mem_axi_wready  (axi_wready),
    .mem_axi_wdata   (axi_wdata),
    .mem_axi_wstrb   (axi_wstrb),
    .mem_axi_bvalid  (axi_bvalid),
    .mem_axi_bready  (axi_bready),

    .mem_axi_arvalid (axi_arvalid),
    .mem_axi_arready (axi_arready),
    .mem_axi_araddr  (axi_araddr),
    .mem_axi_arprot  (axi_arprot),
    .mem_axi_rvalid  (axi_rvalid),
    .mem_axi_rready  (axi_rready),
    .mem_axi_rdata   (axi_rdata),

    .mem_valid       (efpga_mem_valid),
    .mem_instr       (efpga_mem_instr),
    .mem_ready       (efpga_mem_ready),
    .mem_addr        (efpga_mem_addr),
    .mem_wdata       (efpga_mem_wdata),
    .mem_wstrb       (efpga_mem_wstrb),
    .mem_rdata       (efpga_mem_rdata)
  );

  // AXI-controlled configuration and GPIO wrapper.
  axi_efpga_wrapper #(
    .MAX_CONFIG_BITS (MAX_CONFIG_BITS)
  ) u_efpga_wrapper (
    .clk             (clk),
    .resetn          (resetn),

    .s_axi_awvalid   (axi_awvalid),
    .s_axi_awready   (axi_awready),
    .s_axi_awaddr    (axi_awaddr),
    .s_axi_awprot    (axi_awprot),

    .s_axi_wvalid    (axi_wvalid),
    .s_axi_wready    (axi_wready),
    .s_axi_wdata     (axi_wdata),
    .s_axi_wstrb     (axi_wstrb),

    .s_axi_bvalid    (axi_bvalid),
    .s_axi_bready    (axi_bready),

    .s_axi_arvalid   (axi_arvalid),
    .s_axi_arready   (axi_arready),
    .s_axi_araddr    (axi_araddr),
    .s_axi_arprot    (axi_arprot),

    .s_axi_rvalid    (axi_rvalid),
    .s_axi_rready    (axi_rready),
    .s_axi_rdata     (axi_rdata),

    .efpga_op_clk    (efpga_op_clk),
    .efpga_op_reset  (efpga_op_reset),
    .efpga_op_set    (efpga_op_set),
    .efpga_pReset    (efpga_pReset),
    .efpga_prog_clk  (efpga_prog_clk),
    .efpga_ccff_head (efpga_ccff_head),
    .efpga_ccff_tail (efpga_ccff_tail),
    .gpio_in  (gpio_bus),
    .gpio_out (wrapper_out),
    .gpio_oe  (wrapper_oe),
    .config_enable (efpga_config_enable)
  );

  // Actual OpenFPGA-generated fabric. This must be the real fpga_top,
  // not the behavioral placeholder from design.sv.
  fpga_top u_openfpga_fabric (
    .config_enable (efpga_config_enable),
    .op_clk              (efpga_op_clk),
    .op_reset            (efpga_op_reset),
    .op_set              (efpga_op_set),
    .pReset              (efpga_pReset),
    .prog_clk            (efpga_prog_clk),
    .gpio_in  (gpio_bus),
    .gpio_out (fabric_out),
    .gpio_oe  (fabric_oe),
    .ccff_head           (efpga_ccff_head),
    .ccff_tail           (efpga_ccff_tail)
  );

endmodule
