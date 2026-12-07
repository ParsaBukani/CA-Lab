`timescale 1ns/1ps
// 4-bit status register SR = {Z, C, N, V}.
// Loaded from the ALU status bits only when S (status update) is set.
// Works on the FALLING edge so the instruction in ID sees the new flags
// in the same cycle.
module StatusRegister(
    input            clk, rst,
    input            S,
    input      [3:0] status_in,
    output reg [3:0] SR
);
    always @(negedge clk, posedge rst) begin
        if (rst)
            SR <= 4'b0000;
        else if (S)
            SR <= status_in;
    end
endmodule
