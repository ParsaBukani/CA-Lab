`timescale 1ns/1ps
module ARM_FPGA_wrapper(input clk, key1);
    wire deb_out, rst;
    wire [31:0] IF_pc, IF_instruction, ID_pc, ID_instruction;
    wire [31:0] EXE_pc, EXE_instruction, MEM_pc, MEM_instruction;
    wire [31:0] WB_pc, WB_instruction;
    debouncer deb_inst(.SIGNAL_I(key1), .CLK_I(clk), .SIGNAL_O(deb_out));
    assign rst = ~deb_out;
    ARM ARM_inst(.clk(clk), .rst(rst),
        .IF_pc(IF_pc), .IF_instruction(IF_instruction),
        .ID_pc(ID_pc), .ID_instruction(ID_instruction),
        .EXE_pc(EXE_pc), .EXE_instruction(EXE_instruction),
        .MEM_pc(MEM_pc), .MEM_instruction(MEM_instruction),
        .WB_pc(WB_pc), .WB_instruction(WB_instruction));
    ila_0 ila_inst(.clk(clk), .probe0(rst),
        .probe1(IF_pc), .probe2(ID_pc), .probe3(EXE_pc),
        .probe4(MEM_pc), .probe5(WB_pc),
        .probe6(IF_instruction), .probe7(ID_instruction),
        .probe8(EXE_instruction), .probe9(MEM_instruction), .probe10(WB_instruction));
endmodule
