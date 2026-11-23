`timescale 1ns/1ps
module ALU_tb;
    reg [31:0] a, b;
    reg [3:0] cmd;
    reg carry;
    wire [31:0] value;
    wire [3:0] flags;
    integer checks = 0;
    ALU dut(.Val1(a), .Val2(b), .EXE_CMD(cmd), .C_in(carry),
            .ALU_res(value), .status_bits(flags));

    task check(input [3:0] operation, input [31:0] lhs, rhs,
               input c, input [31:0] expected, input [3:0] expected_flags);
        begin
            cmd = operation; a = lhs; b = rhs; carry = c;
            #1;
            if (value !== expected || flags !== expected_flags)
                $fatal(1, "cmd=%b a=%h b=%h C=%b: value=%h flags=%b; expected %h %b",
                       cmd, a, b, carry, value, flags, expected, expected_flags);
            checks = checks + 1;
        end
    endtask

    initial begin
        // Flags are {Z,C,N,V}; subtraction C=1 means no unsigned borrow.
        check(4'b0101, 20, 10, 1, 10, 4'b0100); // PDF SBC
        check(4'b0101, 20, 10, 0, 9,  4'b0100); // borrow-in
        check(4'b0101, 0, 0, 0, 32'hffffffff, 4'b0010);
        check(4'b0101, 0, 0, 1, 0, 4'b1100);
        check(4'b0101, 0, 32'hffffffff, 0, 0, 4'b1000);
        check(4'b0101, 32'h80000000, 0, 0, 32'h7fffffff, 4'b0101);
        check(4'b0101, 32'h7fffffff, 32'hffffffff, 1, 32'h80000000, 4'b0011);
        check(4'b0100, 32'h80000000, 10, 0, 32'h7ffffff6, 4'b0101); // PDF CMP
        check(4'b0100, 5, 10, 0, -32'sd5, 4'b0010);
        check(4'b0100, 10, 10, 0, 0, 4'b1100);
        check(4'b0100, 32'h7fffffff, 32'hffffffff, 0, 32'h80000000, 4'b0011);
        $display("PASS: %0d ALU carry/borrow/overflow cases", checks);
        $finish;
    end
endmodule
