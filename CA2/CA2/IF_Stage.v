`timescale 1ns/1ps
module IF_Stage (
    input clk, rst, freeze, Branch_taken,
    input [31:0] BranchAddr,
    output [31:0] PC, Instruction
);
    reg  [31:0] PC_reg;
    wire [31:0] PC_plus_1;
    wire [31:0] PC_next;

    assign PC_plus_1 = PC_reg + 32'd1;
    assign PC_next   = Branch_taken ? BranchAddr : PC_plus_1;

    always @(posedge clk, posedge rst) begin
        if (rst)
            PC_reg <= 32'd0;
        else if (~freeze)
            PC_reg <= PC_next;
    end

    // plain-Verilog instruction memory (no IP needed)
    Instruction_Memory inst_mem (
        .addr        (PC_reg),
        .instruction (Instruction)
    );

    assign PC = PC_plus_1;
endmodule
