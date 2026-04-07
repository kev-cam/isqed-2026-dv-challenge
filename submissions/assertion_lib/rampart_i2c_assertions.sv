// rampart_i2c functional assertions

module rampart_i2c_assertions(
  input logic        clk_i,
  input logic        rst_ni,
  input logic        sda_i,
  input logic        sda_o,
  input logic        sda_oe_o,
  input logic        scl_i,
  input logic        scl_o,
  input logic        scl_oe_o,
  input logic [15:0] intr_o,
  input logic        alert_o
);

  // I1: Outputs never X
  property p_sda_o_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(sda_o);
  endproperty
  a_sda_o_no_x: assert property(p_sda_o_no_x);

  property p_sda_oe_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(sda_oe_o);
  endproperty
  a_sda_oe_no_x: assert property(p_sda_oe_no_x);

  property p_scl_o_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(scl_o);
  endproperty
  a_scl_o_no_x: assert property(p_scl_o_no_x);

  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // I2: After reset, both lines released (oe=0)
  property p_reset_oe;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 (sda_oe_o == 1'b0 && scl_oe_o == 1'b0);
  endproperty
  a_reset_oe: assert property(p_reset_oe);

  // I3: After reset, no interrupts
  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 16'h0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  // -------- Cover --------
  c_sda_drive: cover property(@(posedge clk_i) disable iff (!rst_ni) sda_oe_o);
  c_scl_drive: cover property(@(posedge clk_i) disable iff (!rst_ni) scl_oe_o);
  c_intr_nak: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[4]);
  c_intr_trans_complete: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[9]);

endmodule
