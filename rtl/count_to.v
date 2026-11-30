`default_nettype none
module count_to(input clk, reset, enable, input [31:0] count_to, output [31:0] count, output count_hit );

    reg [31:0] r_counter;
    always @(posedge clk) begin
        if (reset) begin
            r_counter <= '0;
        end
        else r_counter <= r_counter + (enable ? 1'b1 : 1'b0);
    end


    assign count = r_counter;
    assign count_hit = r_counter == count_to;
endmodule 