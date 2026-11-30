`timescale 1ns/1ps
module ARM(input clk, rst, Forwarding_EN);
    wire [31:0] IF_pc, IF_instruction;
    wire [31:0] ID_pc, ID_instruction;
    wire [31:0] EXE_pc, EXE_instruction;
    wire [31:0] MEM_pc, MEM_instruction;
    wire [31:0] WB_pc, WB_instruction;
    // ---- ID stage internal signals ----
    wire        ID_Two_src;
    wire [3:0]  ID_src1, ID_src2;
    wire        EXE_WB_EN, EXE_MEM_R_EN, EXE_MEM_W_EN, EXE_B, EXE_S, EXE_imm;
    wire [3:0]  EXE_EXE_CMD, EXE_Dest;
    wire [31:0] EXE_Val_Rn, EXE_Val_Rm;
    wire [11:0] EXE_Shift_operand;
    wire [23:0] EXE_Signed_imm_24;
    // ---- EXE stage internal signals ----
    wire [31:0] EXE_ALU_res, EXE_Branch_address;
    wire [3:0]  EXE_status_bits, SR;
    wire        MEM_WB_EN, MEM_MEM_R_EN, MEM_MEM_W_EN;
    wire [31:0] MEM_ALU_res, MEM_Val_Rm;
    wire [3:0]  MEM_Dest;
    // ---- CA5: MEM / WB / hazard internal signals ----
    wire        Hazard_Detected;
    wire [31:0] MEM_Mem_res;
    wire        WB_WB_EN, WB_MEM_R_EN;
    wire [31:0] WB_Value;
    wire [3:0]  WB_Dest;


    // ---------- CA5: hazard unit and WB stage are now connected ----------
    wire        Branch_taken = EXE_B;  // branch resolved in EXE
    wire [31:0] BranchAddr   = EXE_Branch_address;
    wire        flush        = Branch_taken;
    // Hazard_Detected (from the hazard unit below):
    //  - zeroes the control signals entering ID/EXE (bubble, MUX in ID_Stage)
    //  - freezes PC and IF/ID.  A taken branch has priority: its flush already
    //    discards IF/ID and ID/EXE, and the PC must load the branch target.
    wire        hazard = Hazard_Detected;
    wire        freeze = Hazard_Detected & ~Branch_taken;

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

    // Carry the decoded source tags and the mode that admitted this instruction
    // alongside ID/EXE. A VIO mode change can then safely affect the next issue.
    reg [3:0] EXE_src1, EXE_src2;
    reg EXE_Forwarding_EN;
    always @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            EXE_src1 <= 0;
            EXE_src2 <= 0;
            EXE_Forwarding_EN <= 0;
        end
        else begin
            EXE_src1 <= ID_src1;
            EXE_src2 <= ID_src2;
            EXE_Forwarding_EN <= Forwarding_EN && !hazard;
        end
    end

    wire [1:0] Sel_Src1, Sel_Src2;
    Forwarding_Unit fu(.Forwarding_EN(EXE_Forwarding_EN),
        .src1(EXE_src1), .src2(EXE_src2),
        .MEM_Dest(MEM_Dest), .MEM_WB_EN(MEM_WB_EN && !MEM_MEM_R_EN),
        .WB_Dest(WB_Dest), .WB_WB_EN(WB_WB_EN),
        .Sel_Src1(Sel_Src1), .Sel_Src2(Sel_Src2));

    wire [31:0] Forwarded_Rn = (Sel_Src1 == 2'b01) ? MEM_ALU_res :
                               (Sel_Src1 == 2'b10) ? WB_Value : EXE_Val_Rn;
    // EXE sends this value to both Val2Generator and the store-data register.
    wire [31:0] Forwarded_Rm = (Sel_Src2 == 2'b01) ? MEM_ALU_res :
                               (Sel_Src2 == 2'b10) ? WB_Value : EXE_Val_Rm;

    EXE_Stage exe_stage(.clk(clk), .rst(rst),
        .PC_in(EXE_pc), .Instruction_in(EXE_instruction),
        .WB_EN_in(EXE_WB_EN), .MEM_R_EN_in(EXE_MEM_R_EN), .MEM_W_EN_in(EXE_MEM_W_EN),
        .S(EXE_S), .EXE_CMD(EXE_EXE_CMD),
        .Val_Rn(Forwarded_Rn), .Val_Rm_in(Forwarded_Rm), .imm(EXE_imm),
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

    // ------------------------- MEM -------------------------
    wire        mem_WB_EN, mem_MEM_R_EN;
    wire [31:0] mem_ALU_res;
    wire [3:0]  mem_Dest;
    wire [31:0] WB_ALU_res, WB_Mem_res;
    wire [3:0]  wb_reg_Dest;
    wire        wb_reg_WB_EN;

    MEM_Stage mem_stage(.clk(clk), .rst(rst), .PC_in(MEM_pc), .Instruction_in(MEM_instruction),
        .PC(mem_pc_pass), .Instruction(mem_inst_pass),
        .WB_EN_in(MEM_WB_EN), .MEM_R_EN_in(MEM_MEM_R_EN), .MEM_W_EN(MEM_MEM_W_EN),
        .ALU_res_in(MEM_ALU_res), .Val_Rm(MEM_Val_Rm), .Dest_in(MEM_Dest),
        .WB_EN(mem_WB_EN), .MEM_R_EN(mem_MEM_R_EN),
        .ALU_res(mem_ALU_res), .Mem_res(MEM_Mem_res), .Dest(mem_Dest));

    MEM_Stage_Reg mem_wb(.clk(clk), .rst(rst), .PC_in(mem_pc_pass), .Instruction_in(mem_inst_pass),
        .PC(WB_pc), .Instruction(WB_instruction),
        .WB_EN_in(mem_WB_EN), .MEM_R_EN_in(mem_MEM_R_EN),
        .ALU_res_in(mem_ALU_res), .Mem_res_in(MEM_Mem_res), .Dest_in(mem_Dest),
        .WB_EN(wb_reg_WB_EN), .MEM_R_EN(WB_MEM_R_EN),
        .ALU_res(WB_ALU_res), .Mem_res(WB_Mem_res), .Dest(wb_reg_Dest));

    // ------------------------- WB -------------------------
    WB_Stage wb_stage(.clk(clk), .rst(rst), .PC_in(WB_pc), .Instruction_in(WB_instruction),
        .PC(wb_pc_pass), .Instruction(wb_inst_pass),
        .WB_EN_in(wb_reg_WB_EN), .MEM_R_EN(WB_MEM_R_EN),
        .ALU_res(WB_ALU_res), .Mem_res(WB_Mem_res), .Dest_in(wb_reg_Dest),
        .WB_EN(WB_WB_EN), .WB_Value(WB_Value), .WB_Dest(WB_Dest));

    // ------------------------- Hazard Detection Unit -------------------------
    // ID sources vs. destinations in EXE (ID/EXE reg) and MEM (EXE/MEM reg)
    Hazard_Detection_Unit_CA6 hdu(
        .Forwarding_EN(Forwarding_EN), .EXE_MEM_R_EN(EXE_MEM_R_EN),
        .ID_instruction(ID_instruction),
        .src1(ID_src1), .src2(ID_src2), .Two_src(ID_Two_src),
        .EXE_Dest(EXE_Dest), .EXE_WB_EN(EXE_WB_EN),
        .MEM_Dest(MEM_Dest), .MEM_WB_EN(MEM_WB_EN),
        .hazard_detected(Hazard_Detected));

endmodule
