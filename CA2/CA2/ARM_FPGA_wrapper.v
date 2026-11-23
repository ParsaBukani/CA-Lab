`timescale 1ns/1ps
module ARM_FPGA_wrapper(input clk, key1);
    wire deb_out;
    wire rst = ~deb_out;

    debouncer deb_inst(.SIGNAL_I(key1), .CLK_I(clk), .SIGNAL_O(deb_out));
    ARM ARM_inst(.clk(clk), .rst(rst));
endmodule
