
`timescale 1ns/1ps

module tb_spectra16_memory_stage;

    reg clk;
    reg rst;

    reg [90:0] exmem_in;

    reg memwb_enable;
    reg memwb_flush;

    wire [21:0] memwb_out;

    integer errors;

    spectra16_memory_stage dut (
        .clk(clk),
        .rst(rst),
        .exmem_in(exmem_in),
        .memwb_enable(memwb_enable),
        .memwb_flush(memwb_flush),
        .memwb_out(memwb_out)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        exmem_in = 0;
        memwb_enable = 1;
        memwb_flush = 0;
        errors = 0;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        if (memwb_out !== 22'b0) begin
            $display("FAIL: RESET");
            errors = errors + 1;
        end
        else
            $display("PASS: RESET");

        // TEST 1: STORE 0xABCD at address 5
        @(negedge clk);

        exmem_in = {
            1'b1,
            16'h0001,
            16'h0005,
            16'hABCD,
            16'h0000,
            3'd0,
            1'b0,
            1'b0,
            1'b1,
            1'b0,
            1'b0,
            1'b0,
            16'h6600,
            1'b0
        };

        @(posedge clk);
        #1;

        if (dut.data_mem.mem[5] !== 16'hABCD) begin
            $display("FAIL: STORE");
            errors = errors + 1;
        end
        else
            $display("PASS: STORE");

        // TEST 2: LOAD from address 5 into R3
        @(negedge clk);

        exmem_in = {
            1'b1,
            16'h0002,
            16'h0005,
            16'h0000,
            16'h0000,
            3'd3,
            1'b1,
            1'b1,
            1'b0,
            1'b1,
            1'b0,
            1'b0,
            16'h5605,
            1'b0
        };

        @(posedge clk);
        #1;

        if (memwb_out[21] !== 1'b1 ||
            memwb_out[20:5] !== 16'hABCD ||
            memwb_out[4:2] !== 3'd3 ||
            memwb_out[1] !== 1'b1) begin

            $display("FAIL: LOAD");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD");

        // TEST 3: ALU result passes through
        @(negedge clk);

        exmem_in = {
            1'b1,
            16'h0003,
            16'h1234,
            16'h0000,
            16'h0000,
            3'd4,
            1'b1,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            16'h0800,
            1'b0
        };

        @(posedge clk);
        #1;

        if (memwb_out[20:5] !== 16'h1234 ||
            memwb_out[4:2] !== 3'd4 ||
            memwb_out[1] !== 1'b1) begin

            $display("FAIL: ALU WRITEBACK");
            errors = errors + 1;
        end
        else
            $display("PASS: ALU WRITEBACK");

        // TEST 4: Invalid entry cannot write
        @(negedge clk);

        exmem_in = {
            1'b0,
            16'h0004,
            16'h9999,
            16'h0000,
            16'h0000,
            3'd5,
            1'b1,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b1,
            16'hF001,
            1'b0
        };

        @(posedge clk);
        #1;

        if (memwb_out[21] !== 1'b0 ||
            memwb_out[1] !== 1'b0 ||
            memwb_out[0] !== 1'b0) begin

            $display("FAIL: INVALID ENTRY");
            errors = errors + 1;
        end
        else
            $display("PASS: INVALID ENTRY");

        // TEST 5: HALT propagation
        @(negedge clk);

        exmem_in = {
            1'b1,
            16'h0005,
            16'h0000,
            16'h0000,
            16'h0000,
            3'd0,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b0,
            1'b1,
            16'hF001,
            1'b0
        };

        @(posedge clk);
        #1;

        if (memwb_out[0] !== 1'b1) begin
            $display("FAIL: HALT PROPAGATION");
            errors = errors + 1;
        end
        else
            $display("PASS: HALT PROPAGATION");

        // TEST 6: MEM/WB stall
        // Save the current output, then disable pipeline updates.
        begin : stall_test
            reg [21:0] saved_output;

            saved_output = memwb_out;

            @(negedge clk);
            memwb_enable = 0;

            exmem_in = {
                1'b1,
                16'h0006,
                16'hBEEF,
                16'h0000,
                16'h0000,
                3'd2,
                1'b1,
                1'b0,
                1'b0,
                1'b0,
                1'b0,
                1'b0,
                16'h0400,
                1'b0
            };

            @(posedge clk);
            #1;

            if (memwb_out !== saved_output) begin
                $display("FAIL: MEM/WB STALL");
                errors = errors + 1;
            end
            else
                $display("PASS: MEM/WB STALL");

            memwb_enable = 1;
        end

        // TEST 7: MEM/WB flush
        @(negedge clk);
        memwb_flush = 1;

        @(posedge clk);
        #1;
        memwb_flush = 0;

        if (memwb_out !== 22'b0) begin
            $display("FAIL: MEM/WB FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: MEM/WB FLUSH");

        if (errors == 0)
            $display("ALL MEMORY STAGE TESTS PASSED");
        else
            $display("MEMORY STAGE TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
