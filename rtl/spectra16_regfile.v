
module spectra16_regfile (
    input wire clk,
    input wire rst,

    // Write port
    input wire we,
    input wire [2:0] wa,
    input wire [15:0] wd,

    // Read port 1
    input wire [2:0] ra1,
    output wire [15:0] rd1,

    // Read port 2
    input wire [2:0] ra2,
    output wire [15:0] rd2
);

    reg [15:0] registers [0:7];
    integer i;

    // Asynchronous reads
    assign rd1 = registers[ra1];
    assign rd2 = registers[ra2];

    // Synchronous reset and write
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 16'h0000;
        end
        else if (we) begin
            registers[wa] <= wd;
        end
    end

endmodule
