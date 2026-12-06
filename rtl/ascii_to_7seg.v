`default_nettype none

module ascii_to_7seg (
    input  wire       i_clk,i_mute_seg,
    input  wire [7:0] i_code,   // ASCII character
    output wire  [6:0] o_seg    // {g,f,e,d,c,b,a}, active-low
);

  reg [7:0] ri_code = 8'h20;

  reg [6:0] ro_seg = 7'b1111111;

  always @(posedge i_clk) begin
    ri_code <= i_code;

    case (ri_code)
      // digits
      "0": ro_seg <= 7'b1000000;
      "1": ro_seg <= 7'b1111001;
      "2": ro_seg <= 7'b0100100;
      "3": ro_seg <= 7'b0110000;
      "4": ro_seg <= 7'b0011001;
      "5": ro_seg <= 7'b0010010;
      "6": ro_seg <= 7'b0000010;
      "7": ro_seg <= 7'b1111000;
      "8": ro_seg <= 7'b0000000;
      "9": ro_seg <= 7'b0010000;

      // letters
      "A", "a": ro_seg <= 7'b0001000;
      "B", "b": ro_seg <= 7'b0000011;
      "C":      ro_seg <= 7'b1000110;
      "c":      ro_seg <= 7'b0100111;
      "D", "d": ro_seg <= 7'b0100001;
      "E", "e": ro_seg <= 7'b0000110;
      "F", "f": ro_seg <= 7'b0001110;
      "G":      ro_seg <= 7'b1000010;
      "g":      ro_seg <= 7'b0010000;
      "H":      ro_seg <= 7'b0001001;
      "h":      ro_seg <= 7'b0001011;
      "I":      ro_seg <= 7'b1111001;
      "i":      ro_seg <= 7'b1111011;
      "J", "j": ro_seg <= 7'b1100001;
      "L", "l": ro_seg <= 7'b1000111;
      "N", "n": ro_seg <= 7'b0101011;
      "O":      ro_seg <= 7'b1000000;
      "o":      ro_seg <= 7'b0100011;
      "P", "p": ro_seg <= 7'b0001100;
      "Q", "q": ro_seg <= 7'b0011000;
      "R", "r": ro_seg <= 7'b0101111;
      "S", "s": ro_seg <= 7'b0010010;
      "T", "t": ro_seg <= 7'b0000111;
      "U":      ro_seg <= 7'b1000001;
      "u":      ro_seg <= 7'b1100011;
      "Y", "y": ro_seg <= 7'b0010001;

      // punctuation
      "-": ro_seg <= 7'b0111111;
      "_": ro_seg <= 7'b1110111;
      " ": ro_seg <= 7'b1111111;

      // anything else cannot be shown on seven segments
      default: ro_seg <= 7'b1111111;
    endcase
  end

  assign o_seg = i_mute_seg ? 7'b0111111 : ro_seg;

endmodule
