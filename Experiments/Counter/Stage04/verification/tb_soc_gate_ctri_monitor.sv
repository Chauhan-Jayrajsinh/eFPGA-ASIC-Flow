`timescale 1ns/1ps

module tb_soc_gate_config;

  reg clk = 0;
  reg resetn = 0;
  reg [31:0] gpio_in = 0;

  wire trap;
  wire [31:0] gpio_out, gpio_oe, gpio_conflict;

  wire ram_mem_valid, ram_mem_instr, ram_mem_ready;
  wire [31:0] ram_mem_addr, ram_mem_wdata, ram_mem_rdata;
  wire [3:0] ram_mem_wstrb;

  always #10 clk = ~clk;

  riscv_efpga_soc dut (
    .clk(clk),
    .resetn(resetn),
    .trap(trap),
    .gpio_in(gpio_in),
    .gpio_out(gpio_out),
    .gpio_oe(gpio_oe),
    .gpio_conflict(gpio_conflict),
    .ram_mem_valid(ram_mem_valid),
    .ram_mem_instr(ram_mem_instr),
    .ram_mem_ready(ram_mem_ready),
    .ram_mem_addr(ram_mem_addr),
    .ram_mem_wdata(ram_mem_wdata),
    .ram_mem_wstrb(ram_mem_wstrb),
    .ram_mem_rdata(ram_mem_rdata)
  );

  soc_memory ram (
    .clk(clk),
    .mem_valid(ram_mem_valid),
    .mem_instr(ram_mem_instr),
    .mem_ready(ram_mem_ready),
    .mem_addr(ram_mem_addr),
    .mem_wdata(ram_mem_wdata),
    .mem_wstrb(ram_mem_wstrb),
    .mem_rdata(ram_mem_rdata)
  );

  integer fetch_count = 0;

  always @(posedge clk) begin
    if (resetn) begin
      if (trap === 1'b1)
        $fatal(1, "FAIL: Processor trap");

      if (ram_mem_valid && ram_mem_ready && ram_mem_instr) begin
        fetch_count <= fetch_count + 1;

        if (^ram_mem_rdata === 1'bx)
          $fatal(1, "FAIL: Unknown instruction data");
      end
    end
  end



  integer shifted_bits = 0;

  always begin
    #1000;
    $display("PROGRESS: time=%0t ns, shifted_bits=%0d",
             $time/1000.0, shifted_bits);
    $fflush();
  end


  always @(posedge dut.efpga_prog_clk) begin
    if (resetn) begin
      if (^dut.efpga_ccff_head === 1'bx)
        $fatal(1, "FAIL: Unknown configuration data");

      shifted_bits = shifted_bits + 1;
    end
  end

  initial begin
    repeat (10) @(negedge clk);
    resetn = 1;

    wait (dut.u_efpga_wrapper.config_done === 1'b1);
    repeat (10) @(negedge clk);

    if (shifted_bits != 2350)
      $fatal(1, "FAIL: Shifted bits = %0d", shifted_bits);

    $display("Configuration bits shifted: %0d", shifted_bits);
    $display("Instruction fetches: %0d", fetch_count);
    $display("PASS: Gate-level configuration completed.");
    $finish;
  end

  initial begin
    #2000000;
    $fatal(1, "FAIL: Configuration timeout");
  end


  always @(dut.efpga_config_enable)
    $display("CTRI: time=%0t enable=%b",
             $time, dut.efpga_config_enable);

  always @(posedge dut.efpga_prog_clk)
    if (resetn && dut.efpga_config_enable !== 1'b1)
      $fatal(1, "FAIL: CTRI inactive during configuration");
endmodule

