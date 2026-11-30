
`timescale 1ns/1ps

// Instruction Memory (Asynchronous ROM)
// Word-addressed, 32-bit instructions.
// All 47 words match 01-ARM.pdf, pages 16-17, bit for bit.
// PDF line numbers are 1-based; ROM addresses are 0-based.
// Replaces the Vivado dist_mem_gen_0 IP.

module Instruction_Memory(
    input  [31:0] addr,
    output reg [31:0] instruction
);

    always @(*) begin
        case (addr)
            32'd0  : instruction = 32'b11100011101000000000000000010100; // PDF 01: MOV R0 ,#20 //R0 = 20
            32'd1  : instruction = 32'b11100011101000000001101000000001; // PDF 02: MOV R1 ,#4096 //R1 = 4096
            32'd2  : instruction = 32'b11100011101000000010000100000011; // PDF 03: MOV R2 ,#0xC0000000 //R2 = -1073741824
            32'd3  : instruction = 32'b11100000100100100011000000000010; // PDF 04: ADDS R3 ,R2,R2 //R3 = -2147483648
            32'd4  : instruction = 32'b11100000101000000100000000000000; // PDF 05: ADC R4 ,R0,R0 //R4 = 41
            32'd5  : instruction = 32'b11100000010001000101000100000100; // PDF 06: SUB R5 ,R4,R4,LSL #2 //R5 = -123
            32'd6  : instruction = 32'b11100000110000000110000010100000; // PDF 07: SBC R6 ,R0,R0,LSR #1 //R6 = 10
            32'd7  : instruction = 32'b11100001100001010111000101000010; // PDF 08: ORR R7 ,R5,R2,ASR #2 //R7 = -123
            32'd8  : instruction = 32'b11100000000001111000000000000011; // PDF 09: AND R8 ,R7,R3 //R8 = -2147483648
            32'd9  : instruction = 32'b11100001111000001001000000000110; // PDF 10: MVN R9 ,R6 //R9 = -11
            32'd10 : instruction = 32'b11100000001001001010000000000101; // PDF 11: EOR R10,R4,R5 //R10 = -84
            32'd11 : instruction = 32'b11100001010110000000000000000110; // PDF 12: CMP R8 ,R6 //C = V = 1, N = Z = 0
            32'd12 : instruction = 32'b00010000100000010001000000000001; // PDF 13: ADDNE R1 ,R1,R1 //R1 = 8192
            32'd13 : instruction = 32'b11100001000110010000000000001000; // PDF 14: TST R9 ,R8 //N = 1, Z = C = V = 0
            32'd14 : instruction = 32'b00000000100000100010000000000010; // PDF 15: ADDEQ R2 ,R2,R2 //R2 = -1073741824
            32'd15 : instruction = 32'b11100011101000000000101100000001; // PDF 16: MOV R0 ,#1024 //R0 = 1024
            32'd16 : instruction = 32'b11100100100000000001000000000000; // PDF 17: STR R1 ,[R0],#0 //MEM[1024] = 8192
            32'd17 : instruction = 32'b11100100100100001011000000000000; // PDF 18: LDR R11,[R0],#0 //R11 = 8192
            32'd18 : instruction = 32'b11100100100000000010000000000001; // PDF 19: STR R2 ,[R0],#1 //MEM[1025] = -1073741824
            32'd19 : instruction = 32'b11100100100000000011000000000010; // PDF 20: STR R3 ,[R0],#2 //MEM[1026] = -2147483648
            32'd20 : instruction = 32'b11100100100000000100000000000011; // PDF 21: STR R4 ,[R0],#3 //MEM[1027] = 41
            32'd21 : instruction = 32'b11100100100000000101000000000100; // PDF 22: STR R5 ,[R0],#4 //MEM[1028] = -123
            32'd22 : instruction = 32'b11100100100000000110000000000101; // PDF 23: STR R6 ,[R0],#5 //MEM[1029] = 10
            32'd23 : instruction = 32'b11100100100100001010000000000001; // PDF 24: LDR R10,[R0],#1 //R10 = -1073741824
            32'd24 : instruction = 32'b11100100100000000111000000000110; // PDF 25: STR R7 ,[R0],#6 //MEM[1030] = -123
            32'd25 : instruction = 32'b11100011101000000001000000000100; // PDF 26: MOV R1 ,#4 //R1 = 4
            32'd26 : instruction = 32'b11100011101000000010000000000000; // PDF 27: MOV R2 ,#0 //R2 = 0
            32'd27 : instruction = 32'b11100011101000000011000000000000; // PDF 28: MOV R3 ,#0 //R3 = 0
            32'd28 : instruction = 32'b11100000100000000100000000000011; // PDF 29: ADD R4 ,R0,R3
            32'd29 : instruction = 32'b11100100100101000101000000000000; // PDF 30: LDR R5 ,[R4],#0
            32'd30 : instruction = 32'b11100100100101000110000000000001; // PDF 31: LDR R6 ,[R4],#1
            32'd31 : instruction = 32'b11100001010101010000000000000110; // PDF 32: CMP R5 ,R6
            32'd32 : instruction = 32'b11000100100001000110000000000000; // PDF 33: STRGT R6 ,[R4],#0
            32'd33 : instruction = 32'b11000100100001000101000000000001; // PDF 34: STRGT R5 ,[R4],#1
            32'd34 : instruction = 32'b11100010100000110011000000000001; // PDF 35: ADD R3 ,R3,#1
            32'd35 : instruction = 32'b11100011010100110000000000000011; // PDF 36: CMP R3 ,#3
            32'd36 : instruction = 32'b10111010111111111111111111110111; // PDF 37: BLT #-9
            32'd37 : instruction = 32'b11100010100000100010000000000001; // PDF 38: ADD R2 ,R2,#1
            32'd38 : instruction = 32'b11100001010100100000000000000001; // PDF 39: CMP R2 ,R1
            32'd39 : instruction = 32'b10111010111111111111111111110011; // PDF 40: BLT #-13
            32'd40 : instruction = 32'b11100100100100000001000000000000; // PDF 41: LDR R1 ,[R0],#0 //R1 = -2147483648
            32'd41 : instruction = 32'b11100100100100000010000000000001; // PDF 42: LDR R2 ,[R0],#1 //R2 = -1073741824
            32'd42 : instruction = 32'b11100100100100000011000000000010; // PDF 43: LDR R3 ,[R0],#2 //R3 = 41
            32'd43 : instruction = 32'b11100100100100000100000000000011; // PDF 44: LDR R4 ,[R0],#3 //R4 = 8192
            32'd44 : instruction = 32'b11100100100100000101000000000100; // PDF 45: LDR R5 ,[R0],#4 //R5 = -123
            32'd45 : instruction = 32'b11100100100100000110000000000101; // PDF 46: LDR R6 ,[R0],#5 //R6 = 10
            32'd46 : instruction = 32'b11101010111111111111111111111111; // PDF 47: B #-1

            default: instruction = 32'b0;
        endcase
    end

endmodule
