
module spectra16_hazard_unit (

    // Instruction in Decode
    input wire ifid_valid,
    input wire [15:0] ifid_instruction,

    // Instruction in Execute
    input wire idex_valid,
    input wire idex_mem_read,
    input wire idex_reg_write,
    input wire [2:0] idex_rd,

    // Hazard controls
    output wire stall_fetch,
    output wire flush_idex
);

    wire [3:0] opcode;

    assign opcode = ifid_instruction[15:12];

    reg uses_rs1;
    reg uses_rs2;

    reg [2:0] rs1;
    reg [2:0] rs2;

    // Identify source registers used by each instruction.
    always @(*) begin

        uses_rs1 = 1'b0;
        uses_rs2 = 1'b0;

        rs1 = 3'b000;
        rs2 = 3'b000;

        case (opcode)

            // R-type: RD, RS1, RS2
            4'h0: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;

                rs1 = ifid_instruction[8:6];
                rs2 = ifid_instruction[5:3];
            end

            // I-type and LOAD: RS1
            4'h1, 4'h2, 4'h3,
            4'h4, 4'h5: begin

                uses_rs1 = 1'b1;
                rs1 = ifid_instruction[8:6];

            end

            // STORE: base register and store-data register
            4'h6: begin

                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;

                rs1 = ifid_instruction[8:6];
                rs2 = ifid_instruction[11:9];

            end

            // BEQ and BNE
            4'h7, 4'h8: begin

                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;

                rs1 = ifid_instruction[11:9];
                rs2 = ifid_instruction[8:6];

            end

            // Jump, LUI, NOP, HALT and others
            default: begin
                uses_rs1 = 1'b0;
                uses_rs2 = 1'b0;
            end

        endcase

    end

    // Detect a dependency on a load currently in EX.
    wire dependency_rs1;
    wire dependency_rs2;

    assign dependency_rs1 =
        uses_rs1 && (rs1 == idex_rd);

    assign dependency_rs2 =
        uses_rs2 && (rs2 == idex_rd);

    assign stall_fetch =
        ifid_valid &&
        idex_valid &&
        idex_mem_read &&
        idex_reg_write &&
        (dependency_rs1 || dependency_rs2);

    // Insert a bubble into ID/EX on a load-use hazard.
    assign flush_idex = stall_fetch;

endmodule
