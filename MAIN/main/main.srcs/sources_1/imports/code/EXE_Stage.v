`timescale 1ns/1ps
// Execute stage: Val2 generator + ALU + branch address adder + status register
module EXE_Stage(
    input         clk, rst,
    // from ID/EXE register
    input  [31:0] PC_in, Instruction_in,
    input         WB_EN_in, MEM_R_EN_in, MEM_W_EN_in, S,
    input  [3:0]  EXE_CMD,
    input  [31:0] Val_Rn, Val_Rm_in,
    input         imm,
    input  [11:0] Shift_operand,
    input  [23:0] Signed_imm_24,
    input  [3:0]  Dest_in,
    // to EXE/MEM register
    output        WB_EN, MEM_R_EN, MEM_W_EN,
    output [31:0] ALU_res,
    output [31:0] Val_Rm,
    output [3:0]  Dest,
    // to IF stage
    output [31:0] Branch_address,
    // status
    output [3:0]  status_bits,     // ALU flags (before the register)
    output [3:0]  SR,              // status register output {Z, C, N, V}
    // pass-through (for tracing in the ILA)
    output [31:0] PC, Instruction
);
    wire [31:0] Val2;

    Val2Generator v2g(
        .Val_Rm(Val_Rm_in), .Shift_operand(Shift_operand), .imm(imm),
        .is_mem(MEM_R_EN_in | MEM_W_EN_in),
        .Val2(Val2)
    );

    ALU alu(
        .Val1(Val_Rn), .Val2(Val2), .EXE_CMD(EXE_CMD), .C_in(SR[2]),
        .ALU_res(ALU_res), .status_bits(status_bits)
    );

    StatusRegister sr_reg(
        .clk(clk), .rst(rst), .S(S), .status_in(status_bits), .SR(SR)
    );

    // word-addressable memory: only sign-extend, no shift
    assign Branch_address = PC_in + {{8{Signed_imm_24[23]}}, Signed_imm_24};

    assign WB_EN    = WB_EN_in;
    assign MEM_R_EN = MEM_R_EN_in;
    assign MEM_W_EN = MEM_W_EN_in;
    assign Val_Rm   = Val_Rm_in;
    assign Dest     = Dest_in;

    assign PC          = PC_in;
    assign Instruction = Instruction_in;
endmodule
