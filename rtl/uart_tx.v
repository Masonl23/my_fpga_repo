`default_nettype none
module uart_tx (
    input i_clk,
    i_reset,
    i_send,
    input [7:0] i_data,
    output o_sent,
    o_sending,
    o_data
);

    reg ri_send = '0;
    reg r_psend = 0;

  reg [7:0] r_data_out;
  reg [3:0] r_data_out_index = '0;
  reg r_sent = 0, r_data = 1;

  localparam NUM_DATA_BITS = 8;
  localparam IDLE = 0, START_BIT = 1, DATA_BIT = 2, STOP_BIT = 3;
  reg [3:0] r_state = IDLE;

  localparam CLKS_PER_BIT = 217;
  reg [7:0] r_clk_div_counter = '0;


  always @(posedge i_clk) begin
    if (i_reset) begin
      r_data  <= 1;
      r_state <= IDLE;
      r_sent <= 0;
    end else begin
      case (r_state)
        IDLE: begin
          r_sent <= 0;
          r_data <= 1;
          if (i_send) begin
            r_state <= START_BIT;
            r_data <= 0;
            r_data_out <= i_data;
            r_data_out_index <= '0;
            r_clk_div_counter <= 1'b1;
          end
        end
        START_BIT: begin
          r_clk_div_counter <= r_clk_div_counter + 1'b1;
          if (CLK_DIV_HIT) begin
            r_data <= r_data_out[r_data_out_index];
            r_data_out_index <= 1'b1;
            r_state <= DATA_BIT;

            r_clk_div_counter <= '0;
          end
        end
        DATA_BIT: begin
          r_clk_div_counter <= r_clk_div_counter + 1'b1;
          if (CLK_DIV_HIT) begin
            r_data <= r_data_out[r_data_out_index];
            r_data_out_index <= r_data_out_index + 1'b1;

            if (r_data_out_index > NUM_DATA_BITS - 1) begin
              r_state <= STOP_BIT;
              r_data <= 1;
            end

            r_clk_div_counter <= '0;
          end
        end
        STOP_BIT: begin
          r_clk_div_counter <= r_clk_div_counter + 1'b1;
          if (CLK_DIV_HIT) begin
            r_state <= IDLE;
            r_data  <= 1;
            r_sent  <= 1;

            r_clk_div_counter <= '0;
          end
        end
      endcase
    end

  end

  wire CLK_DIV_HIT = r_clk_div_counter >= CLKS_PER_BIT;
  assign o_data = r_data;
  assign o_sending = r_state > IDLE;
  assign o_sent = r_sent;

endmodule
