`timescale 1ns/1ps
module EXE_Stage_Reg(input clk, rst,
                         input [31:0] PC_in, Instruction_in,
                         output reg [31:0] PC, Instruction);
    always @(posedge clk or posedge rst) begin
        if (rst) begin PC <= 0; Instruction <= 0; end
        else begin PC <= PC_in; Instruction <= Instruction_in; end
    end
endmodule
