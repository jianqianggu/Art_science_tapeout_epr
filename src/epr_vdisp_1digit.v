`default_nettype none
`timescale 1ns/1ps
// epr_vdisp_1digit.v - contract voltage on ONE 7-segment digit.
//   EPR AVS, step index 0 = 15.0 V ... 26 = 28.0 V: the last digit of the
//   volts, dp = ".5" (index bit 0). From 20 V up the digit blinks:
//     15.0 V -> "5"   15.5 V -> "5."   19.5 V -> "9."        (steady)
//     20.0 V -> "0"   25.5 V -> "5."   28.0 V -> "8"         (blinking)
//   5 V -> "-",  no power -> blank,  output fault -> "E" (all steady)
// blink_off is the off part of the blink cycle (from the top level).
// Segment order {g,f,e,d,c,b,a}, active high (Tiny Tapeout demo board:
// uo_out[6:0] = a..g, uo_out[7] = dp).
module epr_vdisp_1digit (
    input  wire [1:0] mode,            // 0 no power, 1 5 V, 2 EPR AVS
    input  wire [4:0] v_idx,           // 0 = 15.0 V ... 26 = 28.0 V
    input  wire       fault,
    input  wire       blink_off,
    output reg  [6:0] seg,
    output wire       dp
);
    wire [3:0] k     = v_idx[4:1];                          // whole volts - 15
    wire       tw    = !fault && (mode == 2'd2) && (k >= 4'd5);   // 20 V and up: blink
    wire       hide  = tw && blink_off;
    wire [3:0] units = tw ? (k - 4'd5) : (k + 4'd5);        // last digit of the volts

    always @(*) begin
        if (fault)                      seg = 7'b1111001;   // E
        else if (mode == 2'd0 || hide)  seg = 7'b0000000;   // blank
        else if (mode == 2'd1)          seg = 7'b1000000;   // -
        else case (units)
            4'd0:  seg = 7'b0111111;
            4'd1:  seg = 7'b0000110;
            4'd2:  seg = 7'b1011011;
            4'd3:  seg = 7'b1001111;
            4'd4:  seg = 7'b1100110;
            4'd5:  seg = 7'b1101101;
            4'd6:  seg = 7'b1111101;
            4'd7:  seg = 7'b0000111;
            4'd8:  seg = 7'b1111111;
            default: seg = 7'b1101111;  // 9
        endcase
    end
    assign dp = !fault && (mode == 2'd2) && v_idx[0] && !hide;
endmodule
