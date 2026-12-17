
`timescale 1ns/1ps

module tb_spectra16_pipeline_stages;

    reg clk, rst;

    reg ifid_enable, ifid_flush;
    reg idex_enable, idex_flush;
    reg exmem_enable, exmem_flush;
    reg memwb_enable, memwb_flush;

    reg [32:0] ifid_in;
    reg [103:0] idex_in;
    reg [90:0] exmem_in;
    reg [21:0] memwb_in;

    wire [32:0] ifid_out;
    wire [103:0] idex_out;
    wire [90:0] exmem_out;
    wire [21:0] memwb_out;

    reg [32:0] expected_ifid;
    reg [103:0] expected_idex;
    reg [90:0] expected_exmem;
    reg [21:0] expected_memwb;

    integer errors;

    // Device under test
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

        expected_ifid = 0;
        expected_idex = 0;
        expected_exmem = 0;
        expected_memwb = 0;

        // TEST 1: Synchronous reset
        @(posedge clk);
        #1;
        rst = 0;

        if (ifid_out !== 33'b0 ||
            idex_out !== 104'b0 ||
            exmem_out !== 91'b0 ||
            memwb_out !== 22'b0) begin

            $display("FAIL: RESET");
            errors = errors + 1;
        end
        else
            $display("PASS: RESET");


        // TEST 2: Data propagation
        @(negedge clk);

        ifid_enable = 1;
        idex_enable = 1;
        exmem_enable = 1;
        memwb_enable = 1;

        ifid_in = {
            1'b1,
            16'h1234,
            16'hABCD
        };

        idex_in = {13{8'hA5}};

        exmem_in = {
            3'b101,
            {11{8'h3C}}
        };

        memwb_in = {
            1'b1,
            16'hCAFE,
            3'd6,
            1'b1,
            1'b0
        };

        expected_ifid = ifid_in;
        expected_idex = idex_in;
        expected_exmem = exmem_in;
        expected_memwb = memwb_in;

        @(posedge clk);
        #1;

        if (ifid_out !== expected_ifid ||
            idex_out !== expected_idex ||
            exmem_out !== expected_exmem ||
            memwb_out !== expected_memwb) begin

            $display("FAIL: DATA PROPAGATION");
            errors = errors + 1;
        end
        else
            $display("PASS: DATA PROPAGATION");


        // TEST 3: Pipeline stalls
        @(negedge clk);

        ifid_enable = 0;
        idex_enable = 0;
        exmem_enable = 0;
        memwb_enable = 0;

        // Change inputs while pipeline is stalled
        ifid_in = 33'h1;
        idex_in = 104'h1;
        exmem_in = 91'h1;
        memwb_in = 22'h1;

        @(posedge clk);
        #1;

        if (ifid_out !== expected_ifid ||
            idex_out !== expected_idex ||
            exmem_out !== expected_exmem ||
            memwb_out !== expected_memwb) begin

            $display("FAIL: STALL");
            errors = errors + 1;
        end
        else
            $display("PASS: STALL");


        // TEST 4: Pipeline flush
        @(negedge clk);

        ifid_enable = 1;
        idex_enable = 1;
        exmem_enable = 1;
        memwb_enable = 1;

        ifid_flush = 1;
        idex_flush = 1;
        exmem_flush = 1;
        memwb_flush = 1;

        @(posedge clk);
        #1;

        if (ifid_out !== 33'b0 ||
            idex_out !== 104'b0 ||
            exmem_out !== 91'b0 ||
            memwb_out !== 22'b0) begin

            $display("FAIL: FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: FLUSH");


        // Final result
        if (errors == 0)
            $display("ALL PIPELINE STAGE TESTS PASSED");
        else
            $display("PIPELINE STAGE TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
