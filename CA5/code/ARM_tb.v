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
    // ---- CA5: MEM / WB / hazard ----
    wire        Hazard_Detected, freeze;
    wire        WB_WB_EN;
    wire [3:0]  WB_Dest;
    wire [31:0] WB_Value, IF_pc, ID_pc, EXE_pc;
    wire [31:0] R0, R1, R2, R3, R4, R5, R6;

    ARM dut (
        .clk(clk), .rst(rst),
        .ID_Two_src(Two_src), .ID_src1(src_1), .ID_src2(src_2),
        .EXE_WB_EN(WB_EN), .EXE_MEM_R_EN(MEM_R_EN), .EXE_MEM_W_EN(MEM_W_EN),
        .EXE_B(B), .EXE_S(S), .EXE_imm(imm),
        .EXE_EXE_CMD(EXE_CMD), .EXE_Dest(Dest),
        .EXE_Val_Rn(Val_Rn), .EXE_Val_Rm(Val_Rm),
        .EXE_Shift_operand(Shift_operand), .EXE_Signed_imm_24(Signed_imm_24),
        .EXE_ALU_res(ALU_res), .EXE_Branch_address(Branch_address),
        .EXE_status_bits(status_bits), .SR(SR),
        .IF_pc(IF_pc), .ID_pc(ID_pc), .EXE_pc(EXE_pc),
        .Hazard_Detected(Hazard_Detected), .freeze_out(freeze),
        .WB_WB_EN(WB_WB_EN), .WB_Value(WB_Value), .WB_Dest(WB_Dest),
        .R0(R0), .R1(R1), .R2(R2), .R3(R3), .R4(R4), .R5(R5), .R6(R6)
    );

    always #5 clk = ~clk;      // 100 MHz clock

    // ---- CA5 self-check: run the benchmark, then compare R0..R6 ----
    integer cycles = 0, stalls = 0, errors = 0, k;
    reg [31:0] expected [0:6];
    always @(posedge clk) if (!rst) begin
        cycles = cycles + 1;
        if (Hazard_Detected) stalls = stalls + 1;
    end

    task check(input integer r, input [31:0] got);
        begin
            if (got !== expected[r] || got !== dut.id_stage.rf.regs[r]) begin
                $display("FAIL R%0d = %0d (expected %0d, regfile %0d)", r, $signed(got),
                         $signed(expected[r]), $signed(dut.id_stage.rf.regs[r]));
                errors = errors + 1;
            end else
                $display("ok   R%0d = %0d", r, $signed(got));
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("ARM_tb.vcd"); $dumpvars(0, ARM_tb); end
        // expected benchmark results (sorted part: R1..R4)
        expected[0] = 32'd1024;      expected[1] = 32'h80000000;
        expected[2] = 32'hC0000000;  expected[3] = 32'd41;
        expected[4] = 32'd8192;      expected[5] = -32'sd123;
        expected[6] = 32'd10;
        repeat (2) @(negedge clk);
        rst = 0;               // release reset
        // wait until the final "B ." (address 46) loops and the pipeline drained
        wait (EXE_pc == 32'd47);
        repeat (6) @(negedge clk);
        $display("cycles = %0d, hazard (stall) cycles = %0d", cycles, stalls);
        check(0, R0); check(1, R1); check(2, R2); check(3, R3);
        check(4, R4); check(5, R5); check(6, R6);
        if (errors == 0) $display("PASS: R0..R6 match the benchmark");
        else             $display("FAILED: %0d register(s) wrong", errors);
        $stop;                 // pause (keeps the waveform open in ModelSim)
    end

    initial begin #200000 $display("TIMEOUT"); $stop; end
endmodule
