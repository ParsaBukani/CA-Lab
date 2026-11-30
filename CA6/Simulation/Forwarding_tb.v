`timescale 1ns/1ps
// Short pipeline test for dependencies that are hard to isolate in the sort ROM.
module Forwarding_tb;
    reg clk = 0;
    reg rst = 1;
    reg Forwarding_EN = 1;
    ARM dut (.clk(clk), .rst(rst), .Forwarding_EN(Forwarding_EN));
    always #5 clk = ~clk;

    // Substitute only the fetched instruction, keeping PC, stalls, and flushes live.
    reg [31:0] instruction;
    always @(*) begin
        case (dut.if_stage.PC_reg)
             0: instruction = 32'he3a01004; // MOV R1, #4
             1: instruction = 32'he2811003; // ADD R1, R1, #3
             2: instruction = 32'he0812001; // ADD R2, R1, R1
             3: instruction = 32'he4812001; // STR R2, [R1], #1
             4: instruction = 32'he4913001; // LDR R3, [R1], #1
             5: instruction = 32'he4813002; // STR R3, [R1], #2
             6: instruction = 32'he4914002; // LDR R4, [R1], #2
             7: instruction = 32'he2845002; // ADD R5, R4, #2
             8: instruction = 32'he4845001; // STR R5, [R4], #1
             9: instruction = 32'he4946001; // LDR R6, [R4], #1
            10: instruction = 32'he3a08006; // MOV R8, #6 (no dependency on R6)
            11: instruction = 32'he0869008; // ADD R9, R6, R8
            12: instruction = 32'heaffffff; // B #-1
            default: instruction = 0;
        endcase
    end

    integer stalls = 0;
    always @(posedge clk) begin
        if (!rst && dut.freeze) begin
            // Stage PCs carry the word address plus one.
            if (dut.ID_pc != 6 && dut.ID_pc != 8)
                $fatal(1, "Unexpected stall at ID PC %d", dut.ID_pc);
            stalls = stalls + 1;
        end
    end

    initial begin
        force dut.IF_instruction = instruction;
        #21 rst = 0;
        wait (dut.EXE_pc == 3);
        #1;
        if ({dut.Sel_Src1, dut.Sel_Src2} !== 4'b0101 || dut.EXE_ALU_res !== 14)
            $fatal(1, "Both operands must use the newer MEM write to R1");
        wait (dut.EXE_pc == 4);
        #1;
        if ({dut.Sel_Src1, dut.Sel_Src2} !== 4'b1001)
            $fatal(1, "STR needs its base from WB and its data from MEM");
        wait (dut.EXE_pc == 12);
        #1 Forwarding_EN = 0; // This ADD already issued with bypasses enabled.
        wait (dut.WB_pc == 13);
        #1;
        if (stalls != 2 || dut.id_stage.rf.regs[9] !== 22 ||
            dut.mem_stage.data_mem.mem[8] !== 14 ||
            dut.mem_stage.data_mem.mem[9] !== 14 ||
            dut.mem_stage.data_mem.mem[15] !== 16)
            $fatal(1, "Incorrect load-use stalls, store data, or mode transition");
        $display("PASS: MEM priority, independent operands, load-use, stores and mode change.");
        $finish;
    end

    initial #1000 $fatal(1, "Directed test timeout");
endmodule
