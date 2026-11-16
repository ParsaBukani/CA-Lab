`timescale 1ns/1ps
module ARM_FPGA_wrapper(input clk, key1);
    wire deb_out, rst;
    wire [31:0] IF_pc, IF_instruction, ID_pc, ID_instruction;
    wire [31:0] EXE_pc, EXE_instruction, MEM_pc, MEM_instruction;
    wire [31:0] WB_pc, WB_instruction;

    wire        ID_Two_src;
    wire [3:0]  ID_src1, ID_src2;
    wire        EXE_WB_EN, EXE_MEM_R_EN, EXE_MEM_W_EN, EXE_B, EXE_S, EXE_imm;
    wire [3:0]  EXE_EXE_CMD, EXE_Dest;
    wire [31:0] EXE_Val_Rn, EXE_Val_Rm;
    wire [11:0] EXE_Shift_operand;
    wire [23:0] EXE_Signed_imm_24;
    wire [31:0] EXE_ALU_res, EXE_Branch_address, MEM_ALU_res, MEM_Val_Rm;
    wire [3:0]  EXE_status_bits, SR, MEM_Dest;
    wire        MEM_WB_EN, MEM_MEM_R_EN, MEM_MEM_W_EN;
    // ---- CA5 ----
    wire        Hazard_Detected, freeze, WB_WB_EN, WB_MEM_R_EN;
    wire [31:0] MEM_Mem_res, WB_Value;
    wire [3:0]  WB_Dest;
    wire [31:0] R0, R1, R2, R3, R4, R5, R6;

    debouncer deb_inst(.SIGNAL_I(key1), .CLK_I(clk), .SIGNAL_O(deb_out));
    assign rst = ~deb_out;

    ARM ARM_inst(.clk(clk), .rst(rst),
        .IF_pc(IF_pc), .IF_instruction(IF_instruction),
        .ID_pc(ID_pc), .ID_instruction(ID_instruction),
        .EXE_pc(EXE_pc), .EXE_instruction(EXE_instruction),
        .MEM_pc(MEM_pc), .MEM_instruction(MEM_instruction),
        .WB_pc(WB_pc), .WB_instruction(WB_instruction),
        .ID_Two_src(ID_Two_src), .ID_src1(ID_src1), .ID_src2(ID_src2),
        .EXE_WB_EN(EXE_WB_EN), .EXE_MEM_R_EN(EXE_MEM_R_EN), .EXE_MEM_W_EN(EXE_MEM_W_EN),
        .EXE_B(EXE_B), .EXE_S(EXE_S), .EXE_imm(EXE_imm),
        .EXE_EXE_CMD(EXE_EXE_CMD), .EXE_Dest(EXE_Dest),
        .EXE_Val_Rn(EXE_Val_Rn), .EXE_Val_Rm(EXE_Val_Rm),
        .EXE_Shift_operand(EXE_Shift_operand), .EXE_Signed_imm_24(EXE_Signed_imm_24),
        .EXE_ALU_res(EXE_ALU_res), .EXE_Branch_address(EXE_Branch_address),
        .EXE_status_bits(EXE_status_bits), .SR(SR),
        .MEM_WB_EN(MEM_WB_EN), .MEM_MEM_R_EN(MEM_MEM_R_EN), .MEM_MEM_W_EN(MEM_MEM_W_EN),
        .MEM_ALU_res(MEM_ALU_res), .MEM_Val_Rm(MEM_Val_Rm), .MEM_Dest(MEM_Dest),
        .Hazard_Detected(Hazard_Detected), .freeze_out(freeze),
        .MEM_Mem_res(MEM_Mem_res),
        .WB_WB_EN(WB_WB_EN), .WB_MEM_R_EN(WB_MEM_R_EN),
        .WB_Value(WB_Value), .WB_Dest(WB_Dest),
        .R0(R0), .R1(R1), .R2(R2), .R3(R3), .R4(R4), .R5(R5), .R6(R6));

    // ILA must be re-customised to 50 probes (widths listed in the comments)
    ila_0 ila_inst(.clk(clk),
        .probe0(rst),                 // 1
        .probe1(IF_pc),               // 32
        .probe2(ID_pc),               // 32
        .probe3(EXE_pc),              // 32
        .probe4(MEM_pc),              // 32
        .probe5(WB_pc),               // 32
        .probe6(IF_instruction),      // 32
        .probe7(ID_instruction),      // 32
        .probe8(EXE_instruction),     // 32
        .probe9(MEM_instruction),     // 32
        .probe10(WB_instruction),     // 32
        .probe11(EXE_B),              // 1
        .probe12(EXE_S),              // 1
        .probe13(EXE_imm),            // 1
        .probe14(EXE_WB_EN),          // 1
        .probe15(ID_Two_src),         // 1
        .probe16(EXE_MEM_W_EN),       // 1
        .probe17(EXE_MEM_R_EN),       // 1
        .probe18(EXE_Dest),           // 4
        .probe19(EXE_EXE_CMD),        // 4
        .probe20(ID_src1),            // 4
        .probe21(ID_src2),            // 4
        .probe22(EXE_Shift_operand),  // 12
        .probe23(EXE_Signed_imm_24),  // 24
        .probe24(EXE_Val_Rn),         // 32
        .probe25(EXE_Val_Rm),         // 32
        // ---- EXE stage (session 3) ----
        .probe26(SR),                 // 4   status register {Z,C,N,V}
        .probe27(EXE_status_bits),    // 4   ALU flags
        .probe28(EXE_ALU_res),        // 32
        .probe29(EXE_Branch_address), // 32
        .probe30(MEM_WB_EN),          // 1
        .probe31(MEM_MEM_R_EN),       // 1
        .probe32(MEM_MEM_W_EN),       // 1
        .probe33(MEM_ALU_res),        // 32
        .probe34(MEM_Val_Rm),         // 32
        .probe35(MEM_Dest),           // 4
        // ---- MEM / WB / hazard (session 4, CA5) ----
        .probe36(Hazard_Detected),    // 1
        .probe37(freeze),             // 1
        .probe38(MEM_Mem_res),        // 32
        .probe39(WB_WB_EN),           // 1
        .probe40(WB_Value),           // 32
        .probe41(WB_Dest),            // 4
        .probe42(WB_MEM_R_EN),        // 1
        // ---- register file R0..R6 ----
        .probe43(R0),                 // 32
        .probe44(R1),                 // 32
        .probe45(R2),                 // 32
        .probe46(R3),                 // 32
        .probe47(R4),                 // 32
        .probe48(R5),                 // 32
        .probe49(R6));                // 32
endmodule
