`timescale 1ns/1ps
// ALU (Table 5).  Status bits are produced as {Z, C, N, V}
// (the order the lab description asks for).
//  - N = res[31], Z = (res == 0)
//  - C, V are only meaningful for ADD/ADC/SUB/SBC, 0 for everything else
//  - C is bit 32 of the 33-bit add/subtract (for SUB it is the borrow),
//    matching the reference waveform
module ALU(
    input      [31:0] Val1,
    input      [31:0] Val2,
    input      [3:0]  EXE_CMD,
    input             C_in,           // carry flag from the status register
    output reg [31:0] ALU_res,
    output     [3:0]  status_bits     // {Z, C, N, V}
);
    localparam EX_MOV = 4'b0001, EX_MVN = 4'b1001, EX_ADD = 4'b0010,
               EX_ADC = 4'b0011, EX_SUB = 4'b0100, EX_SBC = 4'b0101,
               EX_AND = 4'b0110, EX_ORR = 4'b0111, EX_EOR = 4'b1000;

    // ~C taken as a 32-bit value, the same way the reference design does
    // (gives Val1 - Val2 + 1 when C = 0)
    wire [31:0] not_C = ~{31'd0, C_in};

    reg C, V;

    always @(*) begin
        C = 1'b0;
        V = 1'b0;
        case (EXE_CMD)
            EX_MOV: ALU_res = Val2;
            EX_MVN: ALU_res = ~Val2;

            EX_ADD: begin
                {C, ALU_res} = {1'b0, Val1} + {1'b0, Val2};
                V = (Val1[31] == Val2[31]) && (ALU_res[31] != Val1[31]);
            end
            EX_ADC: begin
                {C, ALU_res} = {1'b0, Val1} + {1'b0, Val2} + {32'd0, C_in};
                V = (Val1[31] == Val2[31]) && (ALU_res[31] != Val1[31]);
            end

            EX_SUB: begin
                {C, ALU_res} = {1'b0, Val1} - {1'b0, Val2};
                V = (Val1[31] != Val2[31]) && (ALU_res[31] != Val1[31]);
            end
            EX_SBC: begin
                {C, ALU_res} = {1'b0, Val1} - {1'b0, Val2} - {1'b0, not_C};
                V = (Val1[31] != Val2[31]) && (ALU_res[31] != Val1[31]);
            end

            EX_AND: ALU_res = Val1 & Val2;
            EX_ORR: ALU_res = Val1 | Val2;
            EX_EOR: ALU_res = Val1 ^ Val2;

            default: ALU_res = 32'd0;     // branch / no-op
        endcase
    end

    wire N = ALU_res[31];
    wire Z = (ALU_res == 32'd0);

    assign status_bits = {Z, C, N, V};
endmodule
