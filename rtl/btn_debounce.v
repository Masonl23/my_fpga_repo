`default_nettype none
module btn_debounce 
#(parameter DEBOUNCE_PERIOD_CLKS = 25000)
(input i_clk, i_btn, output o_btn);

// assuming 125MHz clock
localparam START = 0, 
    PRESSED = 1,
    WAIT = 2,
    HIGH = 3;


reg [3:0] r_current_state = START;
reg [31:0] r_deb_counter = '0;
reg r_btn_out;

always @(posedge i_clk) begin
    r_btn_out <= 0;
    case (r_current_state)
        START : begin
            r_current_state <= i_btn ? PRESSED : START;
            
        end
        PRESSED : begin
            r_current_state <= i_btn ? PRESSED : WAIT;
            r_deb_counter <= '0;
        end
        WAIT : begin 
            r_deb_counter <= r_deb_counter + 1'b1;
            if (r_deb_counter >= DEBOUNCE_PERIOD_CLKS) begin 
                r_current_state <= START;
                r_btn_out <= 1;
            end
            else r_current_state <= i_btn ? PRESSED : WAIT;
        end
    endcase
end

assign o_btn = r_btn_out;
endmodule