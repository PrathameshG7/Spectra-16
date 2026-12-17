
`timescale 1ns/1ps

module tb_spectra16_hazard_unit;

    reg ifid_valid;
    reg [15:0] ifid_instruction;

    reg idex_valid;
    reg idex_mem_read;
    reg idex_reg_write;
    reg [2:0] idex_rd;

    wire stall_fetch;
    wire flush_idex;

    integer errors;

    spectra16_hazard_unit dut (
        .ifid_valid(ifid_valid),
        .ifid_instruction(ifid_instruction),

        .idex_valid(idex_valid),
        .idex_mem_read(idex_mem_read),
        .idex_reg_write(idex_reg_write),
        .idex_rd(idex_rd),

        .stall_fetch(stall_fetch),
        .flush_idex(flush_idex)
    );

    task check;
        input expected;
        input [8*32-1:0] test_name;

        begin
            #1;

            if (stall_fetch !== expected ||
                flush_idex !== expected) begin

                $display("FAIL: %0s", test_name);
                $display("STALL=%b FLUSH=%b EXPECTED=%b",
                         stall_fetch, flush_idex, expected);

                errors = errors + 1;
            end
            else
                $display("PASS: %0s", test_name);

        end
    endtask

    initial begin

        errors = 0;

        ifid_valid = 1'b1;
        idex_valid = 1'b1;
        idex_mem_read = 1'b1;
        idex_reg_write = 1'b1;
        idex_rd = 3'd4;

        // TEST 1:
        // ADDI R5, R4, 1
        // Depends on load destination R4.
        ifid_instruction = 16'h1B01;
        check(1'b1, "LOAD TO ADDI RS1");

        // TEST 2:
        // ADD R3, R1, R4
        // Dependency through RS2.
        ifid_instruction = 16'h0660;
        check(1'b1, "LOAD TO ADD RS2");

        // TEST 3:
        // ST R4, 0(R1)
        // Dependency through store-data register.
        ifid_instruction = 16'h6840;
        check(1'b1, "LOAD TO STORE DATA");

        // TEST 4:
        // BEQ R4, R2, +1
        // Dependency through branch source.
        ifid_instruction = 16'h7881;
        check(1'b1, "LOAD TO BRANCH RS1");

        // TEST 5:
        // ADDI R5, R1, 1
        // No dependency on R4.
        ifid_instruction = 16'h1A41;
        check(1'b0, "NO FALSE STALL");

        // TEST 6:
        // Producer is not a load.
        ifid_instruction = 16'h1B01;
        idex_mem_read = 1'b0;
        check(1'b0, "NON-LOAD PRODUCER");

        // TEST 7:
        // Producer does not write a register.
        idex_mem_read = 1'b1;
        idex_reg_write = 1'b0;
        check(1'b0, "WRITE DISABLED");

        // TEST 8:
        // Invalid producer.
        idex_reg_write = 1'b1;
        idex_valid = 1'b0;
        check(1'b0, "INVALID PRODUCER");

        // TEST 9:
        // Invalid consumer.
        idex_valid = 1'b1;
        ifid_valid = 1'b0;
        check(1'b0, "INVALID CONSUMER");

        // TEST 10:
        // LUI does not use a source register.
        ifid_valid = 1'b1;
        ifid_instruction = 16'hA800;
        check(1'b0, "LUI HAS NO SOURCE DEPENDENCY");

        // TEST 11:
        // HALT does not use a source register.
        ifid_instruction = 16'hF001;
        check(1'b0, "HALT HAS NO SOURCE DEPENDENCY");

        if (errors == 0)
            $display("ALL HAZARD UNIT TESTS PASSED");
        else
            $display("HAZARD UNIT TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
