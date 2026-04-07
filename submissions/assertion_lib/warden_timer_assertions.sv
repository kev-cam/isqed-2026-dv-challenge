// warden_timer functional assertions

module warden_timer_assertions(
  input logic       clk_i,
  input logic       rst_ni,
  input logic [2:0] intr_o,
  input logic       alert_o
);

  // T1: intr_o has valid bits
  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // T2: alert_o is never X
  property p_alert_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(alert_o);
  endproperty
  a_alert_no_x: assert property(p_alert_no_x);

  // T3: After reset, no interrupts pending
  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 3'h0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  // T4: After reset, no alert
  property p_reset_alert;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 alert_o == 1'b0;
  endproperty
  a_reset_alert: assert property(p_reset_alert);

  // -------- Cover --------
  c_timer0_intr: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[0]);
  c_timer1_intr: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[1]);
  c_wd_bark: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[2]);
  c_wd_bite_alert: cover property(@(posedge clk_i) disable iff (!rst_ni) alert_o);

endmodule
