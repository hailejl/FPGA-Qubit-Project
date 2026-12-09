module CNOT(
    input logic signed [15:0] a_re, a_im, // |00>
    input logic signed [15:0] b_re, b_im, // |01>
    input logic signed [15:0] c_re, c_im, // |10>
    input logic signed [15:0] d_re, d_im, // |11>
    output logic signed [15:0] a_re_out, a_im_out,
    output logic signed [15:0] b_re_out, b_im_out,
    output logic signed [15:0] c_re_out, c_im_out,
    output logic signed [15:0] d_re_out, d_im_out
);
always_comb begin // swaps |10> and |11>'s amplitudes
    a_re_out = a_re;
    a_im_out = a_im;
    b_re_out = b_re;
    b_im_out = b_im;
    c_re_out = d_re;
    c_im_out = d_im;
    d_re_out = c_re;
    d_im_out = c_im;
end
endmodule