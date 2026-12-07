`timescale 1ns/1ps
module Hazard_Detection_Unit_CA6(
    input        Forwarding_EN,
    input  [3:0] src1, src2,
    input        Two_src,
    input [31:0] ID_instruction,
    input  [3:0] EXE_Dest, MEM_Dest,
    input        EXE_MEM_R_EN, EXE_WB_EN, MEM_WB_EN,
    output       hazard_detected
);
    wire ca5_hazard;
    Hazard_Detection_Unit ca5_hdu(
        .src1(src1), .src2(src2), .Two_src(Two_src),
        .EXE_Dest(EXE_Dest), .EXE_WB_EN(EXE_WB_EN),
        .MEM_Dest(MEM_Dest), .MEM_WB_EN(MEM_WB_EN),
        .hazard_detected(ca5_hazard));

    // In forwarding mode, stall only for a register actually read after LDR.
    wire data_op = ID_instruction[27:26] == 2'b00;
    wire mem_op  = ID_instruction[27:26] == 2'b01;
    wire [3:0] opcode = ID_instruction[24:21];
    wire reads_src1 = mem_op || (data_op && opcode != 4'b1101 && opcode != 4'b1111);
    wire reads_src2 = (data_op && Two_src) || (mem_op && !ID_instruction[20]);
    wire load_use = EXE_MEM_R_EN && EXE_WB_EN && EXE_Dest != 4'd15 &&
                    ((reads_src1 && src1 == EXE_Dest) || (reads_src2 && src2 == EXE_Dest));

    assign hazard_detected = Forwarding_EN ? load_use : ca5_hazard;
endmodule
