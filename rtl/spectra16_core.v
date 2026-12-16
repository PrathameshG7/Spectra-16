
module spectra16_core (
    input wire clk,
    input wire rst,
    output wire [15:0] pc_out,
    output reg halted
);

    // Instruction and program counter
    wire [15:0] pc_value;
    wire [15:0] instruction;
    wire [3:0] opcode;

    assign opcode = instruction[15:12];
    assign pc_out = pc_value;

    // Register file connections
    reg [2:0] rf_ra1, rf_ra2;
    wire [15:0] rf_rd1, rf_rd2;

    reg rf_we;
    reg [2:0] rf_wa;
    reg [15:0] rf_wd;

    // ALU connections
    reg [2:0] alu_op;
    reg [15:0] alu_b;
    wire [15:0] alu_result;
    wire alu_zero;

    // Data memory
    reg data_we;
    wire [15:0] data_read;

    // Program control
    reg pc_redirect;
    reg [15:0] pc_redirect_addr;

    wire halt_instruction;
    wire [15:0] pc_plus_one;
    wire [15:0] branch_target;

    assign halt_instruction =
        (opcode == 4'hF) && instruction[0];

    assign pc_plus_one = pc_value + 16'd1;

    assign branch_target =
        pc_plus_one +
        {{10{instruction[5]}}, instruction[5:0]};

    // Program counter
    spectra16_pc pc_unit (
        .clk(clk),
        .rst(rst),
        .redirect(pc_redirect),
        .redirect_addr(pc_redirect_addr),
        .pc(pc_value)
    );

    // Instruction memory
    spectra16_instruction_memory instruction_mem (
        .address(pc_value[7:0]),
        .instruction(instruction)
    );

    // Register file
    spectra16_regfile reg_file (
        .clk(clk),
        .rst(rst),
        .we(rf_we),
        .wa(rf_wa),
        .wd(rf_wd),
        .ra1(rf_ra1),
        .rd1(rf_rd1),
        .ra2(rf_ra2),
        .rd2(rf_rd2)
    );

    // ALU
    spectra16_alu alu (
        .a(rf_rd1),
        .b(alu_b),
        .alu_op(alu_op),
        .y(alu_result),
        .zero(alu_zero)
    );

    // Data memory
    spectra16_data_memory data_mem (
        .clk(clk),
        .rst(rst),
        .write_enable(data_we),
        .address(alu_result[7:0]),
        .write_data(rf_rd2),
        .read_data(data_read)
    );

    // Select register addresses
    always @(*) begin

        rf_ra1 = 3'b000;
        rf_ra2 = 3'b000;

        case (opcode)

            4'h0: begin
                rf_ra1 = instruction[8:6];
                rf_ra2 = instruction[5:3];
            end

            4'h5, 4'h6: begin
                rf_ra1 = instruction[8:6];
                rf_ra2 = instruction[11:9];
            end

            4'h7, 4'h8: begin
                rf_ra1 = instruction[11:9];
                rf_ra2 = instruction[8:6];
            end

            default: begin
                rf_ra1 = 3'b000;
                rf_ra2 = 3'b000;
            end

        endcase

    end

    // ALU operation selection
    always @(*) begin

        alu_op = 3'b000;
        alu_b = rf_rd2;

        case (opcode)

            4'h0: begin
                alu_op = instruction[2:0];
                alu_b = rf_rd2;
            end

            4'h1: begin
                alu_op = 3'b000;
                alu_b = {{10{instruction[5]}},
                          instruction[5:0]};
            end

            4'h2: begin
                alu_op = 3'b010;
                alu_b = {10'b0, instruction[5:0]};
            end

            4'h3: begin
                alu_op = 3'b011;
                alu_b = {10'b0, instruction[5:0]};
            end

            4'h4: begin
                alu_op = 3'b100;
                alu_b = {10'b0, instruction[5:0]};
            end

            4'h5, 4'h6: begin
                alu_op = 3'b000;
                alu_b = {{10{instruction[5]}},
                          instruction[5:0]};
            end

            4'h7, 4'h8: begin
                alu_op = 3'b001;
                alu_b = rf_rd2;
            end

            default: begin
                alu_op = 3'b000;
                alu_b = rf_rd2;
            end

        endcase

    end

    // Writeback and memory control
    always @(*) begin

        rf_we = 1'b0;
        rf_wa = instruction[11:9];
        rf_wd = alu_result;

        data_we = 1'b0;

        if (!rst && !halted) begin

            case (opcode)

                4'h0, 4'h1, 4'h2, 4'h3, 4'h4: begin
                    rf_we = 1'b1;
                    rf_wd = alu_result;
                end

                4'h5: begin
                    rf_we = 1'b1;
                    rf_wd = data_read;
                end

                4'h6: begin
                    data_we = 1'b1;
                end

                4'hA: begin
                    rf_we = 1'b1;
                    rf_wd = {instruction[8:0], 7'b0};
                end

                4'hB: begin
                    rf_we = 1'b1;
                    rf_wa = 3'd6;
                    rf_wd = pc_plus_one;
                end

                default: begin
                    rf_we = 1'b0;
                    data_we = 1'b0;
                end

            endcase

        end

    end

    // Branch, jump and halt control
    always @(*) begin

        pc_redirect = 1'b0;
        pc_redirect_addr = pc_plus_one;

        if (halted || halt_instruction) begin

            pc_redirect = 1'b1;
            pc_redirect_addr = pc_value;

        end

        else if (opcode == 4'h9 || opcode == 4'hB) begin

            pc_redirect = 1'b1;
            pc_redirect_addr = {4'b0000,
                                instruction[11:0]};

        end

        else if (
            (opcode == 4'h7) &&
            (rf_rd1 == rf_rd2)
        ) begin

            pc_redirect = 1'b1;
            pc_redirect_addr = branch_target;

        end

        else if (
            (opcode == 4'h8) &&
            (rf_rd1 != rf_rd2)
        ) begin

            pc_redirect = 1'b1;
            pc_redirect_addr = branch_target;

        end

    end

    // Halt state
    always @(posedge clk) begin

        if (rst)
            halted <= 1'b0;

        else if (halt_instruction)
            halted <= 1'b1;

    end

endmodule
