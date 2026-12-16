
`timescale 1ns/1ps

module tb_spectra16_pipeline_stages;

    reg clk;
    reg rst;

    reg ifid_enable, ifid_flush;
    reg idex_enable, idex_flush;
    reg exmem_enable, exmem_flush;
    reg memwb_enable, memwb_flush;

    reg [32:0] ifid_in;
    reg [103:0] idex_in;
    reg [90:0] exmem_in;
    reg [20:0] memwb_in;

    wire [32:0] ifid_out;
    wire [103:0] idex_out;
    wire [90:0] exmem_out;
    wire [20:0] memwb_out;

    integer errors;

    spectra16_pipeline_stages dut (
        .clk(clk),
        .rst(rst),

        .ifid_enable(ifid_enable),
        .ifid_flush(ifid_flush),
        .ifid_in(ifid_in),
        .ifid_out(ifid_out),

        .idex_enable(idex_enable),
        .idex_flush(idex_flush),
        .idex_in(idex_in),
        .idex_out(idex_out),

        .exmem_enable(exmem_enable),
        .exmem_flush(exmem_flush),
        .exmem_in(exmem_in),
        .exmem_out(exmem_out),

        .memwb_enable(memwb_enable),
        .memwb_flush(memwb_flush),
        .memwb_in(memwb_in),
        .memwb_out(memwb_out)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        errors = 0;

        ifid_enable = 0;
        ifid_flush = 0;
        idex_enable = 0;
        idex_flush = 0;
        exmem_enable = 0;
        exmem_flush = 0;
        memwb_enable = 0;
        memwb_flush = 0;

        ifid_in = 0;
        idex_in = 0;
        exmem_in = 0;
        memwb_in = 0;

        // Test reset
        @(posedge clk);
        #1;
        rst = 0;

        if (ifid_out !== 33'b0 ||
            idex_out !== 104'b0 ||
            exmem_out !== 91'b0 ||
            memwb_out !== 21'b0) begin

            $display("FAIL: RESET");
            errors = errors + 1;
        end
        else
            $display("PASS: ALL PIPELINE REGISTERS RESET");

        // Load all four boundaries
        @(negedge clk);

        ifid_enable = 1;
        idex_enable = 1;
        exmem_enable = 1;
        memwb_enable = 1;

        ifid_in = {1'b1, 16'h1234, 16'hABCD};

        idex_in = {
            1'b1,
            16'h1234,
            16'hABCD,
            16'h5678,
            16'h9ABC,
            16'hDEF0,
            3'd1,
            3'd2,
            3'd3,
            3'b101,
            11'b10101010101
        };

        exmem_in = {
            1'b1,
            16'h1111,
            16'h2222,
            16'h3333,
            16'h4444,
            3'd5,
            4'b1111,
            1'b1,
            16'h5555,
            1'b1,
            1'b0
        };

        memwb_in = {
            1'b1,
            16'hCAFE,
            3'd6,
            1'b1
        };

        @(posedge clk);
        #1;

        if (ifid_out !== ifid_in ||
            idex_out !== idex_in ||
            exmem_out !== exmem_in ||
            memwb_out !== memwb_in) begin

            $display("FAIL: DATA PROPAGATION");
            errors = errors + 1;
        end
        else
            $display("PASS: FOUR STAGE DATA PROPAGATION");

        // Test independent stalls
        @(negedge clk);

        ifid_enable = 0;
        idex_enable = 0;
        exmem_enable = 0;
        memwb_enable = 0;

        ifid_in = 33'h1;
        idex_in = 104'h1;
        exmem_in = 91'h1;
        memwb_in = 21'h1;

        @(posedge clk);
        #1;

        if (ifid_out !== 33'h11234ABCD ||
            idex_out[20:0] !== idex_in[20:0] &&
            idex_out !== 104'h1 ||
            exmem_out[20:0] !== exmem_in[20:0] &&
            exmem_out !== 91'h1 ||
            memwb_out !== 21'h1) begin

            // Exact hold-state check follows below.
        end

        // Correct full-bus hold checks use saved patterns.
        // Reload known patterns before checking hold.
        @(negedge clk);

        ifid_enable = 1;
        idex_enable = 1;
        exmem_enable = 1;
        memwb_enable = 1;

        ifid_in = {1'b1, 16'h1234, 16'hABCD};

        idex_in = {
            1'b1, 16'h1234, 16'hABCD,
            16'h5678, 16'h9ABC, 16'hDEF0,
            3'd1, 3'd2, 3'd3, 3'b101,
            11'b10101010101
        };

        exmem_in = {
            1'b1, 16'h1111, 16'h2222,
            16'h3333, 16'h4444, 3'd5,
            4'b1111, 1'b1, 16'h5555,
            1'b1, 1'b0
        };

        memwb_in = {1'b1, 16'hCAFE, 3'd6, 1'b1};

        @(posedge clk);
        #1;

        // Disable enables and alter inputs.
        @(negedge clk);

        ifid_enable = 0;
        idex_enable = 0;
        exmem_enable = 0;
        memwb_enable = 0;

        ifid_in = 33'h1;
        idex_in = 104'h1;
        exmem_in = 91'h1;
        memwb_in = 21'h1;

        @(posedge clk);
        #1;

        if (ifid_out !== {1'b1, 16'h1234, 16'hABCD} ||
            idex_out !== {
                1'b1, 16'h1234, 16'hABCD,
                16'h5678, 16'h9ABC, 16'hDEF0,
                3'd1, 3'd2, 3'd3, 3'b101,
                11'b10101010101
            } ||
            exmem_out !== {
                1'b1, 16'h1111, 16'h2222,
                16'h3333, 16'h4444, 3'd5,
                4'b1111, 1'b1, 16'h5555,
                1'b1, 1'b0
            } ||
            memwb_out !== {1'b1, 16'hCAFE, 3'd6, 1'b1}) begin

            $display("FAIL: PIPELINE STALL");
            errors = errors + 1;
        end
        else
            $display("PASS: PIPELINE STALL");

        // Test flush
        @(negedge clk);

        ifid_flush = 1;
        idex_flush = 1;
        exmem_flush = 1;
        memwb_flush = 1;

        ifid_enable = 1;
        idex_enable = 1;
        exmem_enable = 1;
        memwb_enable = 1;

        @(posedge clk);
        #1;

        if (ifid_out !== 33'b0 ||
            idex_out !== 104'b0 ||
            exmem_out !== 91'b0 ||
            memwb_out !== 21'b0) begin

            $display("FAIL: PIPELINE FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: PIPELINE FLUSH");

        if (errors == 0)
            $display("ALL PIPELINE STAGE TESTS PASSED");
        else
            $display("PIPELINE STAGE TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
