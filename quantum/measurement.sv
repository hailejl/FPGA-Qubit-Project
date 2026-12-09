// joint computational-basis measurement
// connect the outputs to the quantum register's next-state mux
// measure_pressed must be a debounced, one-clock pulse to prevent multiple measurements per press
module measurement (
    input  logic clk,
    input  logic measure_pressed,
    input  logic [1:0] p_a, p_b, p_c, p_d,
    output logic measure_write,
    output logic [1:0] outcome,
    output logic signed [15:0] a_re_out, a_im_out,
    output logic signed [15:0] b_re_out, b_im_out,
    output logic signed [15:0] c_re_out, c_im_out,
    output logic signed [15:0] d_re_out, d_im_out
);
    localparam logic signed [15:0] ONE = 16'sd16384;

    // keeps advancing even during quantum-state reset
    logic [15:0] lfsr = 16'hACE1;
    always_ff @(posedge clk) begin
        if (lfsr[0])
            lfsr <= (lfsr >> 1) ^ 16'hB400;
        else
            lfsr <= lfsr >> 1;
    end

    // convert the display codes to a count of equally likely slots out of four
    function automatic logic [4:0] quarters(input logic [1:0] code);
        case (code)
            2'b00: quarters = 5'd0;
            2'b01: quarters = 5'd1;
            2'b10: quarters = 5'd2;
            2'b11: quarters = 5'd4;
        endcase
    endfunction

    logic [4:0] slot, end_a, end_b, end_c, total;
    assign slot = {3'b000, lfsr[1:0]};
    assign end_a = quarters(p_a);
    assign end_b = end_a + quarters(p_b);
    assign end_c = end_b + quarters(p_c);
    assign total = end_c + quarters(p_d);

    // only commit a sample when the probabilities sum to one
    assign measure_write = measure_pressed && (total == 5'd4);

    // these are live candidates so capture them on the same edge as measure_write
    always_comb begin
        if (slot < end_a)
            outcome = 2'b00;
        else if (slot < end_b)
            outcome = 2'b01;
        else if (slot < end_c)
            outcome = 2'b10;
        else
            outcome = 2'b11;
    end

    // the selected basis state has one real amplitude of +1 in Q14
    assign a_re_out = (outcome == 2'b00) ? ONE : 16'sd0;
    assign b_re_out = (outcome == 2'b01) ? ONE : 16'sd0;
    assign c_re_out = (outcome == 2'b10) ? ONE : 16'sd0;
    assign d_re_out = (outcome == 2'b11) ? ONE : 16'sd0;
    assign a_im_out = 16'sd0;
    assign b_im_out = 16'sd0;
    assign c_im_out = 16'sd0;
    assign d_im_out = 16'sd0;
endmodule
