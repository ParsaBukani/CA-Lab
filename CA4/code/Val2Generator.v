`timescale 1ns/1ps
// Generates the second ALU operand (Val2).
//  - memory instruction (LDR/STR) : zero-extended 12-bit offset
//  - immediate data processing    : immed_8 rotated right by 2*rotate_imm
//  - register data processing     : Val_Rm shifted by shift_imm (Table 4:
//                                   LSL / LSR / ASR / ROR, immediate shifts)
module Val2Generator(
    input  [31:0] Val_Rm,
    input  [11:0] Shift_operand,
    input         imm,
    input         is_mem,          // MEM_R_EN | MEM_W_EN
    output reg [31:0] Val2
);
    // immediate: rotate right immed_8 by 2*rotate_imm
    wire [3:0]  rotate_imm = Shift_operand[11:8];
    wire [7:0]  immed_8    = Shift_operand[7:0];
    wire [4:0]  rot_amount = {rotate_imm, 1'b0};
    wire [31:0] imm32      = {24'd0, immed_8};
    // (a shift by 32 gives 0, so rotate_imm = 0 is fine)
    wire [31:0] imm_rot    = (imm32 >> rot_amount) | (imm32 << (6'd32 - rot_amount));

    // register: shift Rm by shift_imm
    wire [4:0]  shift_imm  = Shift_operand[11:7];
    wire [1:0]  shift      = Shift_operand[6:5];
    wire [31:0] rm_ror     = (Val_Rm >> shift_imm) | (Val_Rm << (6'd32 - shift_imm));

    always @(*) begin
        if (is_mem)
            Val2 = {20'd0, Shift_operand};
        else if (imm)
            Val2 = imm_rot;
        else
            case (shift)
                2'b00: Val2 = Val_Rm << shift_imm;                   // LSL
                2'b01: Val2 = Val_Rm >> shift_imm;                   // LSR
                2'b10: Val2 = $signed(Val_Rm) >>> shift_imm;         // ASR
                2'b11: Val2 = rm_ror;                                // ROR
            endcase
    end
endmodule
