// needs to take the probability values from probability.sv and display them on a 7-segment display
// 2 bit encodings to 2 7 seg display values (hex)
module probability_display(
    input logic [1:0] probability,
    output logic [7:0] tens,
    output logic [7:0] ones
);
// commandeers the infrastructure provided in ledandkey.sv
localparam logic [7:0] ZERO = 8'h3F;
localparam logic [7:0] ONE  = 8'h06;
localparam logic [7:0] TWO  = 8'h5B;
localparam logic [7:0] FIVE = 8'h6D;

  always_comb begin
      case (probability)
          2'b00: begin // 0%
              tens = ZERO;
              ones = ZERO;
          end

          2'b01: begin // 25%
              tens = TWO;
              ones = FIVE;
          end

        2'b10: begin // 50%
              tens = FIVE;
              ones = ZERO;
          end

          2'b11: begin // 100% displays as 1.0
              tens = ONE | 8'h80;
              ones = ZERO;
          end

          default: begin
              tens = ZERO;
              ones = ZERO;
          end
        endcase
    end
endmodule