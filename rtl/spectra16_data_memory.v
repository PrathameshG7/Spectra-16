
module spectra16_data_memory (
    input wire clk,
    input wire rst,

    input wire write_enable,
    input wire [7:0] address,
    input wire [15:0] write_data,

    output wire [15:0] read_data
);

    reg [15:0] mem [0:255];
    integer i;

    // Read stored data
    assign read_data = mem[address];

    // Write data on clock edge
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 256; i = i + 1)
                mem[i] <= 16'h0000;
        end
        else if (write_enable) begin
            mem[address] <= write_data;
        end
    end

endmodule
