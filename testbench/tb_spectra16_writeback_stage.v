
`timescale 1ns/1ps

module tb_spectra16_writeback_stage;

    reg clk;
    reg rst;
    reg [21:0] memwb_in;

    wire wb_valid;
    wire wb_we;
    wire [2:0] wb_wa;
    wire [15:0] wb_wd;
    wire halted;

    integer errors;

    spectra16_writeback_stage dut (
        .clk(clk),
        .rst(rst),
        .memwb_in(memwb_in),
        .wb_valid(wb_valid),
        .wb_we(wb_we),
        .wb_wa(wb_wa),
        .wb_wd(wb_wd),
        .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        memwb_in = 0;
        errors = 0;

        // TEST 1: Reset
        @(posedge clk);
        #1;
        rst = 0;

        if (halted !== 1'b0)
            errors = errors + 1;
        else
            $display("PASS: RESET");

        // TEST 2: Normal ALU result writeback
        @(negedge clk);

        memwb_in = {
            1'b1,
            16'h1234,
            3'd3,
            1'b1,
            1'b0
        };

        #1;

        if (wb_valid !== 1'b1 ||
            wb_we !== 1'b1 ||
            wb_wa !== 3'd3 ||
            wb_wd !== 16'h1234) begin

            $display("FAIL: ALU WRITEBACK");
            errors = errors + 1;
        end
        else
            $display("PASS: ALU WRITEBACK");

        // TEST 3: Memory result writeback
        @(negedge clk);

        memwb_in = {
            1'b1,
            16'hABCD,
            3'd5,
            1'b1,
            1'b0
        };

        #1;

        if (wb_we !== 1'b1 ||
            wb_wa !== 3'd5 ||
            wb_wd !== 16'hABCD) begin

            $display("FAIL: MEMORY WRITEBACK");
            errors = errors + 1;
        end
        else
            $display("PASS: MEMORY WRITEBACK");

        // TEST 4: Instruction that must not write
        @(negedge clk);

        memwb_in = {
            1'b1,
            16'hFFFF,
            3'd2,
            1'b0,
            1'b0
        };

        #1;

        if (wb_we !== 1'b0) begin
            $display("FAIL: WRITE DISABLED");
            errors = errors + 1;
        end
        else
            $display("PASS: WRITE DISABLED");

        // TEST 5: Invalid pipeline entry
        @(negedge clk);

        memwb_in = {
            1'b0,
            16'hFFFF,
            3'd4,
            1'b1,
            1'b0
        };

        #1;

        if (wb_valid !== 1'b0 ||
            wb_we !== 1'b0 ||
            wb_wd !== 16'h0000) begin

            $display("FAIL: INVALID ENTRY");
            errors = errors + 1;
        end
        else
            $display("PASS: INVALID ENTRY");

        // TEST 6: HALT instruction
        @(negedge clk);

        memwb_in = {
            1'b1,
            16'h0000,
            3'd0,
            1'b0,
            1'b1
        };

        #1;

        if (halted !== 1'b0) begin
            $display("FAIL: PRE-HALT STATE");
            errors = errors + 1;
        end

        @(posedge clk);
        #1;

        if (halted !== 1'b1) begin
            $display("FAIL: HALT COMMIT");
            errors = errors + 1;
        end
        else
            $display("PASS: HALT COMMIT");

        // TEST 7: Prevent writes after halt
        @(negedge clk);

        memwb_in = {
            1'b1,
            16'h9999,
            3'd1,
            1'b1,
            1'b0
        };

        #1;

        if (wb_we !== 1'b0) begin
            $display("FAIL: POST-HALT WRITE");
            errors = errors + 1;
        end
        else
            $display("PASS: POST-HALT WRITE BLOCKED");

        // TEST 8: Reset clears halt state
        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        if (halted !== 1'b0) begin
            $display("FAIL: HALT RESET");
            errors = errors + 1;
        end
        else
            $display("PASS: HALT RESET");

        if (errors == 0)
            $display("ALL WRITEBACK TESTS PASSED");
        else
            $display("WRITEBACK TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
