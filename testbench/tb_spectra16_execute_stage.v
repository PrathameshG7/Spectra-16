
`timescale 1ns/1ps

module tb_spectra16_execute_stage;

    reg clk;
    reg rst;

    reg [103:0] idex_in;

    reg exmem_enable;
    reg exmem_flush;

    wire redirect;
    wire [15:0] redirect_addr;
    wire [90:0] exmem_out;

    integer errors;

    spectra16_execute_stage dut (
        .clk(clk),
        .rst(rst),
        .idex_in(idex_in),
        .exmem_enable(exmem_enable),
        .exmem_flush(exmem_flush),
        .redirect(redirect),
        .redirect_addr(redirect_addr),
        .exmem_out(exmem_out)
    );

    always #5 clk = ~clk;

    task submit_instruction;
        input [103:0] bundle;
        begin
            @(negedge clk);
            idex_in = bundle;
            #1;
        end
    endtask

    initial begin

        clk = 0;
        rst = 1;
        idex_in = 0;
        exmem_enable = 1;
        exmem_flush = 0;
        errors = 0;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        // TEST 1: ADD R3, R1, R2
        // 10 + 7 = 17

        submit_instruction({
            1'b1,          // valid
            16'h0010,      // PC + 1
            16'd10,        // RS1
            16'd7,         // RS2
            16'd0,         // immediate
            3'd3,          // RD
            3'd1,          // RS1 address
            3'd2,          // RS2 address
            3'b000,        // ADD
            10'b1000000000,// Register write
            16'h0650,      // Instruction
            1'b0
        });

        @(posedge clk);
        #1;

        if (exmem_out[73:58] !== 16'd17 ||
            exmem_out[57:42] !== 16'd7 ||
            exmem_out[25:23] !== 3'd3 ||
            exmem_out[22] !== 1'b1 ||
            exmem_out[90] !== 1'b1) begin

            $display("FAIL: ADD EXECUTION");
            errors = errors + 1;
        end
        else
            $display("PASS: ADD EXECUTION");

        // TEST 2: ADDI R4, R1, -1
        // 10 + (-1) = 9

        submit_instruction({
            1'b1,
            16'h0020,
            16'd10,
            16'd0,
            16'hFFFF,
            3'd4,
            3'd1,
            3'd0,
            3'b000,
            10'b1000000100,
            16'h187F,
            1'b0
        });

        @(posedge clk);
        #1;

        if (exmem_out[73:58] !== 16'd9 ||
            exmem_out[25:23] !== 3'd4 ||
            exmem_out[22] !== 1'b1) begin

            $display("FAIL: ADDI EXECUTION");
            errors = errors + 1;
        end
        else
            $display("PASS: ADDI EXECUTION");

        // TEST 3: LUI
        // LUI must ignore the value in R0.

        submit_instruction({
            1'b1,
            16'h0030,
            16'h7777,
            16'h0000,
            16'h1234,
            3'd2,
            3'd0,
            3'd0,
            3'b000,
            10'b1000000100,
            16'hA400,
            1'b0
        });

        @(posedge clk);
        #1;

        if (exmem_out[73:58] !== 16'h1234) begin
            $display("FAIL: LUI EXECUTION");
            errors = errors + 1;
        end
        else
            $display("PASS: LUI EXECUTION");

        // TEST 4: BEQ
        // Equal operands: 55 == 55
        // Target = 0x0040 + 2 = 0x0042

        submit_instruction({
            1'b1,
            16'h0040,
            16'd55,
            16'd55,
            16'd2,
            3'd0,
            3'd1,
            3'd2,
            3'b000,
            10'b0001000000,
            16'h7001,
            1'b0
        });

        if (redirect !== 1'b1 ||
            redirect_addr !== 16'h0042) begin

            $display("FAIL: BEQ REDIRECTION");
            errors = errors + 1;
        end
        else
            $display("PASS: BEQ REDIRECTION");

        @(posedge clk);
        #1;

        if (exmem_out[18] !== 1'b1 ||
            exmem_out[41:26] !== 16'h0042) begin

            $display("FAIL: BEQ PIPELINE OUTPUT");
            errors = errors + 1;
        end
        else
            $display("PASS: BEQ PIPELINE OUTPUT");

        // TEST 5: BNE
        // Different operands: 10 != 7
        // Target = 0x0050 + 3 = 0x0053

        submit_instruction({
            1'b1,
            16'h0050,
            16'd10,
            16'd7,
            16'd3,
            3'd0,
            3'd1,
            3'd2,
            3'b000,
            10'b0000100000,
            16'h8003,
            1'b0
        });

        if (redirect !== 1'b1 ||
            redirect_addr !== 16'h0053) begin

            $display("FAIL: BNE REDIRECTION");
            errors = errors + 1;
        end
        else
            $display("PASS: BNE REDIRECTION");

        @(posedge clk);
        #1;

        // TEST 6: JAL
        // Jump to 0x0035 and save return address 0x0060 in R6.

        submit_instruction({
            1'b1,
            16'h0060,
            16'h0000,
            16'h0000,
            16'h0035,
            3'd6,
            3'd0,
            3'd0,
            3'b000,
            10'b1000011000,
            16'hB035,
            1'b0
        });

        if (redirect !== 1'b1 ||
            redirect_addr !== 16'h0035) begin

            $display("FAIL: JAL REDIRECTION");
            errors = errors + 1;
        end
        else
            $display("PASS: JAL REDIRECTION");

        @(posedge clk);
        #1;

        if (exmem_out[73:58] !== 16'h0060 ||
            exmem_out[25:23] !== 3'd6 ||
            exmem_out[22] !== 1'b1) begin

            $display("FAIL: JAL RETURN ADDRESS");
            errors = errors + 1;
        end
        else
            $display("PASS: JAL RETURN ADDRESS");

        // TEST 7: HALT

        submit_instruction({
            1'b1,
            16'h0070,
            16'h0000,
            16'h0000,
            16'h0000,
            3'd0,
            3'd0,
            3'd0,
            3'b000,
            10'b0000000001,
            16'hF001,
            1'b0
        });

        @(posedge clk);
        #1;

        if (exmem_out[17] !== 1'b1) begin
            $display("FAIL: HALT PROPAGATION");
            errors = errors + 1;
        end
        else
            $display("PASS: HALT PROPAGATION");

        // TEST 8: Invalid instruction
        submit_instruction({
            1'b0,
            16'h0080,
            16'h1234,
            16'h5678,
            16'h0000,
            3'd3,
            3'd1,
            3'd2,
            3'b000,
            10'b1000000000,
            16'h0650,
            1'b0
        });

        if (redirect !== 1'b0) begin
            $display("FAIL: INVALID REDIRECT");
            errors = errors + 1;
        end
        else
            $display("PASS: INVALID INSTRUCTION CONTROL");

        @(posedge clk);
        #1;

        if (exmem_out[90] !== 1'b0 ||
            exmem_out[22] !== 1'b0) begin
            $display("FAIL: INVALID PIPELINE ENTRY");
            errors = errors + 1;
        end
        else
            $display("PASS: INVALID PIPELINE ENTRY");

        // TEST 9: Flush
        @(negedge clk);
        exmem_flush = 1;

        @(posedge clk);
        #1;
        exmem_flush = 0;

        if (exmem_out !== 91'b0) begin
            $display("FAIL: EX/MEM FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: EX/MEM FLUSH");

        if (errors == 0)
            $display("ALL EXECUTE STAGE TESTS PASSED");
        else
            $display("EXECUTE STAGE TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
