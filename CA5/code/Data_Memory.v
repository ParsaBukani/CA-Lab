`timescale 1ns/1ps
// Data Memory (CA5).
// Plain-Verilog model of the single-port RAM the handout builds with the
// Vivado memory IP (same convention as Instruction_Memory.v, which replaces
// the dist_mem_gen IP):
//   - data width 32 bits, depth m = 2**ADDR_W words (no init file)
//   - word addressed: address = ALU_res[ADDR_W-1:0]  (n = log2(m))
//   - write: synchronous (posedge) when MEM_W_EN
//   - read : asynchronous, so the value is ready inside the MEM stage
//            (equivalent to the "Non Registered" output option)
module Data_Memory #(parameter ADDR_W = 6) (     // m = 64 words, n = 6
    input                 clk, rst,
    input                 MEM_W_EN,
    input  [ADDR_W-1:0]   addr,
    input  [31:0]         data_in,
    output [31:0]         data_out
);
    reg [31:0] mem [0:(1<<ADDR_W)-1];
    integer i;

    // contents are not initialised by an init file; start from 0
    initial for (i = 0; i < (1<<ADDR_W); i = i + 1) mem[i] = 32'd0;

    always @(posedge clk) begin
        if (MEM_W_EN)
            mem[addr] <= data_in;
    end

    assign data_out = mem[addr];
endmodule
