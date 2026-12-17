
module spectra16_decode_stage (
    input wire clk,
    input wire rst,

    input wire ifid_valid,
    input wire [15:0] ifid_pc_plus_one,
    input wire [15:0] instruction,

    input wire idex_enable,
    input wire idex_flush,

    input wire wb_we,
    input wire [2:0] wb_wa,
    input wire [15:0] wb_wd,

    output wire [103:0] idex_out
);

    wire [3:0] opcode;
    assign opcode = instruction[15:12];

    reg [2:0] rs1_addr;
    reg [2:0] rs2_addr;
    reg [2:0] rd;

    wire [15:0] rs1_value;
    wire [15:0] rs2_value;

    wire [15:0] rf_rs1_value;
    wire [15:0] rf_rs2_value;

    reg [15:0] immediate;
    reg [2:0] alu_op;

    reg reg_write;
    reg mem_read;
    reg mem_write;
    reg branch_eq;
    reg branch_ne;
    reg jump;
    reg jal;
    reg alu_src_imm;
    reg mem_to_reg;
    reg halt;

    wire [103:0] idex_in;

    // --------------------------------
    // WRITEBACK-TO-DECODE FORWARDING
    // --------------------------------

    assign rs1_value =
        (wb_we && (wb_wa == rs1_addr))
        ? wb_wd : rf_rs1_value;

    assign rs2_value =
        (wb_we && (wb_wa == rs2_addr))
        ? wb_wd : rf_rs2_value;

    // --------------------------------
    // REGISTER FILE
    // --------------------------------

    spectra16_regfile registers (
        .clk(clk),
        .rst(rst),

        .we(wb_we),
        .wa(wb_wa),
        .wd(wb_wd),

        .ra1(rs1_addr),
        .rd1(rf_rs1_value),

        .ra2(rs2_addr),
        .rd2(rf_rs2_value)
    );

    // --------------------------------
    // INSTRUCTION DECODER
    // --------------------------------

    always @(*) begin

        rs1_addr = 0;
        rs2_addr = 0;
        rd = 0;

        immediate = 0;
        alu_op = 0;

        reg_write = 0;
        mem_read = 0;
        mem_write = 0;
        branch_eq = 0;
        branch_ne = 0;
        jump = 0;
        jal = 0;
        alu_src_imm = 0;
        mem_to_reg = 0;
        halt = 0;

        case (opcode)

            // R-type arithmetic
            4'h0: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];
                rs2_addr = instruction[5:3];
                alu_op = instruction[2:0];
                reg_write = 1;
            end

            // ADDI
            4'h1: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {
                    {10{instruction[5]}},
                    instruction[5:0]
                };

                alu_op = 3'b000;
                alu_src_imm = 1;
                reg_write = 1;
            end

            // ANDI
            4'h2: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {10'b0, instruction[5:0]};

                alu_op = 3'b010;
                alu_src_imm = 1;
                reg_write = 1;
            end

            // ORI
            4'h3: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {10'b0, instruction[5:0]};

                alu_op = 3'b011;
                alu_src_imm = 1;
                reg_write = 1;
            end

            // XORI
            4'h4: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {10'b0, instruction[5:0]};

                alu_op = 3'b100;
                alu_src_imm = 1;
                reg_write = 1;
            end

            // LD
            4'h5: begin
                rd = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {
                    {10{instruction[5]}},
                    instruction[5:0]
                };

                alu_src_imm = 1;
                mem_read = 1;
                mem_to_reg = 1;
                reg_write = 1;
            end

            // ST
            4'h6: begin
                rs2_addr = instruction[11:9];
                rs1_addr = instruction[8:6];

                immediate = {
                    {10{instruction[5]}},
                    instruction[5:0]
                };

                alu_src_imm = 1;
                mem_write = 1;
            end

            // BEQ
            4'h7: begin
                rs1_addr = instruction[11:9];
                rs2_addr = instruction[8:6];

                immediate = {
                    {10{instruction[5]}},
                    instruction[5:0]
                };

                branch_eq = 1;
            end

            // BNE
            4'h8: begin
                rs1_addr = instruction[11:9];
                rs2_addr = instruction[8:6];

                immediate = {
                    {10{instruction[5]}},
                    instruction[5:0]
                };

                branch_ne = 1;
            end

            // JUMP
            4'h9: begin
                jump = 1;
                immediate = {4'b0000, instruction[11:0]};
            end

            // LUI
            4'hA: begin
                rd = instruction[11:9];

                immediate = {instruction[8:0], 7'b0};

                alu_src_imm = 1;
                reg_write = 1;
            end

            // JAL
            4'hB: begin
                rd = 3'd6;
                jump = 1;
                jal = 1;
                reg_write = 1;

                immediate = {4'b0000, instruction[11:0]};
            end

            // HALT / NOP
            4'hF: begin
                if (instruction == 16'hF001)
                    halt = 1;
            end

            default: begin
            end

        endcase

        // Prevent invalid instructions from
        // changing processor state.
        if (!ifid_valid) begin

            reg_write = 0;
            mem_read = 0;
            mem_write = 0;
            branch_eq = 0;
            branch_ne = 0;
            jump = 0;
            jal = 0;
            halt = 0;

        end

    end

    // --------------------------------
    // ID/EX PIPELINE BUNDLE
    // --------------------------------

    assign idex_in = {
        ifid_valid,
        ifid_pc_plus_one,
        rs1_value,
        rs2_value,
        immediate,
        rd,
        rs1_addr,
        rs2_addr,
        alu_op,
        reg_write,
        mem_read,
        mem_write,
        branch_eq,
        branch_ne,
        jump,
        jal,
        alu_src_imm,
        mem_to_reg,
        halt,
        instruction,
        1'b0
    };

    // --------------------------------
    // ID/EX PIPELINE REGISTER
    // --------------------------------

    spectra16_pipeline_reg #(
        .WIDTH(104)
    ) id_ex_register (
        .clk(clk),
        .rst(rst),
        .enable(idex_enable),
        .flush(idex_flush),
        .data_in(idex_in),
        .data_out(idex_out)
    );

endmodule
