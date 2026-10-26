`timescale 1ns/1ps

module ARM_tb;
    reg clk = 0;
    reg rst = 1;
    wire [31:0] pc;

    ARM dut (.clk(clk), .rst(rst));

    assign pc = dut.if_stage.PC_reg;

    always #5 clk = ~clk;

    initial begin
        @(negedge clk) rst = 0;
        repeat (5) @(negedge clk);
        rst = 1;
        @(negedge clk) rst = 0;
        repeat (3) @(negedge clk);
        $finish;
    end
endmodule