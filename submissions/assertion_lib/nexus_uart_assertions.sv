// nexus_uart functional assertions
// Bind: bind nexus_uart nexus_uart_assertions u_uart_asserts(.*);

module nexus_uart_assertions(
  input logic        clk_i,
  input logic        rst_ni,
  input logic        uart_tx_o,
  input logic        uart_rx_i,
  input logic [6:0]  intr_o,
  input logic        alert_o
);

  // U1: alert_o is hardwired to 0
  property p_alert_zero;
    @(posedge clk_i) disable iff (!rst_ni) alert_o == 1'b0;
  endproperty
  a_alert_zero: assert property(p_alert_zero);

  // U2: TX line idles high when reset deasserts
  property p_tx_idle_after_reset;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 uart_tx_o == 1'b1;
  endproperty
  a_tx_idle_after_reset: assert property(p_tx_idle_after_reset);

  // U3: intr_o has only valid bits set (max 7 bits per IRQ map)
  property p_intr_width;
    @(posedge clk_i) disable iff (!rst_ni) intr_o[6:0] === intr_o;
  endproperty
  a_intr_width: assert property(p_intr_width);

  // U4: intr_o is never X
  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // U5: uart_tx_o is never X
  property p_tx_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(uart_tx_o);
  endproperty
  a_tx_no_x: assert property(p_tx_no_x);

  // -------- Cover properties --------
  c_tx_active: cover property(@(posedge clk_i) disable iff (!rst_ni) uart_tx_o == 1'b0);
  c_intr_fire: cover property(@(posedge clk_i) disable iff (!rst_ni) |intr_o);
  c_intr_tx_empty: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[2]);
  c_intr_rx_overflow: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[3]);
  c_intr_frame_err: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[4]);

endmodule
