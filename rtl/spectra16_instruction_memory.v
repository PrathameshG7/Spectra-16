
module spectra16_instruction_memory (
    input wire [7:0] address,
    output wire [15:0] instruction
);

    reg [15:0] mem [0:255];
    integer i;

    // Initialise all instruction memory locations
    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 16'h0000;
    end

    // Asynchronous instruction read
    assign instruction = mem[address];

endmodule
