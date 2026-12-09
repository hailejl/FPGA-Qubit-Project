input logic [1:0] gate_select
probability_display disp_a(
    .probability(p_a),
    .tens(display7),
    .ones(display6)
);

probability_display disp_b(
    .probability(p_b),
    .tens(display5),
    .ones(display4)
);

probability_display disp_c(
    .probability(p_c),
    .tens(display3),
    .ones(display2)
);

probability_display disp_d(
    .probability(p_d),
    .tens(display1),
    .ones(display0)
);