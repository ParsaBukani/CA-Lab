`timescale 1ns/1ps
// MEM/WB pipeline register.  PC / Instruction behaviour unchanged;
// the write-back fields are added in CA5.
module MEM_Stage_Reg(input clk, rst,
                         input [31:0] PC_in, Instruction_in,
                         output reg [31:0] PC, Instruction,
                     // ---- added in CA5 ----
                     input             WB_EN_in, MEM_R_EN_in,
                     input      [31:0] ALU_res_in, Mem_res_in,
                     input      [3:0]  Dest_in,
                     output reg        WB_EN, MEM_R_EN,
                     output reg [31:0] ALU_res, Mem_res,
                     output reg [3:0]  Dest);
    always @(posedge clk or posedge rst) begin
        if (rst) begin PC <= 0; Instruction <= 0; end
        else begin PC <= PC_in; Instruction <= Instruction_in; end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            WB_EN <= 0; MEM_R_EN <= 0; ALU_res <= 0; Mem_res <= 0; Dest <= 0;
        end
        else begin
            WB_EN <= WB_EN_in; MEM_R_EN <= MEM_R_EN_in;
            ALU_res <= ALU_res_in; Mem_res <= Mem_res_in; Dest <= Dest_in;
        end
    end
endmodule
