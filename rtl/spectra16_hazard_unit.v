
module spectra16_hazard_unit (

    input wire ifid_valid,
    input wire [15:0] ifid_instruction,

    input wire idex_valid,
    input wire idex_mem_read,
    input wire idex_reg_write,
    input wire [2:0] idex_rd,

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

            // R-type
            4'h0: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;

                rs1 = ifid_instruction[8:6];
                rs2 = ifid_instruction[5:3];
            end

            // Immediate instructions and LOAD
            4'h1, 4'h2, 4'h3,
            4'h4, 4'h5: begin
                uses_rs1 = 1'b1;
                rs1 = ifid_instruction[8:6];
            end

            // STORE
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

            // DOT8 reads two packed source registers.
            4'hC: begin
                uses_rs1 = 1'b1;
                uses_rs2 = 1'b1;

                rs1 = ifid_instruction[8:6];
                rs2 = ifid_instruction[5:3];
            end

            default: begin
                uses_rs1 = 1'b0;
                uses_rs2 = 1'b0;
            end

        endcase

    end

    // Detect dependencies on a load in Execute.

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

    assign flush_idex = stall_fetch;

endmodule
