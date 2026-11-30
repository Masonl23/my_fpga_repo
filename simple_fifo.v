module simple_fifo #(parameter FIFO_DEPTH = 16, parameter FIFO_WIDTH = 4)
(input i_clk, i_pop, i_push, 
input [FIFO_WIDTH-1:0] i_data, 
output o_full, o_empty, 
output [FIFO_WIDTH-1:0] o_data, o_capacity);

localparam FULL_INDEX = FIFO_DEPTH-1;

// create ram and indexer
reg [FIFO_WIDTH-1:0] r_ram [FIFO_DEPTH-1 : 0];

reg [$clog2(FIFO_DEPTH)-1:0] r_ram_w_index = '0;
reg [$clog2(FIFO_DEPTH)-1:0] r_ram_r_index = '0;
reg [$clog2(FIFO_DEPTH)-1:0] r_counter = '0;

reg [FIFO_WIDTH-1:0] r_o_data = '0;
reg r_full, r_empty;

always @(posedge i_clk) begin
    // push gets priority over pop
    if (i_push) begin
        if (r_counter < FULL_INDEX) begin
            
            if (r_ram_w_index >= FULL_INDEX) r_ram_w_index <= '0;
            else r_ram_w_index <= r_ram_w_index + 1'b1;

            r_ram[r_ram_w_index] <= i_data;
            r_counter <= r_counter + 1'b1;
        end
    end
    else if (i_pop) begin
        if (r_counter > 0) begin
            r_o_data <= r_ram[r_ram_r_index];
            r_counter <= r_counter - 1'b1;
            if (r_ram_r_index >= FULL_INDEX) r_ram_r_index <= '0;
            else r_ram_r_index <= r_ram_r_index + 1'b1;
        end
    end
end

assign o_capacity = r_counter;
assign o_full = r_counter >= FULL_INDEX;
assign o_empty = r_counter > 0;

assign o_data = r_o_data;
endmodule