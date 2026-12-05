`default_nettype none
`timescale 10ns / 1ns

module uart_rx_tb;

  reg CLK = 0;
  always #2 CLK = ~CLK;  // 20 ns half-period, 40 ns period = 25 MHz

  localparam BAUD_RATE    = 115_200;
  localparam IN_CLK       = 25_000_000;
  localparam CLKS_PER_BIT = 217;

  reg wi_reset = 1;
  reg wi_data = 1;  // UART idle is high
  wire wo_data_valid;
  wire [7:0] wo_data;

  uart_rx #(
      .BAUD_RATE(BAUD_RATE),
      .IN_CLK(IN_CLK)
  ) UUT (
      .i_clk(CLK),
      .i_reset(wi_reset),
      .i_data(wi_data),
      .o_data_valid(wo_data_valid),
      .o_data(wo_data)
  );

  task assert_o_data_valid_signal;
    input assert_level;
    begin
      if (wo_data_valid !== assert_level) begin
        $display("ERROR: o_data_valid = %b, expected %b", wo_data_valid, assert_level);
        // $finish;
      end
    end
  endtask

  task send_uart_byte;
    input [7:0] data;
    integer i;
    begin
      // Start bit
      @(negedge CLK);
      wi_data = 1'b0;
      repeat (CLKS_PER_BIT) @(negedge CLK);

      // Data bits, least-significant bit first
      for (i = 0; i < 8; i = i + 1) begin
        wi_data = data[i];
        repeat (CLKS_PER_BIT) @(negedge CLK);
      end

      // Stop bit and return to idle
      wi_data = 1'b1;
      repeat (CLKS_PER_BIT) @(negedge CLK);
    end
  endtask

  task check_received_byte;
    input [7:0] expected;
    integer cycles;
    begin
      cycles = 0;

      // Allow up to 12 bit periods for the receiver to report the byte
      while ((wo_data_valid !== 1'b1) && (cycles < (CLKS_PER_BIT * 12))) begin
        @(posedge CLK);
        cycles = cycles + 1;
      end

      if (wo_data_valid !== 1'b1) $error(1, "ERROR: timed out waiting for received byte");

      if (wo_data !== expected) $error(1, "ERROR: received %h, expected %h", wo_data, expected);

      //   $display("PASS: received byte %h", wo_data);
    end
  endtask

  task send_and_check_byte;
    input [7:0] data;
    begin
      fork
        send_uart_byte(data);
        check_received_byte(data);
      join
    end
  endtask

  // Supports strings up to 32 characters; pass the string length too.
  task send_uart_string;
    input [8*32-1:0] text;
    input [5:0] length;
    integer i;
    begin
      for (i = length - 1; i >= 0; i = i - 1) begin
        send_and_check_byte(text[i*8+:8]);
        $write("%c", text[i*8+:8]);
      end
      $display("");
    end
  endtask

  initial begin
    $dumpfile("uart_rx_tb.vcd");
    $dumpvars(0, uart_rx_tb);

    wi_reset = 0;
    wi_data  = 1;
    repeat (10) @(negedge CLK);

    assert_o_data_valid_signal(0);

    // Observe valid while the byte is being sent
    fork
      send_uart_byte(8'hd5);
      check_received_byte(8'hd5);
    join


    // repeat (10 )@(negedge CLK)

    fork
      send_uart_byte(8'hd0);
      check_received_byte(8'hd0);
    join


    repeat (5) @(negedge CLK);

    $display("Writing string tests to UART: ");
    send_uart_string("Test!",5);
    send_uart_string("this is pretty cool",19);

    $display("End of simulation!");
    $finish;
  end

endmodule

`default_nettype wire
