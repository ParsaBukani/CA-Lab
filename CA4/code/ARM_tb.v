`timescale 1ns/1ps

module ARM_tb;
    reg clk = 0;
    reg rst = 1;

    // ---- signals shown in the waveform (same order as the lab figure) ----
    wire        B, S, imm, WB_EN, Two_src, MEM_W_EN, MEM_R_EN;
    wire [3:0]  Dest, EXE_CMD, src_1, src_2;
    wire [11:0] Shift_operand;
    wire [23:0] Signed_imm_24;
    wire [31:0] Val_Rn, Val_Rm;
    wire [31:0] ALU_res, Branch_address;
    wire [3:0]  status_bits, SR;

    ARM dut (
        .clk(clk), .rst(rst),
        .ID_Two_src(Two_src), .ID_src1(src_1), .ID_src2(src_2),
        .EXE_WB_EN(WB_EN), .EXE_MEM_R_EN(MEM_R_EN), .EXE_MEM_W_EN(MEM_W_EN),
        .EXE_B(B), .EXE_S(S), .EXE_imm(imm),
        .EXE_EXE_CMD(EXE_CMD), .EXE_Dest(Dest),
        .EXE_Val_Rn(Val_Rn), .EXE_Val_Rm(Val_Rm),
        .EXE_Shift_operand(Shift_operand), .EXE_Signed_imm_24(Signed_imm_24),
        .EXE_ALU_res(ALU_res), .EXE_Branch_address(Branch_address),
        .EXE_status_bits(status_bits), .SR(SR)
    );

    always #5 clk = ~clk;      // 100 MHz clock

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;               // release reset
        repeat (55) @(negedge clk);
        $stop;                 // pause (keeps the waveform open in ModelSim)
    end
endmodule
