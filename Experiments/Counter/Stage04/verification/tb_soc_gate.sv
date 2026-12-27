`timescale 1ns/1ps

module tb_soc_gate;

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

  initial begin
    repeat (10) @(negedge clk);
    resetn = 1;

    repeat (1000) @(negedge clk);

    if (fetch_count == 0 || trap !== 1'b0)
      $fatal(1, "FAIL: Processor boot");

    $display("Instruction fetches: %0d", fetch_count);
    $display("PASS: Gate-level processor boot smoke test");
    $finish;
  end

endmodule
