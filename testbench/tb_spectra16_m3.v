
`timescale 1ns/1ps

module tb_spectra16_m3;

    reg clk;
    reg rst;

    // Program counter
    reg redirect;
    reg [15:0] redirect_addr;
    wire [15:0] pc;

    // Instruction memory
    wire [15:0] instruction;

    // Data memory
    reg write_enable;
    reg [7:0] address;
    reg [15:0] write_data;
    wire [15:0] read_data;

    integer errors;

    spectra16_pc pc_unit (
        .clk(clk),
        .rst(rst),
        .redirect(redirect),
        .redirect_addr(redirect_addr),
        .pc(pc)
    );

    spectra16_instruction_memory instruction_mem (
        .address(pc[7:0]),
        .instruction(instruction)
    );

    spectra16_data_memory data_mem (
        .clk(clk),
        .rst(rst),
        .write_enable(write_enable),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task check_pc;
        input [15:0] expected;
        begin
            #1;
            if (pc !== expected) begin
                $display("FAIL PC expected=%h got=%h",
                         expected, pc);
                errors = errors + 1;
            end
        end
    endtask

    task check_data;
        input [15:0] expected;
        begin
            #1;
            if (read_data !== expected) begin
                $display("FAIL MEMORY expected=%h got=%h",
                         expected, read_data);
                errors = errors + 1;
            end
        end
    endtask

    initial begin

        clk = 0;
        rst = 0;
        redirect = 0;
        redirect_addr = 0;
        write_enable = 0;
        address = 0;
        write_data = 0;
        errors = 0;

        // Reset processor and data memory
        rst = 1;

        @(posedge clk);
        #1;
        rst = 0;

        check_pc(16'h0000);
        $display("PASS: PC RESET");

        // Sequential execution
        @(posedge clk);
        #1;
        check_pc(16'h0001);

        @(posedge clk);
        #1;
        check_pc(16'h0002);

        $display("PASS: PC INCREMENT");

        // Branch / jump redirection
        @(negedge clk);
        redirect = 1;
        redirect_addr = 16'h0010;

        @(posedge clk);
        #1;
        redirect = 0;

        check_pc(16'h0010);
        $display("PASS: PC REDIRECT");

        // Load sample instructions into ROM
        instruction_mem.mem[16] = 16'h1234;
        instruction_mem.mem[17] = 16'hABCD;

        #1;
        if (instruction !== 16'h1234) begin
            $display("FAIL: INSTRUCTION MEMORY");
            errors = errors + 1;
        end
        else
            $display("PASS: INSTRUCTION MEMORY");

        // Write data memory
        @(negedge clk);
        address = 8'd5;
        write_data = 16'hBEEF;
        write_enable = 1;

        @(posedge clk);
        #1;
        write_enable = 0;

        check_data(16'hBEEF);
        $display("PASS: DATA MEMORY WRITE/READ");

        // Test independent memory addresses
        @(negedge clk);
        address = 8'd6;
        write_data = 16'hCAFE;
        write_enable = 1;

        @(posedge clk);
        #1;
        write_enable = 0;

        address = 8'd5;
        check_data(16'hBEEF);

        address = 8'd6;
        check_data(16'hCAFE);

        $display("PASS: MEMORY ADDRESS ISOLATION");

        // Test disabled write
        @(negedge clk);
        address = 8'd5;
        write_data = 16'h9999;
        write_enable = 0;

        @(posedge clk);
        #1;

        check_data(16'hBEEF);
        $display("PASS: MEMORY WRITE ENABLE");

        if (errors == 0)
            $display("ALL M3 TESTS PASSED");
        else
            $display("M3 TESTS FAILED: %0d", errors);

        $finish;

    end

endmodule
