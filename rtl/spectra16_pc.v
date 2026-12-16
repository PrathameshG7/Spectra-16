
module spectra16_pc (
    input wire clk,
    input wire rst,
    input wire redirect,
    input wire [15:0] redirect_addr,
    output reg [15:0] pc
);

    always @(posedge clk) begin
        if (rst)
            pc <= 16'h0000;
        else if (redirect)
            pc <= redirect_addr;
        else
            pc <= pc + 16'd1;
    end

endmodule
