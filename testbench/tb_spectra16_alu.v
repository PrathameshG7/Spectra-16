`timescale 1ns/1ps

module tb_spectra16_alu;
    reg  [15:0] a;
    reg  [15:0] b;
    reg  [2:0]  alu_op;
    wire [15:0] y;
    wire        zero;
    integer     errors;

    spectra16_alu dut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .y(y),
        .zero(zero)
    );

    task check_result;
        input [15:0] expected;
        input [255:0] test_name;
        begin
            #1;
            if (y !== expected) begin
                $display("FAIL: %0s expected=%h actual=%h", test_name, expected, y);
                errors = errors + 1;
            end else begin
                $display("PASS: %0s result=%h", test_name, y);
            end
        end
    endtask

    initial begin
        errors = 0;
        a = 0;
        b = 0;
        alu_op = 0;

        // ADD and wraparound
        alu_op = 3'b000; a = 16'h0001; b = 16'h0002;
        check_result(16'h0003, "ADD basic");
        a = 16'hFFFF; b = 16'h0001;
        check_result(16'h0000, "ADD wraparound");

        // SUB and wraparound
        alu_op = 3'b001; a = 16'h0003; b = 16'h0005;
        check_result(16'hFFFE, "SUB negative result");

        // Logic
        alu_op = 3'b010; a = 16'hF0F0; b = 16'h0FF0;
        check_result(16'h00F0, "AND");
        alu_op = 3'b011; a = 16'hF000; b = 16'h00F0;
        check_result(16'hF0F0, "OR");
        alu_op = 3'b100; a = 16'hAAAA; b = 16'hFFFF;
        check_result(16'h5555, "XOR");

        // Signed comparison
        alu_op = 3'b101; a = 16'hFFFF; b = 16'h0001;
        check_result(16'h0001, "SLT -1 less than +1");
        a = 16'h0001; b = 16'hFFFF;
        check_result(16'h0000, "SLT +1 not less than -1");

        // Shifts
        alu_op = 3'b110; a = 16'h0001; b = 16'h0004;
        check_result(16'h0010, "SLL by 4");
        alu_op = 3'b111; a = 16'h8001; b = 16'h0001;
        check_result(16'h4000, "SRL by 1");
        a = 16'h0001; b = 16'h000F;
        check_result(16'h0000, "SRL to zero");

        // Zero output flag
        #1;
        if (zero !== 1'b1) begin
            $display("FAIL: zero flag should be 1");
            errors = errors + 1;
        end else begin
            $display("PASS: zero flag");
        end

        if (errors == 0) begin
            $display("ALL ALU TESTS PASSED");
        end else begin
            $display("ALU TESTS FAILED: %0d error(s)", errors);
        end
        $finish;
    end
endmodule
