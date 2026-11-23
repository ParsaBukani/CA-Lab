`timescale 1ns/1ps
// Write-back stage.  PC / Instruction pass-through unchanged; CA5 adds the
// MUX that selects memory data (MEM_R_EN = 1) or the ALU result (MEM_R_EN = 0).
module WB_Stage(input clk, rst, input [31:0] PC_in, Instruction_in,
                     output [31:0] PC, Instruction,
                // ---- added in CA5 ----
                input         WB_EN_in, MEM_R_EN,
                input  [31:0] ALU_res, Mem_res,
                input  [3:0]  Dest_in,
                output        WB_EN,
                output [31:0] WB_Value,
                output [3:0]  WB_Dest);
    assign PC = PC_in;
    assign Instruction = Instruction_in;

    assign WB_Value = MEM_R_EN ? Mem_res : ALU_res;
    assign WB_EN    = WB_EN_in;
    assign WB_Dest  = Dest_in;
endmodule
