`default_nettype none
`timescale 100 ns / 10 ns

module simple_fifo_tb ();

  parameter DURATION = 10;

  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  parameter FIFO_WIDTH = 8, FIFO_DEPTH = 16;

  wire w_pop, w_push, w_full, w_empty;
  wire [FIFO_WIDTH-1:0] w_data_in, w_data_out, w_capacity;
  simple_fifo #(
      .FIFO_DEPTH(FIFO_DEPTH),
      .FIFO_WIDTH(FIFO_WIDTH)
  ) UUT (
      .i_clk(CLK),
      .i_pop(w_pop),
      .i_push(w_push),
      .i_data(w_data_in),
      .o_full(w_full),
      .o_empty(w_empty),
      .o_data(w_data_out),
      .o_capacity(w_capacity)
  );

  initial begin
    $dumpfile("simple_fifo_tb.vcd");
    $dumpvars(0, simple_fifo_tb);

    #(DURATION) $display("End of simulation");
    $finish;

  end

endmodule
