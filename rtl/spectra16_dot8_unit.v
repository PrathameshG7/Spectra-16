
module spectra16_dot8_unit (
    input wire [15:0] a,
    input wire [15:0] b,
    output wire [15:0] result
);

    // Extract and sign-extend the low INT8 lanes.
    wire signed [15:0] a_low;
    wire signed [15:0] b_low;

    assign a_low = {{8{a[7]}}, a[7:0]};
    assign b_low = {{8{b[7]}}, b[7:0]};

    // Extract and sign-extend the high INT8 lanes.
    wire signed [15:0] a_high;
    wire signed [15:0] b_high;

    assign a_high = {{8{a[15]}}, a[15:8]};
    assign b_high = {{8{b[15]}}, b[15:8]};

    // Calculate both signed products.
    wire signed [31:0] product_low_full;
    wire signed [31:0] product_high_full;

    assign product_low_full = a_low * b_low;
    assign product_high_full = a_high * b_high;

    wire signed [15:0] product_low;
    wire signed [15:0] product_high;

    assign product_low = product_low_full[15:0];
    assign product_high = product_high_full[15:0];

    // Add products using a 17-bit intermediate.
    wire signed [16:0] sum;

    assign sum =
        {product_high[15], product_high} +
        {product_low[15], product_low};

    // The architectural destination is 16 bits.
    assign result = sum[15:0];

endmodule
