module phase(
    input logic signed [15:0] a_re, a_im, // |00>
    input logic signed [15:0] b_re, b_im, // |01>
    input logic signed [15:0] c_re, c_im, // |10>
    input logic signed [15:0] d_re, d_im, // |11>
    input logic target, // selects which qubit the phase gate acts on (0 for leftmost, 1 for rightmost)
    output logic signed [15:0] a_re_out, a_im_out,
    output logic signed [15:0] b_re_out, b_im_out,
    output logic signed [15:0] c_re_out, c_im_out,
    output logic signed [15:0] d_re_out, d_im_out
);

assign a_re_out = a_re; // factor out bc |00> is unaffected, |11> is always affected by the phase gate
assign a_im_out = a_im;
assign d_re_out = -d_im;
assign d_im_out = d_re;

always_comb begin // applies a phase shift to |10> and |11>
if(target == 0) begin
     // gate acts on the leftmost (first) qubit
    b_re_out = b_re;
    b_im_out = b_im;
    c_re_out = -c_im;
    c_im_out = c_re;
end
else begin
    b_re_out = -b_im; // applies a phase shift to |01> and |11>
    b_im_out = b_re;
    c_re_out = c_re;
    c_im_out = c_im;
end
end
endmodule