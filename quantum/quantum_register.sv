module quantum_register(
    input logic signed [15:0] a_re_next, a_im_next,
    input logic signed [15:0] b_re_next, b_im_next,
    input logic signed [15:0] c_re_next, c_im_next,
    input logic signed [15:0] d_re_next, d_im_next, 
    output logic signed [15:0] a_re, a_im, 
    output logic signed [15:0] b_re, b_im,
    output logic signed [15:0] c_re, c_im,
    output logic signed [15:0] d_re, d_im,
    input logic clk, reset, write_enable
);
always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
        a_re <= 16'sd16384;
        a_im <= 16'sd0;
        b_re <= 16'sd0;
        b_im <= 16'sd0;
        c_re <= 16'sd0;
        c_im <= 16'sd0;
        d_re <= 16'sd0;
        d_im <= 16'sd0;
    end
    else if (write_enable) begin
        a_re <= a_re_next;
        a_im <= a_im_next;
        b_re <= b_re_next;
        b_im <= b_im_next;
        c_re <= c_re_next;
        c_im <= c_im_next;
        d_re <= d_re_next;
        d_im <= d_im_next;
    end
    
end
endmodule