`timescale 1ns/1ps
module ARM_FPGA_wrapper(input clk, key1);
    wire deb_out;
    wire rst = ~deb_out;

    debouncer deb_inst(.SIGNAL_I(key1), .CLK_I(clk), .SIGNAL_O(deb_out));
    wire Forwarding_EN;
    vio_0 vio_inst(.clk(clk), .probe_out0(Forwarding_EN));
    ARM ARM_inst(.clk(clk), .rst(rst), .Forwarding_EN(Forwarding_EN));

    // ---- R0..R6 read directly from the register file (hierarchical access) ----
    wire [31:0] R0 = ARM_inst.id_stage.rf.regs[0];
    wire [31:0] R1 = ARM_inst.id_stage.rf.regs[1];
    wire [31:0] R2 = ARM_inst.id_stage.rf.regs[2];
    wire [31:0] R3 = ARM_inst.id_stage.rf.regs[3];
    wire [31:0] R4 = ARM_inst.id_stage.rf.regs[4];
    wire [31:0] R5 = ARM_inst.id_stage.rf.regs[5];
    wire [31:0] R6 = ARM_inst.id_stage.rf.regs[6];

    // ila_0: 9 probes (1, 1, 32 x 7), sampled on clk
    ila_0 ila_inst(.clk(clk),
        .probe0(rst),   // 1
        .probe1(clk),   // 1
        .probe2(R0),    // 32
        .probe3(R1),    // 32
        .probe4(R2),    // 32
        .probe5(R3),    // 32
        .probe6(R4),    // 32
        .probe7(R5),    // 32
        .probe8(R6));   // 32
endmodule
