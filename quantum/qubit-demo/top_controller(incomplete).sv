// incomplete version

module top_controller #(
    parameter integer DEBOUNCE_CYCLES = 60000  // 10 ms at 6 MHz
) (
    input logic clk, reset,
    input logic [7:0] keys,
    output logic [7:0] leds,
    output logic [7:0] display7, display6, display5, display4,
    output logic [7:0] display3, display2, display1, display0
);
    // The panel driver maps the leftmost key to bit 7.
    localparam logic [7:0] RESET_KEY = 8'h80, H0 = 8'h40, H1 = 8'h20,
                           CX = 8'h10, S0 = 8'h08, S1 = 8'h04, MEASURE = 8'h02;

    // Accept one stable button per press, then require a stable release.
    localparam integer COUNT_BITS = $clog2(DEBOUNCE_CYCLES + 1);
    logic [COUNT_BITS-1:0] count;
    logic [7:0] candidate, command;
    logic armed;
    always_ff @(posedge clk) begin
        command <= 0;
        if (reset) begin
            count <= 0;
            candidate <= 0;
            armed <= 1;
        end else if (keys != candidate) begin
            candidate <= keys;
            count <= 0;
        end else if (count < COUNT_BITS'(DEBOUNCE_CYCLES)) begin
            count <= count + 1'b1;
            if (count == COUNT_BITS'(DEBOUNCE_CYCLES - 1)) begin
                if (armed)
                    command <= candidate;
                armed <= (candidate == 0);
            end
        end
    end

    // Packed vectors keep all eight Q14 components together through the mux.
    typedef struct packed {
        logic signed [15:0] a_re, a_im, b_re, b_im;
        logic signed [15:0] c_re, c_im, d_re, d_im;
    } state_t;
    state_t current, next_state, h_result, s_result, cx_result, collapsed;
    logic [1:0] p_a, p_b, p_c, p_d, outcome;
    logic write_enable, measure_write;
    wire state_reset = reset || (command == RESET_KEY);

    quantum_register state_reg (
        .clk(clk), .reset(state_reset), .write_enable(write_enable),
        .a_re_next(next_state.a_re), .a_im_next(next_state.a_im),
        .b_re_next(next_state.b_re), .b_im_next(next_state.b_im),
        .c_re_next(next_state.c_re), .c_im_next(next_state.c_im),
        .d_re_next(next_state.d_re), .d_im_next(next_state.d_im),
        .a_re(current.a_re), .a_im(current.a_im),
        .b_re(current.b_re), .b_im(current.b_im),
        .c_re(current.c_re), .c_im(current.c_im),
        .d_re(current.d_re), .d_im(current.d_im)
    );

    hadamard h_gate (
        .target(command == H1),
        .a_re(current.a_re), .a_im(current.a_im),
        .b_re(current.b_re), .b_im(current.b_im),
        .c_re(current.c_re), .c_im(current.c_im),
        .d_re(current.d_re), .d_im(current.d_im),
        .a_re_out(h_result.a_re), .a_im_out(h_result.a_im),
        .b_re_out(h_result.b_re), .b_im_out(h_result.b_im),
        .c_re_out(h_result.c_re), .c_im_out(h_result.c_im),
        .d_re_out(h_result.d_re), .d_im_out(h_result.d_im)
    );

    phase s_gate (
        .target(command == S1),
        .a_re(current.a_re), .a_im(current.a_im),
        .b_re(current.b_re), .b_im(current.b_im),
        .c_re(current.c_re), .c_im(current.c_im),
        .d_re(current.d_re), .d_im(current.d_im),
        .a_re_out(s_result.a_re), .a_im_out(s_result.a_im),
        .b_re_out(s_result.b_re), .b_im_out(s_result.b_im),
        .c_re_out(s_result.c_re), .c_im_out(s_result.c_im),
        .d_re_out(s_result.d_re), .d_im_out(s_result.d_im)
    );

    CNOT cx_gate (
        .a_re(current.a_re), .a_im(current.a_im),
        .b_re(current.b_re), .b_im(current.b_im),
        .c_re(current.c_re), .c_im(current.c_im),
        .d_re(current.d_re), .d_im(current.d_im),
        .a_re_out(cx_result.a_re), .a_im_out(cx_result.a_im),
        .b_re_out(cx_result.b_re), .b_im_out(cx_result.b_im),
        .c_re_out(cx_result.c_re), .c_im_out(cx_result.c_im),
        .d_re_out(cx_result.d_re), .d_im_out(cx_result.d_im)
    );

    probability probabilities (
        .p_a(p_a), .p_b(p_b), .p_c(p_c), .p_d(p_d),
        .a_re(current.a_re), .a_im(current.a_im),
        .b_re(current.b_re), .b_im(current.b_im),
        .c_re(current.c_re), .c_im(current.c_im),
        .d_re(current.d_re), .d_im(current.d_im)
    );

    measurement sample_state (
        .clk(clk), .measure_pressed(command == MEASURE),
        .p_a(p_a), .p_b(p_b), .p_c(p_c), .p_d(p_d),
        .measure_write(measure_write), .outcome(outcome),
        .a_re_out(collapsed.a_re), .a_im_out(collapsed.a_im),
        .b_re_out(collapsed.b_re), .b_im_out(collapsed.b_im),
        .c_re_out(collapsed.c_re), .c_im_out(collapsed.c_im),
        .d_re_out(collapsed.d_re), .d_im_out(collapsed.d_im)
    );

    always_comb begin
        write_enable = 1'b1;
        case (command)
            H0, H1: next_state = h_result;
            S0, S1: next_state = s_result;
            CX:     next_state = cx_result;
            MEASURE: begin
                next_state = collapsed;
                write_enable = measure_write;
            end
            default: begin
                next_state = current;
                write_enable = 1'b0;
            end
        endcase
    end

    // LEDs 1 and 2 show the two measured bits. LED 7 marks a valid result.
    always_ff @(posedge clk) begin
        if (state_reset)
            leds <= 0;
        else if (measure_write)
            leds <= {outcome, 4'b0000, 2'b10};
        else if (write_enable)
            leds <= 0;
    end

    probability_display disp_a (.probability(p_a), .tens(display7), .ones(display6));
    probability_display disp_b (.probability(p_b), .tens(display5), .ones(display4));
    probability_display disp_c (.probability(p_c), .tens(display3), .ones(display2));
    probability_display disp_d (.probability(p_d), .tens(display1), .ones(display0));
endmodule
