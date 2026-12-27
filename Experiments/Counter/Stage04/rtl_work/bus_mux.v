module bus_mux (
    input         cpu_mem_valid,
    input         cpu_mem_instr,
    output        cpu_mem_ready,
    input  [31:0] cpu_mem_addr,
    input  [31:0] cpu_mem_wdata,
    input  [3:0]  cpu_mem_wstrb,
    output [31:0] cpu_mem_rdata,

    output        ram_mem_valid,
    output        ram_mem_instr,
    input         ram_mem_ready,
    output [31:0] ram_mem_addr,
    output [31:0] ram_mem_wdata,
    output [3:0]  ram_mem_wstrb,
    input  [31:0] ram_mem_rdata,

    output        efpga_mem_valid,
    output        efpga_mem_instr,
    input         efpga_mem_ready,
    output [31:0] efpga_mem_addr,
    output [31:0] efpga_mem_wdata,
    output [3:0]  efpga_mem_wstrb,
    input  [31:0] efpga_mem_rdata
);
    wire sel_ram = (cpu_mem_addr < 32'h00001000);

    assign ram_mem_valid   = cpu_mem_valid && sel_ram;
    assign ram_mem_instr   = cpu_mem_instr;
    assign ram_mem_addr    = cpu_mem_addr;
    assign ram_mem_wdata   = cpu_mem_wdata;
    assign ram_mem_wstrb   = cpu_mem_wstrb;

    assign efpga_mem_valid = cpu_mem_valid && !sel_ram;
    assign efpga_mem_instr = cpu_mem_instr;
    assign efpga_mem_addr  = cpu_mem_addr;
    assign efpga_mem_wdata = cpu_mem_wdata;
    assign efpga_mem_wstrb = cpu_mem_wstrb;

    assign cpu_mem_ready = sel_ram ? ram_mem_ready : efpga_mem_ready;
    assign cpu_mem_rdata = sel_ram ? ram_mem_rdata : efpga_mem_rdata;
endmodule