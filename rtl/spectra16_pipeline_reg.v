
module spectra16_pipeline_reg #(
    parameter WIDTH = 16
)(
    input wire clk,
    input wire rst,
    input wire enable,
    input wire flush,

    input wire [WIDTH-1:0] data_in,
    output reg [WIDTH-1:0] data_out
);

    always @(posedge clk) begin

        if (rst)
            data_out <= {WIDTH{1'b0}};

        else if (flush)
            data_out <= {WIDTH{1'b0}};

        else if (enable)
            data_out <= data_in;

    end

endmodule
