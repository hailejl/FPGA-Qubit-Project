// Paramaterized register file with three ports.  Based on model in Harris & Harris
// ! This is already done --- Do not make any changes!
module register_file
#(parameter WORDSIZE = 32,
  parameter NUMREGS =  32)
(   input  logic        clock,                      // clock
    input  logic        reset,                      // reset
    input  logic        we3,                        // write enable (to write to reg[a3] on rising clock)
    input  logic [ $clog2(NUMREGS)-1:0] a1, a2, a3, // read/write addresses
    input  logic [WORDSIZE-1:0] wd3,                // write data
    output logic [WORDSIZE-1:0] rd1, rd2);          // rd1 = reg[a1], rd2 = reg[a2]

    // ! This is already done --- Do not make any changes!

    // Actual storage / array
    logic [WORDSIZE-1:0] rf[NUMREGS-1:0];

    always_ff @(posedge clock, posedge reset)
        if (reset) begin
            rf[0] <= 0;
            rf[1] <= 1;
            rf[2] <= 2;
            rf[3] <= 3;
            rf[4] <= 'hA;
        end
        else if (we3) rf[a3] <= wd3;

    // Read values
    assign rd1 = rf[a1];
    assign rd2 = rf[a2];

endmodule
