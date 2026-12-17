
module spectra16_writeback_stage (
    input wire clk,
    input wire rst,

    // MEM/WB pipeline input
    input wire [21:0] memwb_in,

    // Register file writeback interface
    output wire wb_valid,
    output wire wb_we,
    output wire [2:0] wb_wa,
    output wire [15:0] wb_wd,

    // Processor halt state
    output reg halted
);

    // Decode MEM/WB bundle
    wire valid;
    wire [15:0] writeback_data;
    wire [2:0] destination;
    wire reg_write;
    wire halt;

    assign valid = memwb_in[21];
    assign writeback_data = memwb_in[20:5];
    assign destination = memwb_in[4:2];
    assign reg_write = memwb_in[1];
    assign halt = memwb_in[0];

    // Valid instruction indicator
    assign wb_valid = valid && !rst;

    // Register write control
    assign wb_we =
        valid &&
        reg_write &&
        !rst &&
        !halted;

    assign wb_wa =
        wb_valid ? destination : 3'b000;

    assign wb_wd =
        wb_valid ? writeback_data : 16'h0000;

    // Halt state
    always @(posedge clk) begin

        if (rst)
            halted <= 1'b0;

        else if (valid && halt)
            halted <= 1'b1;

    end

endmodule
