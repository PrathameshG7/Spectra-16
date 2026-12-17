
`timescale 1ns/1ps

module tb_spectra16_pipeline_core;

    reg clk;
    reg rst;

    wire [15:0] pc_out;
    wire halted;

    integer i;
    integer cycles;
    integer errors;
    integer stall_count;

    reg [15:0] saved_pc;

    spectra16_pipeline_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .halted(halted)
    );

    always #5 clk = ~clk;

    // Count load-use stalls.
    always @(negedge clk) begin
        if (!rst && dut.hazard_stall === 1'b1)
            stall_count = stall_count + 1;
    end

    initial begin

        clk = 0;
        rst = 1;

        cycles = 0;
        errors = 0;
        stall_count = 0;

        #1;

        // Initialize instruction memory with NOPs.
        for (i = 0; i < 256; i = i + 1)
            dut.fetch_stage.instruction_mem.mem[i] = 16'hF000;

        // --------------------------------
        // CONSECUTIVE INSTRUCTION PROGRAM
        // --------------------------------

        // R1 = 5
        dut.fetch_stage.instruction_mem.mem[0] = 16'h1205;

        // R2 = 7
        dut.fetch_stage.instruction_mem.mem[1] = 16'h1407;

        // R3 = R1 + R2 = 12
        dut.fetch_stage.instruction_mem.mem[2] = 16'h0650;

        // MEM[0] = R3
        dut.fetch_stage.instruction_mem.mem[3] = 16'h6600;

        // R4 = MEM[0]
        dut.fetch_stage.instruction_mem.mem[4] = 16'h5800;

        // R5 = R4 + 1 = 13
        // Tests the load-use hazard.
        dut.fetch_stage.instruction_mem.mem[5] = 16'h1B01;

        // BEQ R5, R5, +1
        // Tests forwarding into branch comparison.
        dut.fetch_stage.instruction_mem.mem[6] = 16'h7B41;

        // Wrong path: R7 = 31
        dut.fetch_stage.instruction_mem.mem[7] = 16'h1E1F;

        // Branch target: R6 = R5 + 2 = 15
        dut.fetch_stage.instruction_mem.mem[8] = 16'h1D42;

        // HALT
        dut.fetch_stage.instruction_mem.mem[9] = 16'hF001;

        // --------------------------------
        // RESET AND EXECUTION
        // --------------------------------

        @(posedge clk);
        #1;
        rst = 0;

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

        // --------------------------------
        // REGISTER CHECKS
        // --------------------------------

        if (dut.decode_stage.registers.registers[1] !== 16'd5) begin
            $display("FAIL: R1");
            errors = errors + 1;
        end
        else
            $display("PASS: R1 = 5");

        if (dut.decode_stage.registers.registers[2] !== 16'd7) begin
            $display("FAIL: R2");
            errors = errors + 1;
        end
        else
            $display("PASS: R2 = 7");

        if (dut.decode_stage.registers.registers[3] !== 16'd12) begin
            $display("FAIL: R3");
            errors = errors + 1;
        end
        else
            $display("PASS: ALU FORWARDING");

        if (dut.memory_stage.data_mem.mem[0] !== 16'd12) begin
            $display("FAIL: STORE");
            errors = errors + 1;
        end
        else
            $display("PASS: STORE DATA FORWARDING");

        if (dut.decode_stage.registers.registers[4] !== 16'd12) begin
            $display("FAIL: LOAD");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD");

        if (dut.decode_stage.registers.registers[5] !== 16'd13) begin
            $display("FAIL: LOAD-USE RESULT");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD-USE FORWARDING");

        if (stall_count !== 1) begin
            $display("FAIL: EXPECTED ONE LOAD-USE STALL, GOT %0d",
                     stall_count);
            errors = errors + 1;
        end
        else
            $display("PASS: EXACTLY ONE LOAD-USE STALL");

        if (dut.decode_stage.registers.registers[6] !== 16'd15) begin
            $display("FAIL: BRANCH TARGET");
            errors = errors + 1;
        end
        else
            $display("PASS: BRANCH FORWARDING AND TARGET");

        if (dut.decode_stage.registers.registers[7] !== 16'd0) begin
            $display("FAIL: WRONG-PATH INSTRUCTION");
            errors = errors + 1;
        end
        else
            $display("PASS: WRONG-PATH INSTRUCTION FLUSHED");

        // --------------------------------
        // HALT CHECK
        // --------------------------------

        saved_pc = pc_out;

        repeat (3) begin
            @(posedge clk);
            #1;

            if (pc_out !== saved_pc) begin
                $display("FAIL: PC DID NOT STOP");
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("SPECTRA-16 M6 INTEGRATION PASSED");
        else
            $display("SPECTRA-16 M6 INTEGRATION FAILED: %0d",
                     errors);

        $display("EXECUTION CYCLES: %0d", cycles);
        $display("LOAD-USE STALLS: %0d", stall_count);

        $finish;

    end

endmodule
