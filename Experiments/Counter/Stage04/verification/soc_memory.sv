module soc_memory #(
    parameter MEM_WORDS = 1024
)(
    input             clk,
    input             mem_valid,
    input             mem_instr,
    output reg        mem_ready,
    input      [31:0] mem_addr,
    input      [31:0] mem_wdata,
    input      [3:0]  mem_wstrb,
    output reg [31:0] mem_rdata
);
    reg [31:0] mem [0:MEM_WORDS-1];

    initial $readmemh("firmware/firmware.hex", mem);

    always @(posedge clk) begin
        mem_ready <= 0;
        if (mem_valid && !mem_ready) begin
            mem_ready <= 1;
            mem_rdata <= mem[mem_addr[31:2]];
            if (mem_wstrb[0]) mem[mem_addr[31:2]][7:0]   <= mem_wdata[7:0];
            if (mem_wstrb[1]) mem[mem_addr[31:2]][15:8]  <= mem_wdata[15:8];
            if (mem_wstrb[2]) mem[mem_addr[31:2]][23:16] <= mem_wdata[23:16];
            if (mem_wstrb[3]) mem[mem_addr[31:2]][31:24] <= mem_wdata[31:24];
        end
    end
endmodule
