
`timescale 1ns/1ps

module tb_spectra16_core;

    reg clk;
    reg rst;

    wire [15:0] pc_out;
    wire halted;

    integer errors;

    spectra16_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        errors = 0;

        // Wait until instruction memory has initialized.
        #1;

        // Program: ADDI R1, R0, 5
        dut.instruction_mem.mem[0] = 16'h1205;

        // Program: ADDI R2, R0, 7
        dut.instruction_mem.mem[1] = 16'h1407;

        // Program: ADD R3, R1, R2
        dut.instruction_mem.mem[2] = 16'h0650;

        // Program: ST R3, 0(R0)
        dut.instruction_mem.mem[3] = 16'h6600;

        // Program: LD R4, 0(R0)
        dut.instruction_mem.mem[4] = 16'h5800;

        // Program: BEQ R3, R4, +1
        dut.instruction_mem.mem[5] = 16'h7701;

        // This instruction should be skipped.
        // Program: ADDI R5, R0, 31
        dut.instruction_mem.mem[6] = 16'h1A1F;

        // Program: ADDI R5, R0, 9
        dut.instruction_mem.mem[7] = 16'h1A09;

        // Program: HALT
        dut.instruction_mem.mem[8] = 16'hF001;

        // Apply synchronous reset.
        @(posedge clk);
        #1;
        rst = 0;

        // Allow the complete program to execute.
        repeat (12) begin
            @(posedge clk);
            #1;
        end

        // Verify halt state.
        if (halted !== 1'b1) begin
            $display("FAIL: CPU DID NOT HALT");
            errors = errors + 1;
        end
        else
            $display("PASS: CPU HALTED");

        // Verify arithmetic registers.
        if (dut.reg_file.registers[1] !== 16'd5) begin
            $display("FAIL: R1");
            errors = errors + 1;
        end
        else
            $display("PASS: R1 = 5");

        if (dut.reg_file.registers[2] !== 16'd7) begin
            $display("FAIL: R2");
            errors = errors + 1;
        end
        else
            $display("PASS: R2 = 7");

        if (dut.reg_file.registers[3] !== 16'd12) begin
            $display("FAIL: R3");
            errors = errors + 1;
        end
        else
            $display("PASS: ADD RESULT = 12");

        // Verify load and store.
        if (dut.data_mem.mem[0] !== 16'd12) begin
            $display("FAIL: DATA MEMORY");
            errors = errors + 1;
        end
        else
            $display("PASS: STORE RESULT");

        if (dut.reg_file.registers[4] !== 16'd12) begin
            $display("FAIL: LOAD RESULT");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD RESULT = 12");

        // Verify branch skipping.
        if (dut.reg_file.registers[5] !== 16'd9) begin
            $display("FAIL: BRANCH");
            errors = errors + 1;
        end
        else
            $display("PASS: CONDITIONAL BRANCH");

        // Verify final program counter.
        if (pc_out !== 16'd8) begin
            $display("FAIL: PC expected=0008 got=%h", pc_out);
            errors = errors + 1;
        end
        else
            $display("PASS: PROGRAM COUNTER");

        if (errors == 0)
            $display("SPECTRA-16 CPU TESTS PASSED");
        else
            $display("SPECTRA-16 CPU TESTS FAILED: %0d",
                     errors);

        $finish;

    end

endmodule
