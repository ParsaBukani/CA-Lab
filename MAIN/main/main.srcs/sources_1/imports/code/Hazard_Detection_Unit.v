`timescale 1ns/1ps
// Hazard Detection Unit (CA5, Figure 2).
// Compares the source registers of the instruction in ID with the
// destinations of the instructions currently in EXE and MEM.
// Hazard = 1 (RAW) when:
//   (src1 == EXE_Dest) & EXE_WB_EN
//   (src2 == EXE_Dest) & EXE_WB_EN & Two_src
//   (src1 == MEM_Dest) & MEM_WB_EN
//   (src2 == MEM_Dest) & MEM_WB_EN & Two_src
module Hazard_Detection_Unit(
    input  [3:0] src1, src2,
    input        Two_src,
    input  [3:0] EXE_Dest,
    input        EXE_WB_EN,
    input  [3:0] MEM_Dest,
    input        MEM_WB_EN,
    output       hazard_detected
);
    wire exe_src1 = EXE_WB_EN && (src1 == EXE_Dest);
    wire exe_src2 = EXE_WB_EN && Two_src && (src2 == EXE_Dest);
    wire mem_src1 = MEM_WB_EN && (src1 == MEM_Dest);
    wire mem_src2 = MEM_WB_EN && Two_src && (src2 == MEM_Dest);

    assign hazard_detected = exe_src1 | exe_src2 | mem_src1 | mem_src2;
endmodule
