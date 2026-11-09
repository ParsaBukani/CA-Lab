`timescale 1ns/1ps
// Generates the second ALU operand (Val2).
//  - memory instruction (LDR/STR) : zero-extended 12-bit offset
//  - immediate data processing    : immed_8 rotated right by 2*rotate_imm
//  - register data processing     : Val_Rm (shifts are not implemented in this lab)
module Val2Generator(
    input  [31:0] Val_Rm,
    input  [11:0] Shift_operand,
    input         imm,
    input         is_mem,          // MEM_R_EN | MEM_W_EN
    output [31:0] Val2
);
    wire [3:0]  rotate_imm = Shift_operand[11:8];
    wire [7:0]  immed_8    = Shift_operand[7:0];
    wire [4:0]  rot_amount = {rotate_imm, 1'b0};          // 2 * rotate_imm

    // 32-bit rotate right (a shift by 32 gives 0, so rotate_imm = 0 is fine)
    wire [31:0] imm32      = {24'd0, immed_8};
    wire [31:0] rotated    = (imm32 >> rot_amount) | (imm32 << (6'd32 - rot_amount));

    assign Val2 = is_mem ? {20'd0, Shift_operand} :
                  imm    ? rotated :
                           Val_Rm;
endmodule
