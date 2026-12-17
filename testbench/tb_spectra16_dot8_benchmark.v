`timescale 1ns/1ps

module tb_spectra16_dot8_benchmark;

    reg clk;
    reg rst;

    wire [15:0] pc_out;
    wire halted;

    integer i;
    integer cycles;
    integer errors;
    integer retired_count;
    integer dot8_count;
    integer stall_count;
    integer elapsed_cycles;
    integer first_dot_cycle;
    integer last_dot_cycle;
    integer dot8_span_cycles;

    real average_cpi;
    real dot8_throughput;

    spectra16_pipeline_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .halted(halted)
    );

    always #5 clk = ~clk;

    // Collect performance counters.
    always @(negedge clk) begin
        if (!rst) begin
            elapsed_cycles = elapsed_cycles + 1;

            if (dut.memwb_bundle[21] === 1'b1)
                retired_count = retired_count + 1;

            if (dut.hazard_stall === 1'b1)
                stall_count = stall_count + 1;

            // DOT8 instructions write to R3 through R7.
            if (dut.wb_we === 1'b1 &&
                dut.wb_wa >= 3'd3 &&
                dut.wb_wa <= 3'd7) begin

                if (dot8_count == 0)
                    first_dot_cycle = elapsed_cycles;

                dot8_count = dot8_count + 1;
                last_dot_cycle = elapsed_cycles;
            end
        end
    end

    initial begin
        clk = 0;
        rst = 1;

        cycles = 0;
        errors = 0;
        retired_count = 0;
        dot8_count = 0;
        stall_count = 0;
        elapsed_cycles = 0;
        first_dot_cycle = 0;
        last_dot_cycle = 0;
        dot8_span_cycles = 0;

        #1;

        // Fill instruction memory with NOPs.
        for (i = 0; i < 256; i = i + 1)
            dut.fetch_stage.instruction_mem.mem[i] = 16'hF000;

        // R1 = 16'h0203
        dut.fetch_stage.instruction_mem.mem[0] = 16'hA204;
        dut.fetch_stage.instruction_mem.mem[1] = 16'h3243;

        // R2 = 16'h0405
        dut.fetch_stage.instruction_mem.mem[2] = 16'hA408;
        dut.fetch_stage.instruction_mem.mem[3] = 16'h3485;

        // Five consecutive DOT8 operations.
        dut.fetch_stage.instruction_mem.mem[4] = 16'hC650;
        dut.fetch_stage.instruction_mem.mem[5] = 16'hC850;
        dut.fetch_stage.instruction_mem.mem[6] = 16'hCA50;
        dut.fetch_stage.instruction_mem.mem[7] = 16'hCC50;
        dut.fetch_stage.instruction_mem.mem[8] = 16'hCE50;

        // HALT
        dut.fetch_stage.instruction_mem.mem[9] = 16'hF001;

        // Reset and execute.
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

        // Check source registers.
        if (dut.decode_stage.registers.registers[1] !== 16'h0203) begin
            $display("FAIL: R1");
            errors = errors + 1;
        end

        if (dut.decode_stage.registers.registers[2] !== 16'h0405) begin
            $display("FAIL: R2");
            errors = errors + 1;
        end

        // Check all five DOT8 results.
        if (dut.decode_stage.registers.registers[3] !== 16'h0017) begin
            $display("FAIL: R3");
            errors = errors + 1;
        end

        if (dut.decode_stage.registers.registers[4] !== 16'h0017) begin
            $display("FAIL: R4");
            errors = errors + 1;
        end

        if (dut.decode_stage.registers.registers[5] !== 16'h0017) begin
            $display("FAIL: R5");
            errors = errors + 1;
        end

        if (dut.decode_stage.registers.registers[6] !== 16'h0017) begin
            $display("FAIL: R6");
            errors = errors + 1;
        end

        if (dut.decode_stage.registers.registers[7] !== 16'h0017) begin
            $display("FAIL: R7");
            errors = errors + 1;
        end

        // Verify instruction throughput.
        dot8_span_cycles = last_dot_cycle - first_dot_cycle + 1;

        if (dot8_count != 5) begin
            $display("FAIL: EXPECTED 5 DOT8 OPERATIONS, GOT %0d",
                     dot8_count);
            errors = errors + 1;
        end

        if (dot8_span_cycles != 5) begin
            $display("FAIL: DOT8 COMMIT SPAN = %0d",
                     dot8_span_cycles);
            errors = errors + 1;
        end

        if (stall_count != 0) begin
            $display("FAIL: UNEXPECTED STALLS = %0d", stall_count);
            errors = errors + 1;
        end

        if (retired_count != 10) begin
            $display("FAIL: EXPECTED 10 RETIRED INSTRUCTIONS, GOT %0d",
                     retired_count);
            errors = errors + 1;
        end

        // Calculate performance metrics.
        if (retired_count > 0)
            average_cpi = cycles * 1.0 / retired_count;
        else
            average_cpi = 0.0;

        if (dot8_span_cycles > 0)
            dot8_throughput = dot8_count * 1.0 / dot8_span_cycles;
        else
            dot8_throughput = 0.0;

        // Final report.
        $display("------------------------------------");
        $display("SPECTRA-16 DOT8 BENCHMARK");
        $display("------------------------------------");
        $display("EXECUTION CYCLES: %0d", cycles);
        $display("RETIRED INSTRUCTIONS: %0d", retired_count);
        $display("DOT8 OPERATIONS: %0d", dot8_count);
        $display("DOT8 COMMIT SPAN: %0d cycles", dot8_span_cycles);
        $display("DOT8 THROUGHPUT: %0.2f ops/cycle",
                 dot8_throughput);
        $display("AVERAGE CPI: %0.2f", average_cpi);
        $display("LOAD-USE STALLS: %0d", stall_count);

        if (errors == 0)
            $display("SPECTRA-16 DOT8 BENCHMARK PASSED");
        else
            $display("SPECTRA-16 DOT8 BENCHMARK FAILED: %0d",
                     errors);

        $finish;
    end

endmodule
