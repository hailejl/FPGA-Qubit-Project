module hadamard(
    input logic signed [15:0] a_re, a_im, // |00>
    input logic signed [15:0] b_re, b_im, // |01>
    input logic signed [15:0] c_re, c_im, // |10>
    input logic signed [15:0] d_re, d_im, // |11>
    input logic target, // selects which qubit the Hadamard gate acts on (0 for leftmost, 1 for rightmost)
    output logic signed [15:0] a_re_out, a_im_out,
    output logic signed [15:0] b_re_out, b_im_out,
    output logic signed [15:0] c_re_out, c_im_out,
    output logic signed [15:0] d_re_out, d_im_out
);

localparam logic signed [32:0] INV_SQRT2 = 33'sd11585; // representation of 1/sqrt(2) in fixed-point format,
// accounting for overflow (preserves intermediate calculation)
always_comb begin
  if(target == 0) begin
    // Hadamard acts on the leftmost qubit
    a_re_out = 16'(((a_re + c_re) * INV_SQRT2) >>> 14);
    a_im_out = 16'(((a_im + c_im) * INV_SQRT2) >>> 14);
    b_re_out = 16'(((b_re + d_re) * INV_SQRT2) >>> 14);
    b_im_out = 16'(((b_im + d_im) * INV_SQRT2) >>> 14);
    c_re_out = 16'(((a_re - c_re) * INV_SQRT2) >>> 14);
    c_im_out = 16'(((a_im - c_im) * INV_SQRT2) >>> 14);
    d_re_out = 16'(((b_re - d_re) * INV_SQRT2) >>> 14);
    d_im_out = 16'(((b_im - d_im) * INV_SQRT2) >>> 14);
  end
  else begin
    // Hadamard acts on the rightmost qubit
    a_re_out = 16'(((a_re + b_re) * INV_SQRT2) >>> 14);
    a_im_out = 16'(((a_im + b_im) * INV_SQRT2) >>> 14);
    b_re_out = 16'(((a_re - b_re) * INV_SQRT2) >>> 14);
    b_im_out = 16'(((a_im - b_im) * INV_SQRT2) >>> 14);
    c_re_out = 16'(((c_re + d_re) * INV_SQRT2) >>> 14);
    c_im_out = 16'(((c_im + d_im) * INV_SQRT2) >>> 14);
    d_re_out = 16'(((c_re - d_re) * INV_SQRT2) >>> 14);
    d_im_out = 16'(((c_im - d_im) * INV_SQRT2) >>> 14);
  end
end

endmodule