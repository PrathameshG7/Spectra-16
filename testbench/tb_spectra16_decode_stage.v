
`timescale 1ns/1ps

module tb_spectra16_decode_stage;

    reg clk, rst;
    reg ifid_valid;
    reg [15:0] ifid_pc_plus_one;
    reg [15:0] instruction;

    reg idex_enable, idex_flush;

    reg wb_we;
    reg [2:0] wb_wa;
    reg [15:0] wb_wd;

    wire [103:0] idex_out;

    integer errors;

    spectra16_decode_stage dut (
        .clk(clk),
        .rst(rst),
        .ifid_valid(ifid_valid),
        .ifid_pc_plus_one(ifid_pc_plus_one),
        .instruction(instruction),
        .idex_enable(idex_enable),
        .idex_flush(idex_flush),
        .wb_we(wb_we),
        .wb_wa(wb_wa),
        .wb_wd(wb_wd),
        .idex_out(idex_out)
    );

    always #5 clk = ~clk;

    task write_register;
        input [2:0] address;
        input [15:0] value;
        begin
            @(negedge clk);
            wb_we = 1;
            wb_wa = address;
            wb_wd = value;

            @(posedge clk);
            #1;
            wb_we = 0;
        end
    endtask

    task capture_instruction;
        input [15:0] inst;
        input [15:0] next_pc;
        begin
            @(negedge clk);
            ifid_valid = 1;
            instruction = inst;
            ifid_pc_plus_one = next_pc;
            idex_enable = 1;

            @(posedge clk);
            #1;
        end
    endtask

    initial begin

        clk = 0;
        rst = 1;
        ifid_valid = 0;
        ifid_pc_plus_one = 0;
        instruction = 0;
        idex_enable = 0;
        idex_flush = 0;
        wb_we = 0;
        wb_wa = 0;
        wb_wd = 0;
        errors = 0;

        // Reset
        @(posedge clk);
        #1;
        rst = 0;

        // Initialise registers
        write_register(3'd1, 16'd10);
        write_register(3'd2, 16'd7);

        $display("PASS: SOURCE REGISTER INITIALISATION");

        // 1. ADD R3, R1, R2
        capture_instruction(16'h0650, 16'h0001);

        if (idex_out[103] !== 1'b1 ||
            idex_out[86:71] !== 16'd10 ||
            idex_out[70:55] !== 16'd7 ||
            idex_out[38:36] !== 3'd3 ||
            idex_out[29:27] !== 3'b000 ||
            idex_out[26] !== 1'b1) begin
            $display("FAIL: R-TYPE DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: R-TYPE DECODE");

        // 2. ADDI R4, R1, -1
        capture_instruction(16'h187F, 16'h0002);

        if (idex_out[38:36] !== 3'd4 ||
            idex_out[54:39] !== 16'hFFFF ||
            idex_out[26] !== 1'b1 ||
            idex_out[19] !== 1'b1 ||
            idex_out[86:71] !== 16'd10) begin
            $display("FAIL: ADDI SIGN EXTENSION");
            errors = errors + 1;
        end
        else
            $display("PASS: ADDI SIGN EXTENSION");

        // 3. LD R5, 2(R1)
        capture_instruction(16'h5A42, 16'h0003);

        if (idex_out[38:36] !== 3'd5 ||
            idex_out[54:39] !== 16'd2 ||
            idex_out[25] !== 1'b1 ||
            idex_out[18] !== 1'b1 ||
            idex_out[26] !== 1'b1) begin
            $display("FAIL: LOAD DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD DECODE");

        // 4. ST R2, 3(R1)
        capture_instruction(16'h6443, 16'h0004);

        if (idex_out[24] !== 1'b1 ||
            idex_out[35:33] !== 3'd1 ||
            idex_out[32:30] !== 3'd2 ||
            idex_out[70:55] !== 16'd7 ||
            idex_out[54:39] !== 16'd3) begin
            $display("FAIL: STORE DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: STORE DECODE");

        // 5. BEQ R1, R2, +1
        capture_instruction(16'h7281, 16'h0005);

        if (idex_out[23] !== 1'b1 ||
            idex_out[86:71] !== 16'd10 ||
            idex_out[70:55] !== 16'd7 ||
            idex_out[54:39] !== 16'd1) begin
            $display("FAIL: BEQ DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: BEQ DECODE");

        // 6. JAL 12
        capture_instruction(16'hB00C, 16'h0006);

        if (idex_out[38:36] !== 3'd6 ||
            idex_out[21] !== 1'b1 ||
            idex_out[20] !== 1'b1 ||
            idex_out[26] !== 1'b1 ||
            idex_out[54:39] !== 16'd12) begin
            $display("FAIL: JAL DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: JAL DECODE");

        // 7. HALT
        capture_instruction(16'hF001, 16'h0007);

        if (idex_out[17] !== 1'b1) begin
            $display("FAIL: HALT DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: HALT DECODE");

        // 8. NOP
        capture_instruction(16'hF000, 16'h0008);

        if (idex_out[17] !== 1'b0 ||
            idex_out[26] !== 1'b0 ||
            idex_out[25] !== 1'b0 ||
            idex_out[24] !== 1'b0) begin
            $display("FAIL: NOP DECODE");
            errors = errors + 1;
        end
        else
            $display("PASS: NOP DECODE");

        // 9. Invalid pipeline entry
        @(negedge clk);
        ifid_valid = 0;
        instruction = 16'h1205;

        @(posedge clk);
        #1;

        if (idex_out[103] !== 1'b0 ||
            idex_out[26] !== 1'b0) begin
            $display("FAIL: INVALID ENTRY");
            errors = errors + 1;
        end
        else
            $display("PASS: INVALID ENTRY");

        // 10. Flush
        @(negedge clk);
        idex_flush = 1;

        @(posedge clk);
        #1;
        idex_flush = 0;

        if (idex_out !== 104'b0) begin
            $display("FAIL: ID/EX FLUSH");
            errors = errors + 1;
        end
        else
            $display("PASS: ID/EX FLUSH");

        if (errors == 0)
            $display("ALL DECODE STAGE TESTS PASSED");
        else
            $display("DECODE STAGE TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
