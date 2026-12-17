
`timescale 1ns/1ps

module tb_spectra16_forwarding_unit;

    reg idex_valid;
    reg [2:0] idex_rs1, idex_rs2;

    reg exmem_valid;
    reg exmem_reg_write;
    reg exmem_mem_to_reg;
    reg [2:0] exmem_rd;

    reg memwb_valid;
    reg memwb_reg_write;
    reg [2:0] memwb_rd;

    wire [1:0] forward_a, forward_b;

    integer errors;

    spectra16_forwarding_unit dut (
        .idex_valid(idex_valid),
        .idex_rs1(idex_rs1),
        .idex_rs2(idex_rs2),

        .exmem_valid(exmem_valid),
        .exmem_reg_write(exmem_reg_write),
        .exmem_mem_to_reg(exmem_mem_to_reg),
        .exmem_rd(exmem_rd),

        .memwb_valid(memwb_valid),
        .memwb_reg_write(memwb_reg_write),
        .memwb_rd(memwb_rd),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    task check;
        input [1:0] expected_a;
        input [1:0] expected_b;
        input [8*32-1:0] test_name;

        begin
            #1;

            if (forward_a !== expected_a ||
                forward_b !== expected_b) begin

                $display("FAIL: %0s", test_name);
                $display("A=%b B=%b EXPECTED A=%b B=%b",
                         forward_a, forward_b,
                         expected_a, expected_b);

                errors = errors + 1;
            end
            else
                $display("PASS: %0s", test_name);

        end
    endtask

    initial begin

        errors = 0;

        idex_valid = 1'b1;
        idex_rs1 = 3'd1;
        idex_rs2 = 3'd2;

        exmem_valid = 1'b1;
        exmem_reg_write = 1'b1;
        exmem_mem_to_reg = 1'b0;
        exmem_rd = 3'd1;

        memwb_valid = 1'b1;
        memwb_reg_write = 1'b1;
        memwb_rd = 3'd1;

        // EX/MEM must take priority over MEM/WB.
        check(2'b10, 2'b00, "EXMEM PRIORITY");

        // MEM/WB forwards operand B.
        exmem_rd = 3'd7;
        memwb_rd = 3'd2;
        check(2'b00, 2'b01, "MEMWB FORWARDING");

        // Both operands can be forwarded independently.
        exmem_rd = 3'd1;
        memwb_rd = 3'd2;
        check(2'b10, 2'b01, "DUAL OPERAND FORWARDING");

        // A load in EX/MEM cannot provide loaded data.
        // The older matching MEM/WB value is selected instead.
        exmem_mem_to_reg = 1'b1;
        memwb_rd = 3'd1;
        check(2'b01, 2'b00, "LOAD EXMEM BYPASS BLOCKED");

        // No matching destination.
        exmem_rd = 3'd7;
        memwb_rd = 3'd6;
        check(2'b00, 2'b00, "NO DEPENDENCY");

        // Invalid MEM/WB producer.
        memwb_rd = 3'd2;
        memwb_valid = 1'b0;
        check(2'b00, 2'b00, "INVALID MEMWB");

        // Invalid ID/EX consumer.
        idex_valid = 1'b0;
        memwb_valid = 1'b1;
        check(2'b00, 2'b00, "INVALID IDEX");

        if (errors == 0)
            $display("ALL FORWARDING UNIT TESTS PASSED");
        else
            $display("FORWARDING UNIT TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
