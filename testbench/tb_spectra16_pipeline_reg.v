
`timescale 1ns/1ps

module tb_spectra16_pipeline_reg;

    reg clk;
    reg rst;
    reg enable;
    reg flush;
    reg [15:0] data_in;

    wire [15:0] data_out;

    integer errors;

    spectra16_pipeline_reg #(
        .WIDTH(16)
    ) dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .flush(flush),
        .data_in(data_in),
        .data_out(data_out)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        enable = 0;
        flush = 0;
        data_in = 0;
        errors = 0;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        if (data_out !== 16'h0000)
            errors = errors + 1;

        // Load data
        @(negedge clk);
        enable = 1;
        data_in = 16'h1234;

        @(posedge clk);
        #1;

        if (data_out !== 16'h1234)
            errors = errors + 1;

        // Test stall
        @(negedge clk);
        enable = 0;
        data_in = 16'hFFFF;

        @(posedge clk);
        #1;

        if (data_out !== 16'h1234)
            errors = errors + 1;

        // Test flush
        @(negedge clk);
        flush = 1;

        @(posedge clk);
        #1;
        flush = 0;

        if (data_out !== 16'h0000)
            errors = errors + 1;

        if (errors == 0)
            $display("ALL PIPELINE REGISTER TESTS PASSED");
        else
            $display("PIPELINE REGISTER TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
