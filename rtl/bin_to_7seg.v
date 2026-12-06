`default_nettype none
module bin_to_7seg (
    input        clk,
    input  [3:0] bin_in,
    input        mute_seg,
    output [6:0] seg_out
);

  reg [6:0] r_seg_out;
  always @(posedge clk) begin
    case (bin_in)
      4'h0: r_seg_out <= 7'b1000000;
      4'h1: r_seg_out <= 7'b1111001;
      4'h2: r_seg_out <= 7'b0100100;
      4'h3: r_seg_out <= 7'b0110000;
      4'h4: r_seg_out <= 7'b0011001;
      4'h5: r_seg_out <= 7'b0010010;
      4'h6: r_seg_out <= 7'b0000010;
      4'h7: r_seg_out <= 7'b1111000;
      4'h8: r_seg_out <= 7'b0000000;
      4'h9: r_seg_out <= 7'b0010000;
      4'hA: r_seg_out <= 7'b0001000;
      4'hB: r_seg_out <= 7'b0000011;
      4'hC: r_seg_out <= 7'b1000110;
      4'hD: r_seg_out <= 7'b0100001;
      4'hE: r_seg_out <= 7'b0000110;
      4'hF: r_seg_out <= 7'b0001110;
      default: r_seg_out <= 7'b0111111;
    endcase
  end

  assign seg_out = mute_seg ? 7'b0111111 : r_seg_out;
endmodule
