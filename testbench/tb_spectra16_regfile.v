
`timescale 1ns/1ps

module tb_spectra16_regfile;

    reg clk;
    reg rst;
    reg we;

    reg [2:0] wa;
    reg [2:0] ra1;
    reg [2:0] ra2;

    reg [15:0] wd;

    wire [15:0] rd1;
    wire [15:0] rd2;

    integer errors;

    spectra16_regfile dut (
        .clk(clk),
        .rst(rst),
        .we(we),
        .wa(wa),
        .wd(wd),
        .ra1(ra1),
        .rd1(rd1),
        .ra2(ra2),
        .rd2(rd2)
    );

    always #5 clk = ~clk;

    task check_read;
        input [15:0] expected1;
        input [15:0] expected2;

        begin
            #1;

            if (rd1 !== expected1) begin
                $display("FAIL: READ PORT 1 expected=%h got=%h",
                         expected1, rd1);
                errors = errors + 1;
            end

            if (rd2 !== expected2) begin
                $display("FAIL: READ PORT 2 expected=%h got=%h",
                         expected2, rd2);
                errors = errors + 1;
            end
        end
    endtask

    task write_register;
        input [2:0] address;
        input [15:0] value;

        begin
            @(negedge clk);
            wa = address;
            wd = value;
            we = 1;

            @(posedge clk);
            #1;
            we = 0;
        end
    endtask

    initial begin

        clk = 0;
        rst = 0;
        we = 0;
        wa = 0;
        wd = 0;
        ra1 = 0;
        ra2 = 0;
        errors = 0;

        // Test synchronous reset
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;

        // All eight registers must be zero
        for (integer j = 0; j < 8; j = j + 1) begin
            ra1 = j;
            ra2 = j;
            check_read(16'h0000, 16'h0000);
        end

        $display("PASS: RESET ALL REGISTERS");

        // Write different values
        write_register(3'd1, 16'h1234);
        write_register(3'd2, 16'hABCD);
        write_register(3'd3, 16'hFFFF);

        // Test simultaneous independent reads
        ra1 = 3'd1;
        ra2 = 3'd2;
        check_read(16'h1234, 16'hABCD);

        $display("PASS: DUAL READ PORTS");

        // Test register isolation
        ra1 = 3'd3;
        ra2 = 3'd1;
        check_read(16'hFFFF, 16'h1234);

        $display("PASS: REGISTER ISOLATION");

        // Test overwriting an existing register
        write_register(3'd1, 16'h5678);

        ra1 = 3'd1;
        ra2 = 3'd2;
        check_read(16'h5678, 16'hABCD);

        $display("PASS: REGISTER OVERWRITE");

        // Confirm register zero is writable
        write_register(3'd0, 16'hCAFE);

        ra1 = 3'd0;
        ra2 = 3'd1;
        check_read(16'hCAFE, 16'h5678);

        $display("PASS: R0 IS WRITABLE");

        // Confirm R7 can hold a stack pointer value
        write_register(3'd7, 16'h0100);

        ra1 = 3'd7;
        ra2 = 3'd0;
        check_read(16'h0100, 16'hCAFE);

        $display("PASS: R7 STACK POINTER STORAGE");

        // Test that disabled writes don't modify registers
        @(negedge clk);
        we = 0;
        wa = 3'd1;
        wd = 16'h9999;

        @(posedge clk);
        #1;

        ra1 = 3'd1;
        ra2 = 3'd7;
        check_read(16'h5678, 16'h0100);

        $display("PASS: WRITE ENABLE");

        if (errors == 0)
            $display("ALL REGISTER FILE TESTS PASSED");
        else
            $display("REGISTER FILE TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
