`timescale 1ns/1ps

// SPECTRA-16 v0.1: 16-bit integer ALU.
// ALU operation codes match the R-type ISA function field.
module spectra16_alu (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire [2:0]  alu_op,
    output reg  [15:0] y,
    output wire        zero
);

    always @* begin
        case (alu_op)
            3'b000: y = a + b;                         // ADD
            3'b001: y = a - b;                         // SUB
            3'b010: y = a & b;                         // AND
            3'b011: y = a | b;                         // OR
            3'b100: y = a ^ b;                         // XOR
            3'b101: y = ($signed(a) < $signed(b)) ? 16'h0001 : 16'h0000; // SLT
            3'b110: y = a << b[3:0];                   // SLL
            3'b111: y = a >> b[3:0];                   // SRL
            default: y = 16'h0000;
        endcase
    end

    assign zero = (y == 16'h0000);

endmodule
