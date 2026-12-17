
module spectra16_pipeline_stages (
    input wire clk,
    input wire rst,

    // IF/ID boundary
    input wire ifid_enable,
    input wire ifid_flush,
    input wire [32:0] ifid_in,
    output wire [32:0] ifid_out,

    // ID/EX boundary
    input wire idex_enable,
    input wire idex_flush,
    input wire [103:0] idex_in,
    output wire [103:0] idex_out,

    // EX/MEM boundary
    input wire exmem_enable,
    input wire exmem_flush,
    input wire [90:0] exmem_in,
    output wire [90:0] exmem_out,

    // MEM/WB boundary
    input wire memwb_enable,
    input wire memwb_flush,
    input wire [21:0] memwb_in,
    output wire [21:0] memwb_out
);

    spectra16_pipeline_reg #(
        .WIDTH(33)
    ) if_id_register (
        .clk(clk),
        .rst(rst),
        .enable(ifid_enable),
        .flush(ifid_flush),
        .data_in(ifid_in),
        .data_out(ifid_out)
    );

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

    spectra16_pipeline_reg #(
        .WIDTH(91)
    ) ex_mem_register (
        .clk(clk),
        .rst(rst),
        .enable(exmem_enable),
        .flush(exmem_flush),
        .data_in(exmem_in),
        .data_out(exmem_out)
    );

    spectra16_pipeline_reg #(
        .WIDTH(22)
    ) mem_wb_register (
        .clk(clk),
        .rst(rst),
        .enable(memwb_enable),
        .flush(memwb_flush),
        .data_in(memwb_in),
        .data_out(memwb_out)
    );

endmodule
