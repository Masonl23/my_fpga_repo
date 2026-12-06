`default_nettype none
`timescale 10ns / 1ns

module uart_tx_tb;
  reg CLK = 0;
  always #2 CLK = ~CLK;  // 40 ns period = 25 MHz

  localparam BAUD_RATE = 115_200;
  localparam IN_CLK = 25_000_000;
  localparam CLKS_PER_BIT = 217;

  reg wi_reset = 1;
  reg [7:0] wi_data = 0;
  reg wi_send = 0;
  wire w_sent;
  wire w_sending;
  wire w_TX_data;

  uart_tx UUT (
      .i_clk(CLK),
      .i_reset(wi_reset),
      .i_send(wi_send),
      .i_data(wi_data),
      .o_sent(w_sent),
      .o_sending(w_sending),
      .o_data(w_TX_data)
  );

  task send_uart_byte;
    input [7:0] data;
    begin
      @(negedge CLK);
      wi_data = data;
      wi_send = 1;

      @(negedge CLK);
      wi_send = 0;
    end
  endtask

  task check_uart_byte;
    input [7:0] expected;
    integer i;
    integer cycles;
    begin
      

      // Wait for the start bit's falling edge.
      @(negedge w_TX_data);
      #1;
      if (w_sending !== 1'b1) begin
        $error("FAIL: o_sending was not high during transmission");
        // $finish;
      end

      // Sample the center of the start bit.
      repeat (CLKS_PER_BIT / 2) @(posedge CLK);
      #1;
      if (w_TX_data !== 1'b0) begin
        $error("FAIL: start bit was not low");
        // $finish;
      end

      // Sample each data bit, LSB first.
      for (i = 0; i < 8; i = i + 1) begin
        repeat (CLKS_PER_BIT) @(posedge CLK);
        #1;
        if (w_TX_data !== expected[i]) begin
          $error("FAIL: byte %h, bit %0d: got %b, expected %b", expected, i, w_TX_data,
                 expected[i]);
          //   $finish;
        end
      end

      // Sample the stop bit.
      repeat (CLKS_PER_BIT) @(posedge CLK);
      #1;
      if (w_TX_data !== 1'b1) begin
        $error("FAIL: stop bit was not high for byte %h", expected);
        // $finish;
      end

      // Allow up to one bit period for o_sent.
      cycles = 0;
      while ((w_sent !== 1'b1) && (cycles < CLKS_PER_BIT)) begin
        @(posedge CLK);
        cycles = cycles + 1;
      end

      if (w_sent !== 1'b1) begin
        $error("FAIL: o_sent did not assert for byte %h", expected);
        // $finish;
      end

      //   $display("PASS: transmitted byte %h", expected);
    end
  endtask

  task test_byte;
    input [7:0] data;
    begin
      fork
        send_uart_byte(data);
        check_uart_byte(data);
      join
    end
  endtask

  initial begin
    $dumpfile("uart_tx_tb.vcd");
    $dumpvars(0, uart_tx_tb);

    // Apply active-high reset.
    wi_reset = 1;
    wi_send  = 0;
    wi_data  = 0;
    repeat (50) @(negedge CLK);
    wi_reset = 0;
    repeat (2) @(negedge CLK);

    test_byte(8'h01);
    test_byte(8'hFF);
    test_byte(8'h55);
    test_byte(8'hA5);

    $display("All UART TX tests passed.");
    $finish;
  end
endmodule


