`timescale 1ns/1ps
module ARM_tb;
    reg clk = 0;
    reg rst = 1;
    reg Forwarding_EN = 0;

    ARM dut (.clk(clk), .rst(rst), .Forwarding_EN(Forwarding_EN));
    always #5 clk = ~clk;

    integer cycles, stalls;
    integer ca5_cycles, ca5_stalls;

    task run_program;
        begin
            cycles = 0;
            stalls = 0;
            // Count rising edges up to and including the terminal B #-1 in WB.
            while (dut.WB_pc !== 32'd47 || dut.WB_instruction !== 32'heaffffff) begin
                @(posedge clk);
                if (dut.freeze) stalls = stalls + 1;
                cycles = cycles + 1;
                #1;
                if (cycles > 400) $fatal(1, "Timeout waiting for terminal branch");
            end
            $display("Forwarding_EN=%b  cycles=%0d  stalls=%0d", Forwarding_EN, cycles, stalls);
            if (dut.id_stage.rf.regs[0] !== 32'd1024       ||
                dut.id_stage.rf.regs[1] !== 32'h80000000   ||
                dut.id_stage.rf.regs[2] !== 32'hc0000000   ||
                dut.id_stage.rf.regs[3] !== 32'd41         ||
                dut.id_stage.rf.regs[4] !== 32'd8192       ||
                dut.id_stage.rf.regs[5] !== -32'sd123      ||
                dut.id_stage.rf.regs[6] !== 32'd10)
                $fatal(1, "Incorrect final R0..R6 with Forwarding_EN=%b", Forwarding_EN);
        end
    endtask

    initial begin
        #21 rst = 0;
        run_program;
        ca5_cycles = cycles;
        ca5_stalls = stalls;

        @(negedge clk);
        rst = 1;
        Forwarding_EN = 1;
        #21 rst = 0;
        run_program;
        if (stalls != 12 || cycles >= ca5_cycles || stalls >= ca5_stalls)
            $fatal(1, "Expected one LDR-to-CMP stall per inner iteration (4 x 3)");
        $display("PASS: both runs produced the expected R0..R6.");
        $finish;
    end
endmodule
