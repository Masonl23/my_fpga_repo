`default_nettype none
module counter_up_down #(parameter COUNT_TO = 16, 
parameter NUM_BITS = 32, 
parameter UNDERFLOW = 1'b0)
(input i_clk, i_increment, i_decrement, output [7:0] o_count, output o_count_hit);

reg [NUM_BITS-1:0] r_counter = '0;
always @(posedge i_clk) begin
    if (i_increment && r_counter < COUNT_TO) begin
        r_counter <= r_counter + 1'b1;
    end
    else if (i_decrement && (r_counter > 0 || UNDERFLOW)) begin
        r_counter <= r_counter - 1'b1;
    end
 
end


assign o_count = r_counter;
assign o_count_hit = r_counter == COUNT_TO;
endmodule