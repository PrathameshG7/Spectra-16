
`timescale 1ns/1ps

module tb_spectra16_dot8_unit;

    reg [15:0] a;
    reg [15:0] b;

    wire [15:0] result;

    integer errors;

    spectra16_dot8_unit dut (
        .a(a),
        .b(b),
        .result(result)
    );

    task check;
        input [15:0] expected;
        input [8*32-1:0] test_name;

        begin
            #1;

            if (result !== expected) begin
                $display("FAIL: %0s", test_name);
                $display("A=%h B=%h RESULT=%h EXPECTED=%h",
                         a, b, result, expected);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s RESULT=%h",
                         test_name, result);
            end
        end
    endtask

    initial begin

        errors = 0;

        // Test 1:
        // (2 * 4) + (3 * 5) = 23
        a = 16'h0203;
        b = 16'h0405;
        check(16'h0017, "POSITIVE DOT PRODUCT");

        // Test 2:
        // (-2 * 4) + (3 * 5) = 7
        a = 16'hFE03;
        b = 16'h0405;
        check(16'h0007, "MIXED SIGN DOT PRODUCT");

        // Test 3:
        // (-2 * 4) + (-3 * -5) = 7
        a = 16'hFEFD;
        b = 16'h04FB;
        check(16'h0007, "NEGATIVE LANES");

        // Test 4:
        // (127 * 1) + (-128 * 2) = -129
        a = 16'h7F80;
        b = 16'h0102;
        check(16'hFF7F, "SIGNED BOUNDARY VALUES");

        // Test 5: Zero
        a = 16'h0000;
        b = 16'h0000;
        check(16'h0000, "ZERO INPUT");

        // Test 6:
        // (-128 * -128) * 2 = 32768
        // 16-bit result wraps to 0x8000.
        a = 16'h8080;
        b = 16'h8080;
        check(16'h8000, "16-BIT WRAPAROUND");

        // Final result
        if (errors == 0)
            $display("ALL DOT8 UNIT TESTS PASSED");
        else
            $display("DOT8 UNIT TESTS FAILED: %0d", errors);

        $display("TOTAL ERRORS: %0d", errors);

        $finish;

    end

endmodule
