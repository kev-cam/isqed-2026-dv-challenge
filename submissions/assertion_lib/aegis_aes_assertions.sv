// aegis_aes functional assertions

module aegis_aes_assertions(
  input logic       clk_i,
  input logic       rst_ni,
  input logic       intr_o,
  input logic       alert_o
);

  // A1: intr_o never X
  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // A2: alert_o never X
  property p_alert_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(alert_o);
  endproperty
  a_alert_no_x: assert property(p_alert_no_x);

  // A3: After reset, intr_o is 0
  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 1'b0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  // -------- Cover --------
  c_intr_done: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o);

endmodule
