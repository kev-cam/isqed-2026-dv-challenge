// bastion_gpio functional assertions
// Bind: bind bastion_gpio bastion_gpio_assertions u_gpio_asserts(.*);

module bastion_gpio_assertions(
  input logic        clk_i,
  input logic        rst_ni,
  input logic [31:0] gpio_i,
  input logic [31:0] gpio_o,
  input logic [31:0] gpio_oe_o,
  input logic [31:0] intr_o,
  input logic        alert_o
);

  // G1: alert_o hardwired to 0
  property p_alert_zero;
    @(posedge clk_i) disable iff (!rst_ni) alert_o == 1'b0;
  endproperty
  a_alert_zero: assert property(p_alert_zero);

  // G2: After reset, all outputs are 0 and all OE bits are 0 (input mode)
  property p_reset_outputs;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 (gpio_o == 32'h0 && gpio_oe_o == 32'h0);
  endproperty
  a_reset_outputs: assert property(p_reset_outputs);

  // G3: After reset, all interrupts are clear
  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 32'h0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  // G4: gpio_o is never X (DUT must always drive defined values)
  property p_gpio_o_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(gpio_o);
  endproperty
  a_gpio_o_no_x: assert property(p_gpio_o_no_x);

  // G5: gpio_oe_o is never X
  property p_gpio_oe_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(gpio_oe_o);
  endproperty
  a_gpio_oe_no_x: assert property(p_gpio_oe_no_x);

  // G6: intr_o is never X
  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // -------- Cover properties --------
  c_oe_set: cover property(@(posedge clk_i) disable iff (!rst_ni) |gpio_oe_o);
  c_data_out_set: cover property(@(posedge clk_i) disable iff (!rst_ni) |gpio_o);
  c_intr_fire: cover property(@(posedge clk_i) disable iff (!rst_ni) |intr_o);
  c_all_oe: cover property(@(posedge clk_i) disable iff (!rst_ni) gpio_oe_o == 32'hFFFFFFFF);
  c_all_input: cover property(@(posedge clk_i) disable iff (!rst_ni) gpio_oe_o == 32'h0);

endmodule
