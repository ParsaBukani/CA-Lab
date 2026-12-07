`timescale 1ns/1ps
// ID/EXE pipeline register
module ID_Stage_Reg(
    input             clk, rst, flush,
    input             WB_EN_in, MEM_R_EN_in, MEM_W_EN_in, B_in, S_in,
    input      [3:0]  EXE_CMD_in,
    input      [31:0] PC_in, Instruction_in,
    input      [31:0] Val_Rn_in, Val_Rm_in,
    input             imm_in,
    input      [11:0] Shift_operand_in,
    input      [23:0] Signed_imm_24_in,
    input      [3:0]  Dest_in,
    output reg        WB_EN, MEM_R_EN, MEM_W_EN, B, S,
    output reg [3:0]  EXE_CMD,
    output reg [31:0] PC, Instruction,
    output reg [31:0] Val_Rn, Val_Rm,
    output reg        imm,
    output reg [11:0] Shift_operand,
    output reg [23:0] Signed_imm_24,
    output reg [3:0]  Dest
);
    always @(posedge clk, posedge rst) begin
        if (rst || flush) begin
            WB_EN <= 0; MEM_R_EN <= 0; MEM_W_EN <= 0; B <= 0; S <= 0;
            EXE_CMD <= 0; PC <= 0; Instruction <= 0;
            Val_Rn <= 0; Val_Rm <= 0; imm <= 0;
            Shift_operand <= 0; Signed_imm_24 <= 0; Dest <= 0;
        end
        else begin
            WB_EN <= WB_EN_in; MEM_R_EN <= MEM_R_EN_in; MEM_W_EN <= MEM_W_EN_in;
            B <= B_in; S <= S_in; EXE_CMD <= EXE_CMD_in;
            PC <= PC_in; Instruction <= Instruction_in;
            Val_Rn <= Val_Rn_in; Val_Rm <= Val_Rm_in; imm <= imm_in;
            Shift_operand <= Shift_operand_in; Signed_imm_24 <= Signed_imm_24_in;
            Dest <= Dest_in;
        end
    end
endmodule
