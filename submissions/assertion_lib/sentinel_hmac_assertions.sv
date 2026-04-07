// sentinel_hmac functional assertions

module sentinel_hmac_assertions(
  input logic       clk_i,
  input logic       rst_ni,
  input logic [2:0] intr_o,
  input logic       alert_o
);

  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  property p_alert_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(alert_o);
  endproperty
  a_alert_no_x: assert property(p_alert_no_x);

  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 3'h0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  c_hash_done: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[0]);
  c_fifo_full: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[1]);
  c_msg_done: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[2]);

endmodule
