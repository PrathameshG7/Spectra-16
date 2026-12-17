
module spectra16_pipeline_core (
    input wire clk,
    input wire rst,

    output wire [15:0] pc_out,
    output wire halted
);

    // --------------------------------
    // IF: INSTRUCTION FETCH
    // --------------------------------

    wire [15:0] fetch_pc;

    wire ifid_valid;
    wire [15:0] ifid_pc_plus_one;
    wire [15:0] ifid_instruction;

    // --------------------------------
    // ID: INSTRUCTION DECODE
    // --------------------------------

    wire [103:0] idex_bundle;

    // --------------------------------
    // EX: EXECUTE
    // --------------------------------

    wire [90:0] exmem_bundle;

    wire branch_redirect;
    wire [15:0] branch_target;

    // --------------------------------
    // MEM: MEMORY ACCESS
    // --------------------------------

    wire [21:0] memwb_bundle;

    // --------------------------------
    // WB: WRITEBACK
    // --------------------------------

    wire wb_valid;
    wire wb_we;
    wire [2:0] wb_wa;
    wire [15:0] wb_wd;

    // Stop fetching after HALT reaches Execute.
    wire halt_in_ex;
    reg stop_fetch;

    assign halt_in_ex =
        idex_bundle[103] && idex_bundle[17];

    always @(posedge clk) begin
        if (rst)
            stop_fetch <= 1'b0;
        else if (halt_in_ex || halted)
            stop_fetch <= 1'b1;
    end

    assign pc_out = fetch_pc;

    // --------------------------------
    // STAGE 1: FETCH
    // --------------------------------

    spectra16_fetch_stage fetch_stage (
        .clk(clk),
        .rst(rst),

        .stall(stop_fetch || halted),
        .flush(branch_redirect || halt_in_ex),

        .redirect(branch_redirect),
        .redirect_addr(branch_target),

        .fetch_pc(fetch_pc),

        .ifid_valid(ifid_valid),
        .ifid_pc_plus_one(ifid_pc_plus_one),
        .ifid_instruction(ifid_instruction)
    );

    // --------------------------------
    // STAGE 2: DECODE
    // --------------------------------

    spectra16_decode_stage decode_stage (
        .clk(clk),
        .rst(rst),

        .ifid_valid(ifid_valid),
        .ifid_pc_plus_one(ifid_pc_plus_one),
        .instruction(ifid_instruction),

        .idex_enable(1'b1),
        .idex_flush(branch_redirect || halt_in_ex),

        .wb_we(wb_we),
        .wb_wa(wb_wa),
        .wb_wd(wb_wd),

        .idex_out(idex_bundle)
    );

    // --------------------------------
    // STAGE 3: EXECUTE
    // --------------------------------

    spectra16_execute_stage execute_stage (
        .clk(clk),
        .rst(rst),

        .idex_in(idex_bundle),

        .exmem_enable(1'b1),
        .exmem_flush(1'b0),

        .redirect(branch_redirect),
        .redirect_addr(branch_target),

        .exmem_out(exmem_bundle)
    );

    // --------------------------------
    // STAGE 4: MEMORY
    // --------------------------------

    spectra16_memory_stage memory_stage (
        .clk(clk),
        .rst(rst),

        .exmem_in(exmem_bundle),

        .memwb_enable(1'b1),
        .memwb_flush(1'b0),

        .memwb_out(memwb_bundle)
    );

    // --------------------------------
    // STAGE 5: WRITEBACK
    // --------------------------------

    spectra16_writeback_stage writeback_stage (
        .clk(clk),
        .rst(rst),

        .memwb_in(memwb_bundle),

        .wb_valid(wb_valid),
        .wb_we(wb_we),
        .wb_wa(wb_wa),
        .wb_wd(wb_wd),

        .halted(halted)
    );

endmodule
