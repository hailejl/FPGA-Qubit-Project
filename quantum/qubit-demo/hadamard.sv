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

    // For a normalized input, |x +/- y| <= sqrt(2), so Q14 sums fit
    // in a signed 16-bit word. Select the pair before multiplying.
    localparam logic signed [15:0] INV_SQRT2 = 16'sd11585;
    logic signed [15:0] sum_a_re, sum_a_im, sum_b_re, sum_b_im;
    logic signed [15:0] sum_c_re, sum_c_im, sum_d_re, sum_d_im;

    function automatic logic signed [15:0] scale(input logic signed [15:0] x);
        logic signed [31:0] product;
        begin
            product = x * INV_SQRT2;
            scale = 16'(product >>> 14);
        end
    endfunction

    always_comb begin
        if (target == 0) begin
            sum_a_re = a_re + c_re;
            sum_a_im = a_im + c_im;
            sum_b_re = b_re + d_re;
            sum_b_im = b_im + d_im;
            sum_c_re = a_re - c_re;
            sum_c_im = a_im - c_im;
            sum_d_re = b_re - d_re;
            sum_d_im = b_im - d_im;
        end else begin
            sum_a_re = a_re + b_re;
            sum_a_im = a_im + b_im;
            sum_b_re = a_re - b_re;
            sum_b_im = a_im - b_im;
            sum_c_re = c_re + d_re;
            sum_c_im = c_im + d_im;
            sum_d_re = c_re - d_re;
            sum_d_im = c_im - d_im;
        end
    end

    assign a_re_out = scale(sum_a_re);
    assign a_im_out = scale(sum_a_im);
    assign b_re_out = scale(sum_b_re);
    assign b_im_out = scale(sum_b_im);
    assign c_re_out = scale(sum_c_re);
    assign c_im_out = scale(sum_c_im);
    assign d_re_out = scale(sum_d_re);
    assign d_im_out = scale(sum_d_im);
endmodule
