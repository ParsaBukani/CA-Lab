`timescale 1ns / 1ps

module toggle ( input wire clk, input  wire key1, input  wire key2, output reg led1);

    initial led1 = 1'b0;
    always @(posedge clk) begin
        if (key1 == 1'b0)
            led1 <= 1'b0;
        else if (key2 == 1'b0)
            led1 <= 1'b1;
    end

endmodule