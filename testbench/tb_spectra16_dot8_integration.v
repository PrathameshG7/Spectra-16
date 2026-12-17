
`timescale 1ns/1ps

module tb_spectra16_dot8_integration;

    reg clk;
    reg rst;

    wire [15:0] pc_out;
    wire halted;

    integer i;
    integer cycles;
    integer errors;
    integer stall_count;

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

        // ========================================
        // PROGRAM
        // ========================================

        // R1 = 16'h0200
        dut.fetch_stage.instruction_mem.mem[0] = 16'hA204;

        // R1 = 16'h0203
        dut.fetch_stage.instruction_mem.mem[1] = 16'h3243;

        // R2 = 16'h0400
        dut.fetch_stage.instruction_mem.mem[2] = 16'hA408;

        // R2 = 16'h0405
        dut.fetch_stage.instruction_mem.mem[3] = 16'h3485;

        // DOT8 R3, R1, R2
        // (2*4) + (3*5) = 23
        dut.fetch_stage.instruction_mem.mem[4] = 16'hC650;

        // R4 = 16'hFE00
        dut.fetch_stage.instruction_mem.mem[5] = 16'hA9FC;

        // R4 = 16'hFE03
        dut.fetch_stage.instruction_mem.mem[6] = 16'h3903;

        // DOT8 R5, R4, R2
        // (-2*4) + (3*5) = 7
        dut.fetch_stage.instruction_mem.mem[7] = 16'hCB10;

        // Store R4 at memory address 0.
        dut.fetch_stage.instruction_mem.mem[8] = 16'h6800;

        // Load memory address 0 into R6.
        dut.fetch_stage.instruction_mem.mem[9] = 16'h5C00;

        // DOT8 R7, R6, R2
        // Immediately follows LOAD.
        // Must trigger a load-use stall.
        dut.fetch_stage.instruction_mem.mem[10] = 16'hCF90;

        // HALT
        dut.fetch_stage.instruction_mem.mem[11] = 16'hF001;

        // ========================================
        // RESET AND EXECUTION
        // ========================================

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

        // ========================================
        // CHECK PACKED SOURCE REGISTERS
        // ========================================

        if (dut.decode_stage.registers.registers[1] !== 16'h0203) begin
            $display("FAIL: R1 PACKED INPUT");
            errors = errors + 1;
        end
        else
            $display("PASS: R1 = 0203");

        if (dut.decode_stage.registers.registers[2] !== 16'h0405) begin
            $display("FAIL: R2 PACKED INPUT");
            errors = errors + 1;
        end
        else
            $display("PASS: R2 = 0405");

        // ========================================
        // CHECK DOT8 RESULTS
        // ========================================

        if (dut.decode_stage.registers.registers[3] !== 16'h0017) begin
            $display("FAIL: POSITIVE DOT8 RESULT");
            errors = errors + 1;
        end
        else
            $display("PASS: POSITIVE DOT8 = 23");

        if (dut.decode_stage.registers.registers[5] !== 16'h0007) begin
            $display("FAIL: MIXED-SIGN DOT8 RESULT");
            errors = errors + 1;
        end
        else
            $display("PASS: MIXED-SIGN DOT8 = 7");

        // ========================================
        // CHECK STORE AND LOAD
        // ========================================

        if (dut.memory_stage.data_mem.mem[0] !== 16'hFE03) begin
            $display("FAIL: STORE DATA");
            errors = errors + 1;
        end
        else
            $display("PASS: STORE DATA = FE03");

        if (dut.decode_stage.registers.registers[6] !== 16'hFE03) begin
            $display("FAIL: LOADED PACKED VALUE");
            errors = errors + 1;
        end
        else
            $display("PASS: LOAD DATA = FE03");

        // ========================================
        // CHECK DOT8 LOAD-USE HAZARD
        // ========================================

        if (dut.decode_stage.registers.registers[7] !== 16'h0007) begin
            $display("FAIL: DOT8 AFTER LOAD");
            errors = errors + 1;
        end
        else
            $display("PASS: DOT8 AFTER LOAD = 7");

        if (stall_count !== 1) begin
            $display("FAIL: EXPECTED ONE STALL, GOT %0d",
                     stall_count);
            errors = errors + 1;
        end
        else
            $display("PASS: EXACTLY ONE LOAD-USE STALL");

        // ========================================
        // FINAL RESULT
        // ========================================

        if (errors == 0)
            $display("SPECTRA-16 DOT8 INTEGRATION PASSED");
        else
            $display("SPECTRA-16 DOT8 INTEGRATION FAILED: %0d",
                     errors);

        $display("EXECUTION CYCLES: %0d", cycles);
        $display("LOAD-USE STALLS: %0d", stall_count);

        $finish;

    end

endmodule
