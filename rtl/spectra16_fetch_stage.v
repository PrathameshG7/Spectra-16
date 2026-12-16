
module spectra16_fetch_stage (
    input wire clk,
    input wire rst,

    input wire stall,
    input wire flush,

    input wire redirect,
    input wire [15:0] redirect_addr,

    output wire [15:0] fetch_pc,

    output wire ifid_valid,
    output wire [15:0] ifid_pc_plus_one,
    output wire [15:0] ifid_instruction
);

    reg [15:0] pc;

    wire [15:0] instruction;
    wire [15:0] pc_plus_one;

    wire [32:0] pipeline_in;
    wire [32:0] pipeline_out;

    assign pc_plus_one = pc + 16'd1;

    assign fetch_pc = pc;

    // Package instruction and PC information
    assign pipeline_in = {
        1'b1,
        pc_plus_one,
        instruction
    };

    // Update program counter
    always @(posedge clk) begin

        if (rst)
            pc <= 16'h0000;

        else if (!stall) begin

            if (redirect)
                pc <= redirect_addr;

            else
                pc <= pc_plus_one;

        end

    end

    // Instruction memory
    spectra16_instruction_memory instruction_mem (
        .address(pc[7:0]),
        .instruction(instruction)
    );

    // IF/ID pipeline boundary
    spectra16_pipeline_reg #(
        .WIDTH(33)
    ) ifid_register (
        .clk(clk),
        .rst(rst),
        .enable(!stall),
        .flush(flush),
        .data_in(pipeline_in),
        .data_out(pipeline_out)
    );

    // Extract pipeline information
    assign ifid_valid = pipeline_out[32];

    assign ifid_pc_plus_one = pipeline_out[31:16];

    assign ifid_instruction = pipeline_out[15:0];

endmodule
