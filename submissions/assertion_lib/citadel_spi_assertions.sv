// citadel_spi functional assertions

module citadel_spi_assertions(
  input logic       clk_i,
  input logic       rst_ni,
  input logic       sck_o,
  input logic       mosi_o,
  input logic       miso_i,
  input logic [3:0] csn_o,
  input logic [1:0] intr_o,
  input logic       alert_o
);

  // S1: Outputs never X
  property p_sck_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(sck_o);
  endproperty
  a_sck_no_x: assert property(p_sck_no_x);

  property p_mosi_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(mosi_o);
  endproperty
  a_mosi_no_x: assert property(p_mosi_no_x);

  property p_csn_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(csn_o);
  endproperty
  a_csn_no_x: assert property(p_csn_no_x);

  property p_intr_no_x;
    @(posedge clk_i) disable iff (!rst_ni) !$isunknown(intr_o);
  endproperty
  a_intr_no_x: assert property(p_intr_no_x);

  // S2: After reset, all CS lines high (deasserted)
  property p_reset_csn;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 csn_o == 4'hF;
  endproperty
  a_reset_csn: assert property(p_reset_csn);

  // S3: After reset, no interrupts
  property p_reset_intr;
    @(posedge clk_i) $rose(rst_ni) |-> ##1 intr_o == 2'h0;
  endproperty
  a_reset_intr: assert property(p_reset_intr);

  // -------- Cover --------
  c_cs0_active: cover property(@(posedge clk_i) disable iff (!rst_ni) csn_o[0] == 1'b0);
  c_sck_low: cover property(@(posedge clk_i) disable iff (!rst_ni) sck_o == 1'b0);
  c_mosi_high: cover property(@(posedge clk_i) disable iff (!rst_ni) mosi_o == 1'b1);
  c_intr_done: cover property(@(posedge clk_i) disable iff (!rst_ni) intr_o[0]);

endmodule
