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

    // Pipeline PCs carry instruction address + 1, matching appendix line numbers.
    integer cycles = 0, stalls = 0, branches = 0, k;
    integer first_halt_fetch = 0, first_halt_execute = 0;
    reg [31:0] expected [0:6];
    reg [46:0] result_valid = 0, result_seen = 0;
    reg [3:0] result_reg [1:47];
    reg [31:0] result_value [1:47];
    reg [6:0] stores_seen = 0;
    reg [2:0] flags_seen = 0;
    reg skipped_eq_seen = 0;
    reg [31:0] initial_memory [0:6];

    task expect_result(input integer line_no, input [3:0] dest,
                       input [31:0] value);
        begin
            result_valid[line_no-1] = 1;
            result_reg[line_no] = dest;
            result_value[line_no] = value;
        end
    endtask

    task check_register(input integer r, input [31:0] got);
        begin
            if (got !== expected[r] || got !== dut.id_stage.rf.regs[r])
                $fatal(1, "R%0d = %0d; expected %0d, regfile %0d", r,
                       $signed(got), $signed(expected[r]),
                       $signed(dut.id_stage.rf.regs[r]));
            $display("ok   R%0d = %0d", r, $signed(got));
        end
    endtask

    // Check actual writeback and registered flags after falling-edge updates.
    always @(negedge clk) if (!rst) begin
        #1;
        // The inherited zero-word fill decodes as ANDEQ R0,R0,R0 when Z=1.
        // It is an identity operation, not an appendix instruction.
        if (WB_WB_EN && dut.WB_instruction != 32'd0) begin
            if (dut.WB_pc < 1 || dut.WB_pc > 47)
                $fatal(1, "Unexpected writeback PC %0d", dut.WB_pc);
            if (dut.WB_pc == 15)
                $fatal(1, "ADDEQ executed despite TST setting Z=0");
            if (result_valid[dut.WB_pc-1]) begin
                if (WB_Dest !== result_reg[dut.WB_pc] ||
                    WB_Value !== result_value[dut.WB_pc] ||
                    dut.id_stage.rf.regs[result_reg[dut.WB_pc]] !== result_value[dut.WB_pc])
                    $fatal(1, "PDF line %0d: R%0d = %0d, expected R%0d = %0d",
                           dut.WB_pc, WB_Dest, $signed(WB_Value),
                           result_reg[dut.WB_pc], $signed(result_value[dut.WB_pc]));
                result_seen[dut.WB_pc-1] = 1;
            end
        end
        if (S) begin
            case (EXE_pc)
                4: begin
                    if (SR !== 4'b0110) $fatal(1, "ADDS flags: %b", SR);
                    flags_seen[0] = 1;
                end
                12: begin
                    if (SR !== 4'b0101) $fatal(1, "PDF CMP: expected C=V=1, N=Z=0; got %b", SR);
                    flags_seen[1] = 1;
                end
                14: begin
                    if (SR !== 4'b0010) $fatal(1, "PDF TST: expected N=1, Z=C=V=0; got %b", SR);
                    flags_seen[2] = 1;
                end
            endcase
        end
        if (EXE_pc == 15) begin
            if ({WB_EN, MEM_R_EN, MEM_W_EN, B, S, EXE_CMD} !== 9'b0)
                $fatal(1, "ADDEQ controls were not suppressed");
            skipped_eq_seen = 1;
        end
        for (integer r = 0; r < 7; r = r + 1)
            if (dut.reg_dbg.regs[r] !== dut.id_stage.rf.regs[r])
                $fatal(1, "ILA mirror differs from R%0d", r);
    end

    // Capture values before the edge; inspect held registers and bubbles after it.
    reg saved_stall, saved_branch, saved_store;
    reg [31:0] saved_if_pc, saved_id_pc, saved_id_instruction, saved_target;
    reg [31:0] saved_address, saved_data;
    integer saved_line, slot;
    always @(posedge clk) if (!rst) begin
        cycles = cycles + 1;
        if (Hazard_Detected) stalls = stalls + 1;
        if (B) branches = branches + 1;
        saved_stall = Hazard_Detected;
        saved_branch = B;
        saved_if_pc = IF_pc;
        saved_id_pc = ID_pc;
        saved_id_instruction = dut.ID_instruction;
        saved_target = Branch_address;
        saved_store = dut.MEM_MEM_W_EN;
        saved_address = dut.MEM_ALU_res;
        saved_data = dut.MEM_Val_Rm;
        saved_line = dut.MEM_pc;
        if (saved_stall &&
            {dut.id_WB_EN, dut.id_MEM_R_EN, dut.id_MEM_W_EN,
             dut.id_B, dut.id_S, dut.id_EXE_CMD} !== 9'b0)
            $fatal(1, "Hazard did not zero ID controls");
        #1;
        if (IF_pc == 47 && first_halt_fetch == 0) first_halt_fetch = cycles;
        if (B && EXE_pc == 47 && first_halt_execute == 0) first_halt_execute = cycles;
        if (saved_branch) begin
            if (IF_pc !== saved_target + 32'd1 || ID_pc !== 0 ||
                dut.ID_instruction !== 0 || EXE_pc !== 0 || dut.EXE_instruction !== 0 ||
                {WB_EN, MEM_R_EN, MEM_W_EN, B, S, EXE_CMD} !== 9'b0)
                $fatal(1, "Taken branch did not redirect PC and flush IF/ID and ID/EXE");
        end else if (saved_stall) begin
            if (IF_pc !== saved_if_pc || ID_pc !== saved_id_pc ||
                dut.ID_instruction !== saved_id_instruction)
                $fatal(1, "Hazard did not freeze PC and IF/ID");
            if ({WB_EN, MEM_R_EN, MEM_W_EN, B, S, EXE_CMD} !== 9'b0)
                $fatal(1, "Hazard did not inject an EXE bubble");
        end
        if (saved_store) begin
            slot = saved_address & 63; // CA5 MEM_Stage uses ALU_res[5:0].
            if (dut.mem_stage.data_mem.mem[slot] !== saved_data)
                $fatal(1, "Store failed at word address %0d", saved_address);
            if (saved_line >= 17 && saved_line <= 25) begin
                case (saved_line)
                    17: slot = 0;
                    19: slot = 1;
                    20: slot = 2;
                    21: slot = 3;
                    22: slot = 4;
                    23: slot = 5;
                    25: slot = 6;
                    default: $fatal(1, "Unexpected store at PDF line %0d", saved_line);
                endcase
                if (saved_address !== 32'd1024 + slot || saved_data !== initial_memory[slot])
                    $fatal(1, "PDF line %0d: MEM[%0d] = %0d, expected MEM[%0d] = %0d",
                           saved_line, saved_address, $signed(saved_data),
                           1024 + slot, $signed(initial_memory[slot]));
                stores_seen[slot] = 1;
            end
        end
    end

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("ARM_tb.vcd"); $dumpvars(0, ARM_tb); end
        // Constants transcribed from 01-ARM.pdf, pages 16-17.
        expect_result(1,  0, 20);
        expect_result(2,  1, 4096);
        expect_result(3,  2, 32'hC0000000);
        expect_result(4,  3, 32'h80000000);
        expect_result(5,  4, 41);
        expect_result(6,  5, -32'sd123);
        expect_result(7,  6, 10);
        expect_result(8,  7, -32'sd123);
        expect_result(9,  8, 32'h80000000);
        expect_result(10, 9, -32'sd11);
        expect_result(11, 10, -32'sd84);
        expect_result(13, 1, 8192);
        expect_result(16, 0, 1024);
        expect_result(18, 11, 8192);
        expect_result(24, 10, 32'hC0000000);
        expect_result(26, 1, 4);
        expect_result(27, 2, 0);
        expect_result(28, 3, 0);
        expect_result(41, 1, 32'h80000000);
        expect_result(42, 2, 32'hC0000000);
        expect_result(43, 3, 41);
        expect_result(44, 4, 8192);
        expect_result(45, 5, -32'sd123);
        expect_result(46, 6, 10);
        initial_memory[0] = 8192; initial_memory[1] = 32'hC0000000;
        initial_memory[2] = 32'h80000000; initial_memory[3] = 41;
        initial_memory[4] = -32'sd123; initial_memory[5] = 10;
        initial_memory[6] = -32'sd123;
        expected[0] = 1024; expected[1] = 32'h80000000;
        expected[2] = 32'hC0000000; expected[3] = 41;
        expected[4] = 8192; expected[5] = -32'sd123; expected[6] = 10;
        repeat (2) @(negedge clk);
        #1 rst = 0; // avoid racing falling-edge reset/writeback logic
        wait (B && EXE_pc == 47 && Branch_address == 46);
        repeat (6) @(negedge clk);
        #2; // allow the final falling-edge writes and monitors to finish
        if (result_seen !== result_valid || stores_seen !== 7'h7f ||
            flags_seen !== 3'b111 || !skipped_eq_seen || stalls == 0 || branches == 0)
            $fatal(1, "Missing benchmark result, flag, store, condition or hazard coverage");
        $display("cycles = %0d, hazard (stall) cycles = %0d", cycles, stalls);
        $display("first halt fetch cycle = %0d, first halt EXE cycle = %0d",
                 first_halt_fetch, first_halt_execute);
        check_register(0, R0); check_register(1, R1); check_register(2, R2);
        check_register(3, R3); check_register(4, R4); check_register(5, R5); check_register(6, R6);
        for (k = 0; k < 6; k = k + 1)
            if (dut.mem_stage.data_mem.mem[k] !== expected[k+1])
                $fatal(1, "Final MEM[%0d] does not match PDF", 1024 + k);
        if (dut.mem_stage.data_mem.mem[6] !== -32'sd123)
            $fatal(1, "Final MEM[1030] should remain -123");
        $display("PASS: PDF intermediate/final results, flags, memory, stalls, bubbles and flushes");
        $finish;
    end

    initial begin #200000; $fatal(1, "TIMEOUT: benchmark did not complete"); end
endmodule
