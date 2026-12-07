`timescale 1ns/1ps
// EXE/MEM pipeline register
module EXE_Stage_Reg(
    input             clk, rst,
    input             WB_EN_in, MEM_R_EN_in, MEM_W_EN_in,
    input      [31:0] ALU_res_in, Val_Rm_in,
    input      [3:0]  Dest_in,
    input      [31:0] PC_in, Instruction_in,
    output reg        WB_EN, MEM_R_EN, MEM_W_EN,
    output reg [31:0] ALU_res, Val_Rm,
    output reg [3:0]  Dest,
    output reg [31:0] PC, Instruction
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            WB_EN <= 0; MEM_R_EN <= 0; MEM_W_EN <= 0;
            ALU_res <= 0; Val_Rm <= 0; Dest <= 0;
            PC <= 0; Instruction <= 0;
        end
        else begin
            WB_EN <= WB_EN_in; MEM_R_EN <= MEM_R_EN_in; MEM_W_EN <= MEM_W_EN_in;
            ALU_res <= ALU_res_in; Val_Rm <= Val_Rm_in; Dest <= Dest_in;
            PC <= PC_in; Instruction <= Instruction_in;
        end
    end
endmodule
