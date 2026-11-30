`default_nettype none
`timescale 100 ns / 10 ns

module simple_fifo_tb ();

  parameter DURATION = 10;

  reg CLK = 0;
  always #0.5 CLK = ~CLK;

  parameter FIFO_WIDTH = 8, FIFO_DEPTH = 16;

  reg w_pop = 1'b0, w_push = 1'b0;
  wire w_full, w_empty;
  reg [FIFO_WIDTH-1:0] w_data_in = '0;
  wire [FIFO_WIDTH-1:0] w_data_out, w_capacity;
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

  task write_data(input [FIFO_WIDTH-1:0] data);
    begin
      @(posedge CLK);
      w_data_in = data;
      w_push = 1'b1;

      @(negedge CLK);
      w_push = 1'b0;
      if (w_empty) begin
        $display("Error: FIFO is empty after write");
      end
    end
  endtask

  task read_data(input [FIFO_WIDTH-1:0] expected_data);
    begin
      @(posedge CLK);
      w_pop  = 1'b1;
      w_push = 1'b0;

      @(negedge CLK);
      w_pop = 1'b0;
      if (w_data_out !== expected_data) begin
        $display("Error: Expected %d, got %d", expected_data, w_data_out);
      end else begin
        $display("PASS: Read data: %d", w_data_out);
      end
    end
  endtask

  task assert_fifo_size(input [FIFO_WIDTH-1:0] expected_size);
    begin
      if (w_capacity !== expected_size) begin
        $display("Error: Expected FIFO size %d, got %d", expected_size, w_capacity);
      end
      if (expected_size == 0 && !w_empty) begin
        $display("Error: FIFO should be empty but is not");
      end
      if (expected_size > 0 && w_empty) begin
        $display("Error: FIFO should not be empty but is");
      end
      if (expected_size == FIFO_DEPTH && !w_full) begin
        $display("Error: FIFO should be full but is not");
      end
      if (expected_size < FIFO_DEPTH && w_full) begin
        $display("Error: FIFO should not be full but is");
      end
    end
  endtask

  task assert_fifo_full;
    begin
      if (!w_full) begin
        $display("Error: FIFO should be full but is not");
      end else begin
        if (w_capacity != FIFO_DEPTH) begin
          $display("Error: FIFO is full but capacity is %d, expected %d", w_capacity, FIFO_DEPTH);
        end else begin
          $display("PASS: FIFO is full with capacity %d", w_capacity);
        end
      end
    end
  endtask

  task assert_fifo_not_full;
    begin
      if (w_full) begin
        $display("Error: FIFO should not be full but is");
      end else begin
        $display("PASS: FIFO is full");
      end
    end
  endtask

  task read_write_n(input integer timesAdd);
    begin
      for (int i = 0; i < timesAdd; i++) begin
        write_data(i);
      end
      for (int i = 0; i < timesAdd; i++) begin
        read_data(i);
      end
    end
  endtask

  initial begin
    $dumpfile("simple_fifo_tb.vcd");
    $dumpvars(0, simple_fifo_tb);

    assert_fifo_size(0);

    // add 2 and remove 2
    write_data(8'hAA);
    assert_fifo_size(1);
    write_data(8'hBB);
    assert_fifo_size(2);
    read_data(8'hAA);
    assert_fifo_size(1);
    read_data(8'hBB);
    assert_fifo_size(0);
    $display("Finished writing and reading 2 items");

    read_write_n(5);
    $display("Finished writing and reading 5 items");

    // add the max amount of items
    for (int i = 0; i < FIFO_DEPTH; i++) begin
      assert_fifo_size(i);
      write_data(i + 1);
      $display("Wrote data: %d", i + 1);
      assert_fifo_size(i + 1);
    end
    assert_fifo_full();
    assert_fifo_size(FIFO_DEPTH);

    // remove all items
    for (int i = 0; i < FIFO_DEPTH; i++) begin
      assert_fifo_size(FIFO_DEPTH - i);
      read_data(i + 1);
      assert_fifo_size(FIFO_DEPTH - i - 1);
    end

    assert_fifo_size(0);
    // what happens if push and pop at the same time? push should win
    @(posedge CLK);
    w_data_in = 8'hFF;
    w_push = 1'b1;
    w_pop = 1'b1;

    @(negedge CLK);
    w_push = 1'b0;
    w_pop  = 1'b0;

    @(posedge CLK);
    assert_fifo_size(1);
    read_data(8'hFF);
    assert_fifo_size(0);

    // now add items and go past size
    for (int i = 0; i < FIFO_DEPTH; i++) begin
      assert_fifo_size(i);
      write_data(i + 1);
      $display("Wrote data: %d", i + 1);
      assert_fifo_size(i + 1);
    end

    assert_fifo_size(FIFO_DEPTH);
    assert_fifo_full();
    write_data(8'hFF);
    assert_fifo_size(FIFO_DEPTH);
    assert_fifo_full();
    write_data(8'hF1);
    assert_fifo_size(FIFO_DEPTH);
    assert_fifo_full();
    write_data(8'hF2);
    assert_fifo_size(FIFO_DEPTH);
    assert_fifo_full();
    write_data(8'hF3);
    assert_fifo_size(FIFO_DEPTH);
    assert_fifo_full();

    // remove all items
    for (int i = 0; i < FIFO_DEPTH; i++) begin
      assert_fifo_size(FIFO_DEPTH - i);
      read_data(i + 1);
      assert_fifo_size(FIFO_DEPTH - i - 1);
    end
    $display("finished removing all items");
    assert_fifo_size(0);
    assert_fifo_not_full();

    #(DURATION) $display("End of simulation");
    $finish;

  end

endmodule
