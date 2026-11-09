`timescale 1ns/1ps
module MEM_Stage(input clk, rst, input [31:0] PC_in, Instruction_in,
                     output [31:0] PC, Instruction);
    assign PC = PC_in;
    assign Instruction = Instruction_in;
endmodule
