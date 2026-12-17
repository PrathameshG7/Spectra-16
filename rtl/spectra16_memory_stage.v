
module spectra16_memory_stage (
    input wire clk,
    input wire rst,

    // EX/MEM input
    input wire [90:0] exmem_in,

    // MEM/WB pipeline controls
    input wire memwb_enable,
    input wire memwb_flush,

    // MEM/WB output
    output wire [21:0] memwb_out
);

    // Decode EX/MEM bundle
    wire valid;
    wire [15:0] alu_result;
    wire [15:0] store_data;
    wire [2:0] destination;

    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire mem_to_reg;
    wire halt;

    assign valid       = exmem_in[90];
    assign alu_result  = exmem_in[73:58];
    assign store_data  = exmem_in[57:42];
    assign destination = exmem_in[25:23];

    assign reg_write   = exmem_in[22];
    assign mem_read    = exmem_in[21];
    assign mem_write   = exmem_in[20];
    assign mem_to_reg  = exmem_in[19];
    assign halt        = exmem_in[17];

    // Data memory
    wire [15:0] memory_read_data;

    wire memory_write_enable;

    assign memory_write_enable =
        valid && mem_write && !rst;

    spectra16_data_memory data_mem (
        .clk(clk),
        .rst(rst),
        .write_enable(memory_write_enable),
        .address(alu_result[7:0]),
        .write_data(store_data),
        .read_data(memory_read_data)
    );

    // Select ALU result or memory data
    wire [15:0] writeback_data;

    assign writeback_data =
        mem_to_reg ? memory_read_data : alu_result;

    // 22-bit MEM/WB bundle
    //
    // [21]    Valid
    // [20:5]  Writeback data
    // [4:2]   Destination register
    // [1]     Register write enable
    // [0]     HALT

    wire [21:0] memwb_in;

    assign memwb_in = {
        valid,
        writeback_data,
        destination,
        valid && reg_write,
        valid && halt
    };

    // MEM/WB pipeline register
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
