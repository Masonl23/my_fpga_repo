`default_nettype none
module uart_rx #(parameter BAUD_RATE = 115_200,parameter IN_CLK = 25_000_000)
 (input i_clk, i_reset, i_data, output o_data_valid, output [7:0] o_data);

    // generate the new slow clock
    localparam CLK_PER_BIT = 217;
    reg [7:0] r_clk_counter = '0;

    // state machine once the new clock is generated
    localparam IDLE = 0,
    START_BIT = 1,
    DATA_BIT = 2,
    STOP_BIT = 3,
    DONE = 4;

    localparam NUM_DATA_BITS = 8;
    reg [3:0] r_data_bit_index = '0;
    reg [3:0] r_state = IDLE;
    reg [7:0] r_value_in = '0;
    reg r_data_valid = '0;

    always @(posedge i_clk) begin
        r_data_valid <= '0;
        
        if (i_reset) begin
            r_state <= IDLE;
            r_data_bit_index <= '0;
            r_clk_counter <= '0;
            // we can reset the r_value in but we dont care
        end else begin
            case (r_state)
                IDLE : begin
                    r_state <= i_data ? IDLE : START_BIT;
                    r_clk_counter <= 1'b1;
                    r_data_bit_index <= '0;
                end
                START_BIT : begin 
                    r_state <= START_BIT;
                    r_clk_counter <= r_clk_counter + 1'b1;
                    if (r_clk_counter >= CLK_PER_BIT) begin
                        r_state <= DATA_BIT;

                        r_value_in[r_data_bit_index] <= i_data;
                        r_data_bit_index <= r_data_bit_index + 1'b1;
                        
                        r_clk_counter <= '0;
                    end
                end
                DATA_BIT : begin
                    r_state <= DATA_BIT;
                    r_clk_counter <= r_clk_counter + 1'b1;
                    
                    if (r_clk_counter >= CLK_PER_BIT) begin                        
                        r_value_in[r_data_bit_index] <= i_data;
                        r_data_bit_index <= r_data_bit_index + 1'b1;

                        if (r_data_bit_index >= NUM_DATA_BITS-1) r_state <= STOP_BIT;

                        r_clk_counter <= '0;
                    end
                end
                STOP_BIT : begin
                    r_clk_counter <= r_clk_counter + 1'b1;
                    r_state <= STOP_BIT;

                    if (r_clk_counter >= CLK_PER_BIT) begin
                        if (i_data) r_data_valid <= '1;
                        r_state <= IDLE;

                        r_clk_counter <= '0;
                    end
                end

            endcase 
        end // end if 
    end // end always @(posedge clk)

    wire CLK_DIV_HIT = r_clk_counter >= CLK_PER_BIT;

    assign o_data = r_value_in;
    assign o_data_valid = r_data_valid;
endmodule