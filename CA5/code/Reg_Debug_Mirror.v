`timescale 1ns/1ps
// Debug copy of R0..R6 for the ILA (CA5: "show registers 0..6").
// The verified RegisterFile is left untouched; this module watches the same
// write-back port with exactly the same behaviour (reset R_i = i, write on the
// falling edge, R15 never written), so its contents always equal R0..R6.
module Reg_Debug_Mirror(
    input             clk, rst,
    input      [3:0]  Dest_WB,
    input      [31:0] Result_WB,
    input             writeBackEn,
    output     [31:0] R0, R1, R2, R3, R4, R5, R6
);
    reg [31:0] regs [0:6];
    integer i;

    always @(negedge clk, posedge rst) begin
        if (rst) begin
            for (i = 0; i < 7; i = i + 1)
                regs[i] <= i;
        end
        else if (writeBackEn && Dest_WB < 4'd7)
            regs[Dest_WB] <= Result_WB;
    end

    assign R0 = regs[0]; assign R1 = regs[1]; assign R2 = regs[2];
    assign R3 = regs[3]; assign R4 = regs[4]; assign R5 = regs[5];
    assign R6 = regs[6];
endmodule
