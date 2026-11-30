`default_nettype none
module count_to_reset(input clk, reset, enable, input [31:0] count_to, output [31:0] count, output count_hit );

    reg [31:0] r_counter;
    reg r_count_hit;
    always @(posedge clk) begin
        r_count_hit <= 0;
        if (reset) begin
            r_counter <= '0;
        end
        else begin
            if (r_counter >= count_to) begin
                r_counter <= '0;
                r_count_hit <= 1;
            end
            else begin
                r_counter <= r_counter + (enable ? 1'b1 : 1'b0);
            end
        end
    end
    assign count = r_counter;
    assign count_hit = r_count_hit;
endmodule 