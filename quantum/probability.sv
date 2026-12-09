module probability(
    input logic signed [15:0] a_re, a_im, // |00>
    input logic signed [15:0] b_re, b_im, // |01>
    input logic signed [15:0] c_re, c_im, // |10>
    input logic signed [15:0] d_re, d_im, // |11>

    output logic [1:0] p_a,
    output logic [1:0] p_b,
    output logic [1:0] p_c,
    output logic [1:0] p_d
);

    // probability encodings
    localparam logic [1:0] P_ZERO    = 2'b00; // 0%
    localparam logic [1:0] P_QUARTER = 2'b01; // 25%
    localparam logic [1:0] P_HALF    = 2'b10; // 50%
    localparam logic [1:0] P_ONE     = 2'b11; // 100%

    // ignore small residual amplitudes from fixed-point rounding
    localparam logic signed [15:0] THRESHOLD = 16'sd100;

    logic a_active, b_active, c_active, d_active;
    logic [2:0] active_count;
    logic [1:0] probability_value;

    // determine which complex amplitudes are nonzero
    assign a_active = (a_re > THRESHOLD) || (a_re < -THRESHOLD) ||
                      (a_im > THRESHOLD) || (a_im < -THRESHOLD);

    assign b_active = (b_re > THRESHOLD) || (b_re < -THRESHOLD) ||
                      (b_im > THRESHOLD) || (b_im < -THRESHOLD);

    assign c_active = (c_re > THRESHOLD) || (c_re < -THRESHOLD) ||
                      (c_im > THRESHOLD) || (c_im < -THRESHOLD);

    assign d_active = (d_re > THRESHOLD) || (d_re < -THRESHOLD) ||
                      (d_im > THRESHOLD) || (d_im < -THRESHOLD);

    // count nonzero amplitudes
    assign active_count = {2'b00, a_active}
                        + {2'b00, b_active}
                        + {2'b00, c_active}
                        + {2'b00, d_active};
    always_comb begin
        case (active_count)
            3'd1:    probability_value = P_ONE;
            3'd2:    probability_value = P_HALF;
            3'd4:    probability_value = P_QUARTER;
            default: probability_value = P_ZERO;
        endcase
    end

    // assign probabilities to respective basis states
    assign p_a = a_active ? probability_value : P_ZERO;
    assign p_b = b_active ? probability_value : P_ZERO;
    assign p_c = c_active ? probability_value : P_ZERO;
    assign p_d = d_active ? probability_value : P_ZERO;

endmodule