module top (
    output wire tm_strobe,
    output wire tm_clock,
    inout  wire tm_dio
);
    wire clock;
    wire [7:0] keys;

    // Nominal 48 MHz divided by eight.
    SB_HFOSC #(.CLKHF_DIV("0b11")) oscillator (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clock)
    );

    logic reset = 1'b1;
    always_ff @(posedge clock)
        reset <= 1'b0;

    wire [7:0] leds;
    wire [7:0] display7, display6, display5, display4;
    wire [7:0] display3, display2, display1, display0;

    ledandkey panel (
        .clock(clock), .reset(reset), .keys(keys), .leds(leds),
        .tm_strobe(tm_strobe), .tm_clock(tm_clock), .tm_dio(tm_dio),
        .display7(display7), .display6(display6), .display5(display5), .display4(display4),
        .display3(display3), .display2(display2), .display1(display1), .display0(display0)
    );

    top_controller controller (
        .clk(clock), .reset(reset), .keys(keys), .leds(leds),
        .display7(display7), .display6(display6), .display5(display5), .display4(display4),
        .display3(display3), .display2(display2), .display1(display1), .display0(display0)
    );
endmodule
