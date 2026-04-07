// TL-UL Protocol Assertions
// Bind to any DUT that uses the TL-UL bus interface (all 7 DUTs in this challenge)
//
// Usage:
//   bind nexus_uart tl_ul_assertions u_tl_ul_assertions(.*);
//
// These assertions enforce the TL-UL handshake protocol per spec.

module tl_ul_assertions(
  input logic        clk_i,
  input logic        rst_ni,
  input logic        tl_a_valid_i,
  input logic        tl_a_ready_o,
  input logic [2:0]  tl_a_opcode_i,
  input logic [31:0] tl_a_address_i,
  input logic [31:0] tl_a_data_i,
  input logic [3:0]  tl_a_mask_i,
  input logic [7:0]  tl_a_source_i,
  input logic [1:0]  tl_a_size_i,
  input logic        tl_d_valid_o,
  input logic        tl_d_ready_i,
  input logic [2:0]  tl_d_opcode_o,
  input logic [31:0] tl_d_data_o,
  input logic [7:0]  tl_d_source_o,
  input logic        tl_d_error_o
);

  // -------- A-channel handshake --------

  // A1: When tl_a_valid is asserted, the request signals must be stable
  // until handshake completes (not X, not unknown).
  property p_a_valid_no_x;
    @(posedge clk_i) disable iff (!rst_ni)
      tl_a_valid_i |-> !$isunknown(tl_a_opcode_i) &&
                       !$isunknown(tl_a_address_i) &&
                       !$isunknown(tl_a_size_i) &&
                       !$isunknown(tl_a_source_i);
  endproperty
  a_a_valid_no_x: assert property(p_a_valid_no_x);

  // A2: tl_a_valid must remain asserted until tl_a_ready (no spurious deassertion)
  property p_a_valid_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && !tl_a_ready_o) |=> tl_a_valid_i;
  endproperty
  a_a_valid_stable: assert property(p_a_valid_stable);

  // A3: While valid+!ready, the request fields must not change
  property p_a_addr_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && !tl_a_ready_o) |=> $stable(tl_a_address_i);
  endproperty
  a_a_addr_stable: assert property(p_a_addr_stable);

  property p_a_opcode_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && !tl_a_ready_o) |=> $stable(tl_a_opcode_i);
  endproperty
  a_a_opcode_stable: assert property(p_a_opcode_stable);

  property p_a_data_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && !tl_a_ready_o) |=> $stable(tl_a_data_i);
  endproperty
  a_a_data_stable: assert property(p_a_data_stable);

  property p_a_source_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && !tl_a_ready_o) |=> $stable(tl_a_source_i);
  endproperty
  a_a_source_stable: assert property(p_a_source_stable);

  // A4: Opcode must be a valid TL-UL opcode (0=PutFullData, 1=PutPartialData, 4=Get)
  property p_a_opcode_valid;
    @(posedge clk_i) disable iff (!rst_ni)
      tl_a_valid_i |-> (tl_a_opcode_i == 3'd0 ||
                       tl_a_opcode_i == 3'd1 ||
                       tl_a_opcode_i == 3'd4);
  endproperty
  a_a_opcode_valid: assert property(p_a_opcode_valid);

  // A5: Size must be 0, 1, or 2 (1, 2, or 4 bytes)
  property p_a_size_valid;
    @(posedge clk_i) disable iff (!rst_ni)
      tl_a_valid_i |-> (tl_a_size_i <= 2'd2);
  endproperty
  a_a_size_valid: assert property(p_a_size_valid);

  // -------- D-channel handshake --------

  // D1: When tl_d_valid is asserted, response signals must not be X
  property p_d_valid_no_x;
    @(posedge clk_i) disable iff (!rst_ni)
      tl_d_valid_o |-> !$isunknown(tl_d_opcode_o) &&
                       !$isunknown(tl_d_data_o) &&
                       !$isunknown(tl_d_source_o) &&
                       !$isunknown(tl_d_error_o);
  endproperty
  a_d_valid_no_x: assert property(p_d_valid_no_x);

  // D2: tl_d_valid must remain asserted until tl_d_ready
  property p_d_valid_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_d_valid_o && !tl_d_ready_i) |=> tl_d_valid_o;
  endproperty
  a_d_valid_stable: assert property(p_d_valid_stable);

  // D3: Response fields stable while waiting for ready
  property p_d_data_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_d_valid_o && !tl_d_ready_i) |=> $stable(tl_d_data_o);
  endproperty
  a_d_data_stable: assert property(p_d_data_stable);

  property p_d_opcode_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_d_valid_o && !tl_d_ready_i) |=> $stable(tl_d_opcode_o);
  endproperty
  a_d_opcode_stable: assert property(p_d_opcode_stable);

  property p_d_source_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_d_valid_o && !tl_d_ready_i) |=> $stable(tl_d_source_o);
  endproperty
  a_d_source_stable: assert property(p_d_source_stable);

  property p_d_error_stable;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_d_valid_o && !tl_d_ready_i) |=> $stable(tl_d_error_o);
  endproperty
  a_d_error_stable: assert property(p_d_error_stable);

  // D4: Response opcode must be valid (0=AccessAck, 1=AccessAckData)
  property p_d_opcode_valid;
    @(posedge clk_i) disable iff (!rst_ni)
      tl_d_valid_o |-> (tl_d_opcode_o == 3'd0 || tl_d_opcode_o == 3'd1);
  endproperty
  a_d_opcode_valid: assert property(p_d_opcode_valid);

  // -------- Request/response correspondence --------

  // R1: Source ID echoed: response source must match a previously-sent request source
  // (Simplified: source matches the most recent request source)
  property p_source_echo;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && tl_a_ready_o) ##[1:5] tl_d_valid_o |->
        (tl_d_source_o == $past(tl_a_source_i, 1) ||
         tl_d_source_o == $past(tl_a_source_i, 2) ||
         tl_d_source_o == $past(tl_a_source_i, 3) ||
         tl_d_source_o == $past(tl_a_source_i, 4) ||
         tl_d_source_o == $past(tl_a_source_i, 5));
  endproperty
  // Note: source echo is design-dependent; commented out as it can have FPs
  // a_source_echo: assert property(p_source_echo);

  // R2: Get requests get AccessAckData responses; Put requests get AccessAck
  property p_response_opcode_match;
    @(posedge clk_i) disable iff (!rst_ni)
      (tl_a_valid_i && tl_a_ready_o && tl_a_opcode_i == 3'd4) ##[1:10]
        (tl_d_valid_o && tl_d_ready_i) |-> (tl_d_opcode_o == 3'd1);
  endproperty
  // a_response_opcode_match: assert property(p_response_opcode_match);

  // -------- Coverage (cover properties) --------

  // C1: Cover successful Get
  c_get_handshake: cover property(@(posedge clk_i) disable iff (!rst_ni)
    tl_a_valid_i && tl_a_ready_o && tl_a_opcode_i == 3'd4);

  // C2: Cover successful Put
  c_put_handshake: cover property(@(posedge clk_i) disable iff (!rst_ni)
    tl_a_valid_i && tl_a_ready_o && tl_a_opcode_i == 3'd0);

  // C3: Cover error response
  c_error_response: cover property(@(posedge clk_i) disable iff (!rst_ni)
    tl_d_valid_o && tl_d_error_o);

  // C4: Cover backpressure (valid waiting for ready)
  c_a_backpressure: cover property(@(posedge clk_i) disable iff (!rst_ni)
    tl_a_valid_i && !tl_a_ready_o);

  c_d_backpressure: cover property(@(posedge clk_i) disable iff (!rst_ni)
    tl_d_valid_o && !tl_d_ready_i);

endmodule
