
`timescale 1ns/1ps

module tb_spectra16_fetch_stage;

    reg clk;
    reg rst;
    reg stall;
    reg flush;
    reg redirect;

    reg [15:0] redirect_addr;

    wire [15:0] fetch_pc;
    wire ifid_valid;
    wire [15:0] ifid_pc_plus_one;
    wire [15:0] ifid_instruction;

    integer errors;

    spectra16_fetch_stage dut (
        .clk(clk),
        .rst(rst),
        .stall(stall),
        .flush(flush),
        .redirect(redirect),
        .redirect_addr(redirect_addr),
        .fetch_pc(fetch_pc),
        .ifid_valid(ifid_valid),
        .ifid_pc_plus_one(ifid_pc_plus_one),
        .ifid_instruction(ifid_instruction)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        stall = 0;
        flush = 0;
        redirect = 0;
        redirect_addr = 0;
        errors = 0;

        // Load test instructions into simulated ROM.
        #1;

        dut.instruction_mem.mem[0] = 16'h1234;
        dut.instruction_mem.mem[1] = 16'hABCD;
        dut.instruction_mem.mem[2] = 16'hF001;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        if (fetch_pc !== 16'h0000 ||
            ifid_valid !== 1'b0) begin
            $display("FAIL: RESET");
            errors = errors + 1;
        end
        else
            $display("PASS: RESET");

        // First instruction
        @(posedge clk);
        #1;

        if (ifid_instruction !== 16'h1234 ||
            ifid_pc_plus_one !== 16'h0001 ||
            fetch_pc !== 16'h0001 ||
            ifid_valid !== 1'b1) begin
            $display("FAIL: FIRST FETCH");
            errors = errors + 1;
        end
        else
            $display("PASS: FIRST FETCH");

        // Second instruction
        @(posedge clk);
        #1;

        if (ifid_instruction !== 16'hABCD ||
            ifid_pc_plus_one !== 16'h0002 ||
            fetch_pc !== 16'h0002) begin
            $display("FAIL: SECOND FETCH");
            errors = errors + 1;
        end
        else
            $display("PASS: SEQUENTIAL FETCH");

        // Test stall
        @(negedge clk);
        stall = 1;

        @(posedge clk);
        #1;

        if (fetch_pc !== 16'h0002 ||
            ifid_instruction !== 16'hABCD) begin
            $display("FAIL: FETCH STALL");
            errors = errors + 1;
        end
        else
            $display("PASS: FETCH STALL");

        // Resume fetching
        @(negedge clk);
        stall = 0;

        @(posedge clk);
        #1;

        if (ifid_instruction !== 16'hF001 ||
            fetch_pc !== 16'h0003) begin
            $display("FAIL: FETCH RESUME");
            errors = errors + 1;
        end
        else
            $display("PASS: FETCH RESUME");

        // Test branch/jump redirection and flush
        @(negedge clk);
        redirect = 1;
        redirect_addr = 16'h000A;
        flush = 1;

        @(posedge clk);
        #1;

        if (fetch_pc !== 16'h000A ||
            ifid_valid !== 1'b0 ||
            ifid_instruction !== 16'h0000) begin
            $display("FAIL: REDIRECT AND FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: REDIRECT AND FLUSH");

        if (errors == 0)
            $display("ALL FETCH STAGE TESTS PASSED");
        else
            $display("FETCH STAGE TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
