`timescale 1ns/1ps
// 00: ID/EXE register, 01: EXE/MEM ALU result, 10: MEM/WB write-back value.
module Forwarding_Unit(
    input        Forwarding_EN,
    input  [3:0] src1, src2,
    input  [3:0] MEM_Dest, WB_Dest,
    input        MEM_WB_EN, WB_WB_EN,
    output [1:0] Sel_Src1, Sel_Src2
);
    function [1:0] select_src;
        input [3:0] src, mem_dest, wb_dest;
        input enable, mem_write, wb_write;
        begin
            // The inherited register file ignores writes to R15.
            if (!enable || src == 4'd15)
                select_src = 2'b00;
            else if (mem_write && src == mem_dest)
                select_src = 2'b01;
            else if (wb_write && src == wb_dest)
                select_src = 2'b10;
            else
                select_src = 2'b00;
        end
    endfunction

    assign Sel_Src1 = select_src(src1, MEM_Dest, WB_Dest, Forwarding_EN, MEM_WB_EN, WB_WB_EN);
    assign Sel_Src2 = select_src(src2, MEM_Dest, WB_Dest, Forwarding_EN, MEM_WB_EN, WB_WB_EN);
endmodule
