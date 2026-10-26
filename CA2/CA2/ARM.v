`timescale 1ns/1ps
module ARM(input clk, rst,
    output [31:0] IF_pc, IF_instruction,
    output [31:0] ID_pc, ID_instruction,
    output [31:0] EXE_pc, EXE_instruction,
    output [31:0] MEM_pc, MEM_instruction,
    output [31:0] WB_pc, WB_instruction);
    wire freeze, Branch_taken, flush;
    wire [31:0] BranchAddr;
    wire [31:0] id_pc_pass, id_inst_pass, exe_pc_pass, exe_inst_pass;
    wire [31:0] mem_pc_pass, mem_inst_pass, wb_pc_pass, wb_inst_pass;
    assign freeze = 1'b0;
    assign Branch_taken = 1'b0;
    assign BranchAddr = 32'd0;
    assign flush = 1'b0;
    IF_Stage if_stage(.clk(clk), .rst(rst), .freeze(freeze),
        .Branch_taken(Branch_taken), .BranchAddr(BranchAddr),
        .PC(IF_pc), .Instruction(IF_instruction));
    IF_Stage_Reg if_id(.clk(clk), .rst(rst), .freeze(freeze), .flush(flush),
        .PC_in(IF_pc), .Instruction_in(IF_instruction), .PC(ID_pc), .Instruction(ID_instruction));
    ID_Stage id_stage(.clk(clk), .rst(rst), .PC_in(ID_pc), .Instruction_in(ID_instruction),
        .PC(id_pc_pass), .Instruction(id_inst_pass));
    ID_Stage_Reg id_exe(.clk(clk), .rst(rst), .PC_in(id_pc_pass), .Instruction_in(id_inst_pass),
        .PC(EXE_pc), .Instruction(EXE_instruction));
    EXE_Stage exe_stage(.clk(clk), .rst(rst), .PC_in(EXE_pc), .Instruction_in(EXE_instruction),
        .PC(exe_pc_pass), .Instruction(exe_inst_pass));
    EXE_Stage_Reg exe_mem(.clk(clk), .rst(rst), .PC_in(exe_pc_pass), .Instruction_in(exe_inst_pass),
        .PC(MEM_pc), .Instruction(MEM_instruction));
    MEM_Stage mem_stage(.clk(clk), .rst(rst), .PC_in(MEM_pc), .Instruction_in(MEM_instruction),
        .PC(mem_pc_pass), .Instruction(mem_inst_pass));
    MEM_Stage_Reg mem_wb(.clk(clk), .rst(rst), .PC_in(mem_pc_pass), .Instruction_in(mem_inst_pass),
        .PC(WB_pc), .Instruction(WB_instruction));
    WB_Stage wb_stage(.clk(clk), .rst(rst), .PC_in(WB_pc), .Instruction_in(WB_instruction),
        .PC(wb_pc_pass), .Instruction(wb_inst_pass));
endmodule
