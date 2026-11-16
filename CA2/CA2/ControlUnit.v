`timescale 1ns/1ps
// Control Unit: the ONLY module that looks at the op-code.
// Inputs : mode (instr[27:26]), opcode (instr[24:21]), S (instr[20])
// Outputs: EXE_CMD (ALU command, Table 5), MEM_R_EN, MEM_W_EN, WB_EN, B, S_out
module ControlUnit(
    input      [1:0] mode,
    input      [3:0] opcode,
    input            S,
    output reg [3:0] EXE_CMD,
    output reg       MEM_R_EN,
    output reg       MEM_W_EN,
    output reg       WB_EN,
    output reg       B,
    output reg       S_out
);
    // op-codes (Table 2)
    localparam OP_MOV = 4'b1101, OP_MVN = 4'b1111, OP_ADD = 4'b0100,
               OP_ADC = 4'b0101, OP_SUB = 4'b0010, OP_SBC = 4'b0110,
               OP_AND = 4'b0000, OP_ORR = 4'b1100, OP_EOR = 4'b0001,
               OP_CMP = 4'b1010, OP_TST = 4'b1000;

    // ALU commands (Table 5)
    localparam EX_MOV = 4'b0001, EX_MVN = 4'b1001, EX_ADD = 4'b0010,
               EX_ADC = 4'b0011, EX_SUB = 4'b0100, EX_SBC = 4'b0101,
               EX_AND = 4'b0110, EX_ORR = 4'b0111, EX_EOR = 4'b1000;

    always @(*) begin
        // defaults
        EXE_CMD  = 4'b0000;
        MEM_R_EN = 1'b0;
        MEM_W_EN = 1'b0;
        WB_EN    = 1'b0;
        B        = 1'b0;
        S_out    = 1'b0;

        case (mode)
            2'b00: begin                        // arithmetic / logic
                S_out = S;                      // status update = S bit
                WB_EN = 1'b1;
                case (opcode)
                    OP_MOV: EXE_CMD = EX_MOV;
                    OP_MVN: EXE_CMD = EX_MVN;
                    OP_ADD: EXE_CMD = EX_ADD;
                    OP_ADC: EXE_CMD = EX_ADC;
                    OP_SUB: EXE_CMD = EX_SUB;
                    OP_SBC: EXE_CMD = EX_SBC;
                    OP_AND: EXE_CMD = EX_AND;
                    OP_ORR: EXE_CMD = EX_ORR;
                    OP_EOR: EXE_CMD = EX_EOR;
                    OP_CMP: begin EXE_CMD = EX_SUB; WB_EN = 1'b0; end
                    OP_TST: begin EXE_CMD = EX_AND; WB_EN = 1'b0; end
                    default: begin EXE_CMD = 4'b0000; WB_EN = 1'b0; end
                endcase
            end

            2'b01: begin                        // memory (op-code 0100)
                EXE_CMD = EX_ADD;               // address = Rn + offset
                if (S) begin                    // LDR
                    MEM_R_EN = 1'b1;
                    WB_EN    = 1'b1;
                end
                else                            // STR
                    MEM_W_EN = 1'b1;
            end

            2'b10: begin                        // branch
                B = 1'b1;                       // EXE_CMD = don't care (0)
            end

            default: ;                          // mode 11: not implemented
        endcase
    end
endmodule
