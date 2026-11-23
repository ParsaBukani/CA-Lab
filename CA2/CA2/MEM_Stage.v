`timescale 1ns/1ps
// Memory stage (CA5, Figure 1).
// The PC / Instruction pass-through ports are kept exactly as before;
// the data memory and the control/data pass-through are added.
module MEM_Stage(input clk, rst, input [31:0] PC_in, Instruction_in,
                     output [31:0] PC, Instruction,
                 // ---- added in CA5 ----
                 input         WB_EN_in, MEM_R_EN_in, MEM_W_EN,
                 input  [31:0] ALU_res_in, Val_Rm,
                 input  [3:0]  Dest_in,
                 output        WB_EN, MEM_R_EN,
                 output [31:0] ALU_res, Mem_res,
                 output [3:0]  Dest);
    assign PC = PC_in;
    assign Instruction = Instruction_in;

    localparam ADDR_W = 6;                         // m = 64, n = log2(m) = 6

    Data_Memory #(.ADDR_W(ADDR_W)) data_mem(
        .clk(clk), .rst(rst), .MEM_W_EN(MEM_W_EN),
        .addr(ALU_res_in[ADDR_W-1:0]),             // n-bit slice of ALU_res
        .data_in(Val_Rm), .data_out(Mem_res));

    assign WB_EN    = WB_EN_in;
    assign MEM_R_EN = MEM_R_EN_in;
    assign ALU_res  = ALU_res_in;
    assign Dest     = Dest_in;
endmodule
