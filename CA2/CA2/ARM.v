`timescale 1ns/1ps
module ARM(input clk, rst,
    output [31:0] IF_pc, IF_instruction,
    output [31:0] ID_pc, ID_instruction,
    output [31:0] EXE_pc, EXE_instruction,
    output [31:0] MEM_pc, MEM_instruction,
    output [31:0] WB_pc, WB_instruction,
    // ---- ID stage debug outputs (for ILA) ----
    output        ID_Two_src,
    output [3:0]  ID_src1, ID_src2,
    output        EXE_WB_EN, EXE_MEM_R_EN, EXE_MEM_W_EN, EXE_B, EXE_S, EXE_imm,
    output [3:0]  EXE_EXE_CMD, EXE_Dest,
    output [31:0] EXE_Val_Rn, EXE_Val_Rm,
    output [11:0] EXE_Shift_operand,
    output [23:0] EXE_Signed_imm_24,
    // ---- EXE stage debug outputs (for ILA) ----
    output [31:0] EXE_ALU_res, EXE_Branch_address,
    output [3:0]  EXE_status_bits, SR,
    output        MEM_WB_EN, MEM_MEM_R_EN, MEM_MEM_W_EN,
    output [31:0] MEM_ALU_res, MEM_Val_Rm,
    output [3:0]  MEM_Dest);

    // ---------- signals not implemented yet -> tied to 0 ----------
    wire        freeze       = 1'b0;   // hazard unit (later)
    wire        hazard       = 1'b0;   // hazard unit (later)
    wire        Branch_taken = EXE_B;  // branch resolved in EXE
    wire [31:0] BranchAddr   = EXE_Branch_address;
    wire        flush        = Branch_taken;
    wire        WB_WB_EN     = 1'b0;   // WB stage (later)
    wire [31:0] WB_Value     = 32'd0;  // WB stage (later)
    wire [3:0]  WB_Dest      = 4'd0;   // WB stage (later)

    wire [31:0] id_pc_pass, id_inst_pass, exe_pc_pass, exe_inst_pass;
    wire [31:0] mem_pc_pass, mem_inst_pass, wb_pc_pass, wb_inst_pass;

    // ID stage outputs (before ID/EXE register)
    wire        id_WB_EN, id_MEM_R_EN, id_MEM_W_EN, id_B, id_S, id_imm;
    wire [3:0]  id_EXE_CMD, id_Dest;
    wire [31:0] id_Val_Rn, id_Val_Rm;
    wire [11:0] id_Shift_operand;
    wire [23:0] id_Signed_imm_24;

    // ------------------------- IF -------------------------
    IF_Stage if_stage(.clk(clk), .rst(rst), .freeze(freeze),
        .Branch_taken(Branch_taken), .BranchAddr(BranchAddr),
        .PC(IF_pc), .Instruction(IF_instruction));

    IF_Stage_Reg if_id(.clk(clk), .rst(rst), .freeze(freeze), .flush(flush),
        .PC_in(IF_pc), .Instruction_in(IF_instruction),
        .PC(ID_pc), .Instruction(ID_instruction));

    // ------------------------- ID -------------------------
    ID_Stage id_stage(.clk(clk), .rst(rst),
        .PC_in(ID_pc), .Instruction_in(ID_instruction),
        .WB_WB_EN(WB_WB_EN), .WB_Value(WB_Value), .WB_Dest(WB_Dest),
        .hazard(hazard), .SR(SR),
        .WB_EN(id_WB_EN), .MEM_R_EN(id_MEM_R_EN), .MEM_W_EN(id_MEM_W_EN),
        .B(id_B), .S(id_S), .EXE_CMD(id_EXE_CMD),
        .Val_Rn(id_Val_Rn), .Val_Rm(id_Val_Rm), .imm(id_imm),
        .Shift_operand(id_Shift_operand), .Signed_imm_24(id_Signed_imm_24),
        .Dest(id_Dest),
        .src1(ID_src1), .src2(ID_src2), .Two_src(ID_Two_src),
        .PC(id_pc_pass), .Instruction(id_inst_pass));

    ID_Stage_Reg id_exe(.clk(clk), .rst(rst), .flush(flush),
        .WB_EN_in(id_WB_EN), .MEM_R_EN_in(id_MEM_R_EN), .MEM_W_EN_in(id_MEM_W_EN),
        .B_in(id_B), .S_in(id_S), .EXE_CMD_in(id_EXE_CMD),
        .PC_in(id_pc_pass), .Instruction_in(id_inst_pass),
        .Val_Rn_in(id_Val_Rn), .Val_Rm_in(id_Val_Rm), .imm_in(id_imm),
        .Shift_operand_in(id_Shift_operand), .Signed_imm_24_in(id_Signed_imm_24),
        .Dest_in(id_Dest),
        .WB_EN(EXE_WB_EN), .MEM_R_EN(EXE_MEM_R_EN), .MEM_W_EN(EXE_MEM_W_EN),
        .B(EXE_B), .S(EXE_S), .EXE_CMD(EXE_EXE_CMD),
        .PC(EXE_pc), .Instruction(EXE_instruction),
        .Val_Rn(EXE_Val_Rn), .Val_Rm(EXE_Val_Rm), .imm(EXE_imm),
        .Shift_operand(EXE_Shift_operand), .Signed_imm_24(EXE_Signed_imm_24),
        .Dest(EXE_Dest));

    // ------------------------- EXE -------------------------
    wire exe_WB_EN, exe_MEM_R_EN, exe_MEM_W_EN;
    wire [31:0] exe_Val_Rm;
    wire [3:0]  exe_Dest;

    EXE_Stage exe_stage(.clk(clk), .rst(rst),
        .PC_in(EXE_pc), .Instruction_in(EXE_instruction),
        .WB_EN_in(EXE_WB_EN), .MEM_R_EN_in(EXE_MEM_R_EN), .MEM_W_EN_in(EXE_MEM_W_EN),
        .S(EXE_S), .EXE_CMD(EXE_EXE_CMD),
        .Val_Rn(EXE_Val_Rn), .Val_Rm_in(EXE_Val_Rm), .imm(EXE_imm),
        .Shift_operand(EXE_Shift_operand), .Signed_imm_24(EXE_Signed_imm_24),
        .Dest_in(EXE_Dest),
        .WB_EN(exe_WB_EN), .MEM_R_EN(exe_MEM_R_EN), .MEM_W_EN(exe_MEM_W_EN),
        .ALU_res(EXE_ALU_res), .Val_Rm(exe_Val_Rm), .Dest(exe_Dest),
        .Branch_address(EXE_Branch_address),
        .status_bits(EXE_status_bits), .SR(SR),
        .PC(exe_pc_pass), .Instruction(exe_inst_pass));

    EXE_Stage_Reg exe_mem(.clk(clk), .rst(rst),
        .WB_EN_in(exe_WB_EN), .MEM_R_EN_in(exe_MEM_R_EN), .MEM_W_EN_in(exe_MEM_W_EN),
        .ALU_res_in(EXE_ALU_res), .Val_Rm_in(exe_Val_Rm), .Dest_in(exe_Dest),
        .PC_in(exe_pc_pass), .Instruction_in(exe_inst_pass),
        .WB_EN(MEM_WB_EN), .MEM_R_EN(MEM_MEM_R_EN), .MEM_W_EN(MEM_MEM_W_EN),
        .ALU_res(MEM_ALU_res), .Val_Rm(MEM_Val_Rm), .Dest(MEM_Dest),
        .PC(MEM_pc), .Instruction(MEM_instruction));

    // ------------------------- MEM / WB (still pass-through) -------------------------
    MEM_Stage mem_stage(.clk(clk), .rst(rst), .PC_in(MEM_pc), .Instruction_in(MEM_instruction),
        .PC(mem_pc_pass), .Instruction(mem_inst_pass));
    MEM_Stage_Reg mem_wb(.clk(clk), .rst(rst), .PC_in(mem_pc_pass), .Instruction_in(mem_inst_pass),
        .PC(WB_pc), .Instruction(WB_instruction));
    WB_Stage wb_stage(.clk(clk), .rst(rst), .PC_in(WB_pc), .Instruction_in(WB_instruction),
        .PC(wb_pc_pass), .Instruction(wb_inst_pass));
endmodule
