`timescale 1ns/1ps
// Instruction Decode stage
module ID_Stage(
    input         clk, rst,
    // from IF/ID register
    input  [31:0] PC_in, Instruction_in,
    // from WB stage
    input         WB_WB_EN,
    input  [31:0] WB_Value,
    input  [3:0]  WB_Dest,
    // from hazard unit
    input         hazard,
    // from status register
    input  [3:0]  SR,
    // to ID/EXE register
    output        WB_EN, MEM_R_EN, MEM_W_EN, B, S,
    output [3:0]  EXE_CMD,
    output [31:0] Val_Rn, Val_Rm,
    output        imm,
    output [11:0] Shift_operand,
    output [23:0] Signed_imm_24,
    output [3:0]  Dest,
    // to hazard unit
    output [3:0]  src1, src2,
    output        Two_src,
    // pass-through (for tracing in the ILA)
    output [31:0] PC, Instruction
);
    // ---------------- instruction fields ----------------
    wire [3:0] cond   = Instruction_in[31:28];
    wire [1:0] mode   = Instruction_in[27:26];
    wire       I      = Instruction_in[25];
    wire [3:0] opcode = Instruction_in[24:21];
    wire       S_bit  = Instruction_in[20];
    wire [3:0] Rn     = Instruction_in[19:16];
    wire [3:0] Rd     = Instruction_in[15:12];
    wire [3:0] Rm     = Instruction_in[3:0];

    // ---------------- control unit ----------------------
    wire [3:0] uncond_EXE_CMD;
    wire uncond_MEM_R_EN, uncond_MEM_W_EN, uncond_WB_EN, uncond_B, uncond_S;

    ControlUnit cu(
        .mode(mode), .opcode(opcode), .S(S_bit),
        .EXE_CMD(uncond_EXE_CMD),
        .MEM_R_EN(uncond_MEM_R_EN), .MEM_W_EN(uncond_MEM_W_EN),
        .WB_EN(uncond_WB_EN), .B(uncond_B), .S_out(uncond_S)
    );

    // ---------------- condition check -------------------
    wire cond_state;
    ConditionCheck cc(.cond(cond), .SR(SR), .cond_state(cond_state));

    // MUX after control unit: if condition fails OR hazard -> all 9 bits = 0
    wire ctrl_zero = (~cond_state) | hazard;
    assign {WB_EN, MEM_R_EN, MEM_W_EN, EXE_CMD, B, S} = ctrl_zero ? 9'b0 :
        {uncond_WB_EN, uncond_MEM_R_EN, uncond_MEM_W_EN, uncond_EXE_CMD, uncond_B, uncond_S};

    // ---------------- register file ---------------------
    assign src1 = Rn;
    assign src2 = uncond_MEM_W_EN ? Rd : Rm;   // STR reads Rd as the data to store

    RegisterFile rf(
        .clk(clk), .rst(rst),
        .src_1(src1), .src_2(src2),
        .Dest_WB(WB_Dest), .Result_WB(WB_Value), .writeBackEn(WB_WB_EN),
        .reg_out_1(Val_Rn), .reg_out_2(Val_Rm)
    );

    // ---------------- other outputs ---------------------
    assign imm           = I;
    assign Shift_operand = Instruction_in[11:0];
    assign Signed_imm_24 = Instruction_in[23:0];
    assign Dest          = Rd;

    // Two_src = NOR(imm, uncond_MEM_R_EN): instruction really reads a 2nd register
    assign Two_src = ~(I | uncond_MEM_R_EN);

    assign PC          = PC_in;
    assign Instruction = Instruction_in;
endmodule
