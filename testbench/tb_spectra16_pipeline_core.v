
`timescale 1ns/1ps

module tb_spectra16_pipeline_core;

    reg clk;
    reg rst;

    wire [15:0] pc_out;
    wire halted;

    integer i;
    integer cycles;
    integer errors;

    reg [15:0] saved_pc;

    spectra16_pipeline_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .halted(halted)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        cycles = 0;
        errors = 0;

        // Initialize instruction memory with NOPs.
        #1;

        for (i = 0; i < 256; i = i + 1)
            dut.fetch_stage.instruction_mem.mem[i] = 16'hF000;

        // PROGRAM

        // R1 = 5
        dut.fetch_stage.instruction_mem.mem[0] =
            16'h1205;

        // R2 = 7
        dut.fetch_stage.instruction_mem.mem[5] =
            16'h1407;

        // R3 = R1 + R2 = 12
        dut.fetch_stage.instruction_mem.mem[10] =
            16'h0650;

        // MEM[0] = R3
        dut.fetch_stage.instruction_mem.mem[15] =
            16'h6600;

        // R4 = MEM[0]
        dut.fetch_stage.instruction_mem.mem[20] =
            16'h5800;

        // If R3 == R4, skip address 26.
        dut.fetch_stage.instruction_mem.mem[25] =
            16'h7701;

        // This wrong-path instruction must not execute.
        // R7 = 31
        dut.fetch_stage.instruction_mem.mem[26] =
            16'h1E1F;

        // Branch target: R5 = 9
        dut.fetch_stage.instruction_mem.mem[27] =
            16'h1A09;

        // HALT
        dut.fetch_stage.instruction_mem.mem[32] =
            16'hF001;

        // Apply reset
        @(posedge clk);
        #1;
        rst = 0;

        // Wait for processor halt, with timeout.
        while ((halted !== 1'b1) && (cycles < 100)) begin
            @(posedge clk);
            #1;
            cycles = cycles + 1;
        end

        if (halted !== 1'b1) begin
            $display("FAIL: CPU TIMEOUT");
            errors = errors + 1;
        end
        else
            $display("PASS: CPU HALTED");

        // Verify R1
        if (dut.decode_stage.registers.registers[1]
            !== 16'd5) begin

            $display("FAIL: R1");
            errors = errors + 1;
        end
        else
            $display("PASS: R1 = 5");

        // Verify R2
        if (dut.decode_stage.registers.registers[2]
            !== 16'd7) begin

            $display("FAIL: R2");
            errors = errors + 1;
        end
        else
            $display("PASS: R2 = 7");

        // Verify ALU addition
        if (dut.decode_stage.registers.registers[3]
            !== 16'd12) begin

            $display("FAIL: R3");
            errors = errors + 1;
        end
        else
            $display("PASS: R3 = 12");

        // Verify store operation
        if (dut.memory_stage.data_mem.mem[0]
            !== 16'd12) begin

            $display("FAIL: MEMORY STORE");
            errors = errors + 1;
        end
        else
            $display("PASS: MEMORY STORE");

        // Verify load operation
        if (dut.decode_stage.registers.registers[4]
            !== 16'd12) begin

            $display("FAIL: R4 LOAD");
            errors = errors + 1;
        end
        else
            $display("PASS: R4 = 12");

        // Verify branch target instruction
        if (dut.decode_stage.registers.registers[5]
            !== 16'd9) begin

            $display("FAIL: BRANCH TARGET");
            errors = errors + 1;
        end
        else
            $display("PASS: BRANCH TARGET");

        // Wrong-path instruction must not modify R7.
        if (dut.decode_stage.registers.registers[7]
            !== 16'd0) begin

            $display("FAIL: WRONG-PATH INSTRUCTION");
            errors = errors + 1;
        end
        else
            $display("PASS: WRONG-PATH INSTRUCTION FLUSHED");

        // Check PC remains stable after HALT.
        saved_pc = pc_out;

        repeat (3) begin
            @(posedge clk);
            #1;

            if (pc_out !== saved_pc) begin
                $display("FAIL: PC DID NOT STOP");
                errors = errors + 1;
            end
        end

        if (pc_out === saved_pc)
            $display("PASS: PC STOPPED AFTER HALT");

        // Final result
        if (errors == 0)
            $display("SPECTRA-16 PIPELINE TESTS PASSED");
        else
            $display("SPECTRA-16 PIPELINE TESTS FAILED: %0d",
                     errors);

        $display("TOTAL EXECUTION CYCLES: %0d", cycles);

        $finish;

    end

endmodule
