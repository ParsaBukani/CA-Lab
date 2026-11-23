`timescale 1ns/1ps
module ARM_tb;
    reg clk = 0;
    reg rst = 1;
    wire [31:0] R0, R1, R2, R3, R4, R5, R6;
    integer errors = 0;

    ARM dut (.clk(clk), .rst(rst),
        .R0(R0), .R1(R1), .R2(R2), .R3(R3),
        .R4(R4), .R5(R5), .R6(R6));

    always #5 clk = ~clk;

    task check(input integer r, input [31:0] actual, expected);
        begin
            $display("R%0d: actual = %0d, expected = %0d", r,
                     $signed(actual), $signed(expected));
            if (actual !== expected) errors = errors + 1;
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("ARM_tb.vcd");
            $dumpvars(0, ARM_tb);
        end
        #21 rst = 0;
        // PDF line 47 is B #-1 at ROM address 46 (pipeline PC = 47).
        wait (dut.EXE_B && dut.EXE_pc == 47);
        repeat (6) @(negedge clk);
        #1; // let the last register writes settle

        // Final results from 01-ARM.pdf, pages 16-17.
        check(0, R0, 1024);
        check(1, R1, 32'h80000000);
        check(2, R2, 32'hC0000000);
        check(3, R3, 41);
        check(4, R4, 8192);
        check(5, R5, -32'sd123);
        check(6, R6, 10);
        if (errors != 0) $fatal(1, "FAIL: %0d incorrect registers", errors);
        $display("PASS: all final registers match the PDF");
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "TIMEOUT: program did not finish");
    end
endmodule
