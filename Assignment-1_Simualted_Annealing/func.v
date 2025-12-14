module cost_fn #(parameter FRAC = 12)
(
   input  signed [15:0] x,     // Q4.12
    output signed [31:0] cost
);
    // sign-extend to 48 bits for safe multiplication
    wire signed [47:0] x_ext = {{32{x[15]}}, x}; // 48-bit

    // x2 = (x * x) >> FRAC  => keep wide
    wire signed [47:0] x2 = (x_ext * x_ext) >>> FRAC;   // Q8.12 (wide)
    wire signed [47:0] x4 = (x2 * x2) >>> FRAC;         // Q16.12 (wide)

    // constants in Q4.12 (48-bit)
    localparam signed [47:0] C5 = -(5 <<< FRAC);  // -5.0
    localparam signed [47:0] C4 =  (4 <<< FRAC);  // +4.0

    wire signed [47:0] term1 = x4;                        // Q16.12
    wire signed [47:0] term2 = (C5 * x2) >>> FRAC;        // Q8.12
    wire signed [47:0] term3 = C4;                        // Q4.12

    // sum in wide domain
    wire signed [47:0] sumw = term1 + term2 + term3;

    // Narrow to 32 bits for output (keep sign)
    // sumw has fractional FRAC bits; take bits [31:0]
    assign cost = sumw[31:0];

endmodule
