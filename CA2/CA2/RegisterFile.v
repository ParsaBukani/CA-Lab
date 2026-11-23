`timescale 1ns/1ps
// 15 x 32-bit general purpose registers (R0..R14). R15 (PC) lives in IF stage.
// - 2 asynchronous read ports
// - 1 synchronous write port, written on the FALLING edge of clk
// - on reset every register is initialised with its own index (R_i = i)
    module RegisterFile(
    input         clk,
    input         rst,
    input  [3:0]  src_1,
    input  [3:0]  src_2,
    input  [3:0]  Dest_WB,
    input  [31:0] Result_WB,
    input         writeBackEn,
    output [31:0] reg_out_1,
    output [31:0] reg_out_2
);
    reg [31:0] regs [0:14];
    integer i;

    always @(negedge clk, posedge rst) begin
        if (rst) begin
            for (i = 0; i < 15; i = i + 1)
                regs[i] <= i;
        end
        else if (writeBackEn && Dest_WB != 4'd15)
            regs[Dest_WB] <= Result_WB;
    end

    // asynchronous reads (R15 is not in this file -> return 0)
    assign reg_out_1 = (src_1 == 4'd15) ? 32'd0 : regs[src_1];
    assign reg_out_2 = (src_2 == 4'd15) ? 32'd0 : regs[src_2];

`ifdef SYNTHESIS
    ila_0 ila_inst (
        .clk(clk),          // ILA sampling clock
        .probe0(rst),
        .probe1(clk),
        .probe2(regs[0]),
        .probe3(regs[1]),
        .probe4(regs[2]),
        .probe5(regs[3]),
        .probe6(regs[4]),
        .probe7(regs[5]),
        .probe8(regs[6])
    );
`endif




endmodule
