//      // verilator_coverage annotation
        module citadel_spi
          import dv_common_pkg::*;
        (
 003058   input  logic        clk_i,
 000029   input  logic        rst_ni,
 000488   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~000340   input  logic [2:0]  tl_a_opcode_i,
~000386   input  logic [31:0] tl_a_address_i,
~000073   input  logic [31:0] tl_a_data_i,
 000029   input  logic [3:0]  tl_a_mask_i,
%000000   input  logic [7:0]  tl_a_source_i,
~000029   input  logic [1:0]  tl_a_size_i,
 000488   output logic        tl_d_valid_o,
 000347   input  logic        tl_d_ready_i,
~000040   output logic [2:0]  tl_d_opcode_o,
~000033   output logic [31:0] tl_d_data_o,
%000000   output logic [7:0]  tl_d_source_o,
%000000   output logic        tl_d_error_o,
 000416   output logic        sclk_o,
~000033   output logic [3:0]  csn_o,
 000062   output logic        mosi_o,
%000005   input  logic        miso_i,
%000002   output logic [3:0]  intr_o,
%000000   output logic        alert_o
        );
        
          localparam logic [31:0] ADDR_CTRL         = 32'h00;
          localparam logic [31:0] ADDR_STATUS       = 32'h04;
          localparam logic [31:0] ADDR_CONFIGOPTS   = 32'h08;
          localparam logic [31:0] ADDR_CSID         = 32'h0C;
          localparam logic [31:0] ADDR_COMMAND      = 32'h10;
          localparam logic [31:0] ADDR_TXDATA       = 32'h14;
          localparam logic [31:0] ADDR_RXDATA       = 32'h18;
          localparam logic [31:0] ADDR_ERROR_ENABLE = 32'h1C;
          localparam logic [31:0] ADDR_ERROR_STATUS = 32'h20;
          localparam logic [31:0] ADDR_INTR_STATE   = 32'h24;
          localparam logic [31:0] ADDR_INTR_ENABLE  = 32'h28;
          localparam logic [31:0] ADDR_INTR_TEST    = 32'h2C;
        
          localparam int unsigned TX_FIFO_DEPTH = 16;
          localparam int unsigned RX_FIFO_DEPTH = 16;
          localparam int unsigned CMD_FIFO_DEPTH = 4;
        
          typedef enum logic [2:0] {
            FSM_IDLE,
            FSM_CS_SETUP,
            FSM_DATA_XFER,
            FSM_CS_HOLD,
            FSM_CS_IDLE
          } spi_fsm_e;
        
          typedef enum logic [1:0] {
            DIR_TX   = 2'd0,
            DIR_RX   = 2'd1,
            DIR_BIDIR = 2'd2
          } spi_dir_e;
        
 000024   logic        reg_spien;
 000024   logic        reg_output_en;
~000017   logic [15:0] reg_clkdiv;
%000002   logic [3:0]  reg_csn_lead;
%000002   logic [3:0]  reg_csn_trail;
%000002   logic [3:0]  reg_csn_idle;
%000003   logic        reg_cpol;
%000003   logic        reg_cpha;
%000003   logic [1:0]  reg_csid;
%000002   logic [2:0]  reg_error_enable;
%000002   logic [2:0]  reg_error_status;
~000030   logic [3:0]  reg_intr_state;
%000002   logic [3:0]  reg_intr_enable;
%000001   logic [3:0]  reg_intr_test;
        
%000007   logic [7:0]  tx_fifo_mem [TX_FIFO_DEPTH];
~000029   logic [3:0]  tx_fifo_wptr;
~000021   logic [3:0]  tx_fifo_rptr;
~000037   logic [4:0]  tx_fifo_cnt;
%000001   logic        tx_fifo_full;
 000022   logic        tx_fifo_empty;
 000045   logic        tx_fifo_push;
 000029   logic        tx_fifo_pop;
 000024   logic [7:0]  tx_fifo_wdata;
 000020   logic [7:0]  tx_fifo_rdata;
        
%000002   logic [7:0]  rx_fifo_mem [RX_FIFO_DEPTH];
~000010   logic [3:0]  rx_fifo_wptr;
%000002   logic [3:0]  rx_fifo_rptr;
~000010   logic [4:0]  rx_fifo_cnt;
%000001   logic        rx_fifo_full;
%000004   logic        rx_fifo_empty;
 000018   logic        rx_fifo_push;
%000002   logic        rx_fifo_pop;
%000006   logic [7:0]  rx_fifo_wdata;
%000003   logic [7:0]  rx_fifo_rdata;
        
%000002   logic [1:0]  cmd_fifo_mem_direction [CMD_FIFO_DEPTH];
%000001   logic        cmd_fifo_mem_csaat     [CMD_FIFO_DEPTH];
%000000   logic [1:0]  cmd_fifo_mem_speed     [CMD_FIFO_DEPTH];
%000002   logic [8:0]  cmd_fifo_mem_len       [CMD_FIFO_DEPTH];
~000025   logic [1:0]  cmd_fifo_wptr;
~000025   logic [1:0]  cmd_fifo_rptr;
~000034   logic [2:0]  cmd_fifo_cnt;
%000002   logic        cmd_fifo_full;
 000029   logic        cmd_fifo_empty;
 000034   logic        cmd_fifo_push;
 000034   logic        cmd_fifo_pop;
%000003   logic [1:0]  cmd_fifo_wdata_direction;
%000001   logic        cmd_fifo_wdata_csaat;
%000000   logic [1:0]  cmd_fifo_wdata_speed;
%000002   logic [8:0]  cmd_fifo_wdata_len;
%000005   logic [1:0]  cmd_fifo_rdata_direction;
%000002   logic        cmd_fifo_rdata_csaat;
%000000   logic [1:0]  cmd_fifo_rdata_speed;
%000004   logic [8:0]  cmd_fifo_rdata_len;
        
 000065   spi_fsm_e    fsm_state;
 000065   spi_fsm_e    fsm_next;
        
~000851   logic [15:0] clk_div_cnt;
 000747   logic        clk_div_tick;
 000025   logic        clk_div_active;
 000416   logic        sclk_int;
~000010   logic [3:0]  timing_cnt;
 000061   logic        timing_done;
        
%000002   logic [1:0]  active_cmd_direction;
%000001   logic        active_cmd_csaat;
%000000   logic [1:0]  active_cmd_speed;
%000002   logic [8:0]  active_cmd_len;
 000033   logic        active_cmd_valid;
~000010   logic [8:0]  byte_cnt;
 000207   logic [2:0]  bit_cnt;
 000062   logic [7:0]  shift_tx;
%000006   logic [7:0]  shift_rx;
 000051   logic        byte_done;
 000033   logic        segment_done;
 000030   logic        need_tx;
%000004   logic        need_rx;
%000003   logic        tx_underflow_evt;
%000001   logic        rx_overflow_evt;
%000004   logic        cmd_invalid_evt;
        
%000004   logic [2:0]  error_status_set;
%000001   logic [2:0]  error_status_clr;
~000033   logic [3:0]  intr_state_set;
%000002   logic [3:0]  intr_state_clr;
        
 000032   logic        spi_done_evt;
        
 000488   logic        tl_req_valid;
 000148   logic        tl_is_write;
 000340   logic        tl_is_read;
~000386   logic [31:0] tl_addr;
~000073   logic [31:0] tl_wdata;
~000411   logic [31:0] tl_rdata;
%000000   logic        tl_error;
%000000   logic [7:0]  tl_source;
        
 000488   logic        pending_resp;
~000033   logic [31:0] resp_data;
%000000   logic [7:0]  resp_source;
%000000   logic        resp_error;
 000040   logic        resp_is_read;
        
 000439   logic        leading_edge;
 000388   logic        trailing_edge;
 000439   logic        sample_edge;
 000388   logic        output_edge;
 000034   logic        first_bit_out;
        
 016740   always_comb begin
~016740     tl_req_valid = tl_a_valid_i & tl_a_ready_o;
~016740     tl_is_write  = tl_req_valid & ((tl_a_opcode_i == 3'd0) | (tl_a_opcode_i == 3'd1));
 016740     tl_is_read   = tl_req_valid & (tl_a_opcode_i == 3'd4);
 016740     tl_addr      = {tl_a_address_i[31:2], 2'b00};
 016740     tl_wdata     = tl_a_data_i;
 016740     tl_source    = tl_a_source_i;
          end
        
 016740   always_comb begin
~016740     tl_a_ready_o = !pending_resp | tl_d_ready_i;
          end
        
 016740   always_comb begin
 016740     tl_rdata = 32'h0;
 016740     tl_error = 1'b0;
        
 016740     case (tl_addr)
 013980       ADDR_CTRL: begin
 013980         tl_rdata = {30'h0, reg_output_en, reg_spien};
              end
 001914       ADDR_STATUS: begin
 001914         tl_rdata = {16'h0,
 001914                     cmd_fifo_empty, cmd_fifo_full,
 001914                     rx_fifo_cnt[3:0], rx_fifo_empty, rx_fifo_full,
 001914                     tx_fifo_cnt[3:0], tx_fifo_empty, tx_fifo_full,
 001914                     (fsm_state != FSM_IDLE), (fsm_state == FSM_IDLE)};
              end
 000150       ADDR_CONFIGOPTS: begin
 000150         tl_rdata = {2'b00, reg_cpha, reg_cpol,
 000150                     reg_csn_idle, reg_csn_trail, reg_csn_lead, reg_clkdiv};
              end
 000060       ADDR_CSID: begin
 000060         tl_rdata = {30'h0, reg_csid};
              end
 000216       ADDR_COMMAND: begin
 000216         tl_rdata = 32'h0;
              end
 000270       ADDR_TXDATA: begin
 000270         tl_rdata = 32'h0;
              end
 000012       ADDR_RXDATA: begin
 000012         tl_rdata = {24'h0, rx_fifo_rdata};
              end
 000030       ADDR_ERROR_ENABLE: begin
 000030         tl_rdata = {29'h0, reg_error_enable};
              end
 000048       ADDR_ERROR_STATUS: begin
 000048         tl_rdata = {29'h0, reg_error_status};
              end
 000030       ADDR_INTR_STATE: begin
 000030         tl_rdata = {28'h0, reg_intr_state};
              end
 000018       ADDR_INTR_ENABLE: begin
 000018         tl_rdata = {28'h0, reg_intr_enable};
              end
 000012       ADDR_INTR_TEST: begin
 000012         tl_rdata = {28'h0, reg_intr_test};
              end
%000000       default: begin
%000000         tl_rdata = 32'h0;
              end
            endcase
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       pending_resp <= 1'b0;
 000173       resp_data    <= 32'h0;
 000173       resp_source  <= 8'h0;
 000173       resp_error   <= 1'b0;
 000173       resp_is_read <= 1'b0;
 002913     end else begin
 002425       if (pending_resp & tl_d_ready_i) begin
 000488         pending_resp <= 1'b0;
              end
 002425       if (tl_req_valid) begin
 000488         pending_resp <= 1'b1;
 000488         resp_data    <= tl_rdata;
 000488         resp_source  <= tl_source;
 000488         resp_error   <= tl_error;
 000488         resp_is_read <= tl_is_read;
              end
            end
          end
        
 016740   always_comb begin
 016740     tl_d_valid_o  = pending_resp;
 016740     tl_d_data_o   = resp_data;
 016740     tl_d_source_o = resp_source;
 016740     tl_d_error_o  = resp_error;
 016740     tl_d_opcode_o = resp_is_read ? 3'd1 : 3'd0;
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_spien     <= 1'b0;
 000173       reg_output_en <= 1'b0;
 002887     end else if (tl_is_write && (tl_addr == ADDR_CTRL)) begin
 000026       reg_spien     <= tl_wdata[0];
 000026       reg_output_en <= tl_wdata[1];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_clkdiv    <= 16'h0;
 000173       reg_csn_lead  <= 4'h0;
 000173       reg_csn_trail <= 4'h0;
 000173       reg_csn_idle  <= 4'h0;
 000173       reg_cpol      <= 1'b0;
 000173       reg_cpha      <= 1'b0;
 002890     end else if (tl_is_write && (tl_addr == ADDR_CONFIGOPTS)) begin
 000023       reg_clkdiv    <= tl_wdata[15:0];
 000023       reg_csn_lead  <= tl_wdata[19:16];
 000023       reg_csn_trail <= tl_wdata[23:20];
 000023       reg_csn_idle  <= tl_wdata[27:24];
 000023       reg_cpol      <= tl_wdata[28];
 000023       reg_cpha      <= tl_wdata[29];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_csid <= 2'h0;
~002907     end else if (tl_is_write && (tl_addr == ADDR_CSID)) begin
%000006       reg_csid <= tl_wdata[1:0];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_error_enable <= 3'h0;
~002909     end else if (tl_is_write && (tl_addr == ADDR_ERROR_ENABLE)) begin
%000004       reg_error_enable <= tl_wdata[2:0];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_intr_enable <= 4'h0;
~002911     end else if (tl_is_write && (tl_addr == ADDR_INTR_ENABLE)) begin
%000002       reg_intr_enable <= tl_wdata[3:0];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_intr_test <= 4'h0;
 002913     end else begin
~002911       if (tl_is_write && (tl_addr == ADDR_INTR_TEST)) begin
%000002         reg_intr_test <= tl_wdata[3:0];
 002911       end else begin
 002911         reg_intr_test <= 4'h0;
              end
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       tx_fifo_wptr <= 4'h0;
 000173       tx_fifo_rptr <= 4'h0;
 000173       tx_fifo_cnt  <= 5'h0;
 002913     end else begin
~002884       if (tx_fifo_push && tx_fifo_pop) begin
%000000         tx_fifo_wptr <= tx_fifo_wptr + 4'h1;
%000000         tx_fifo_rptr <= tx_fifo_rptr + 4'h1;
~002868       end else if (tx_fifo_push && !tx_fifo_full) begin
 000045         tx_fifo_wptr <= tx_fifo_wptr + 4'h1;
 000045         tx_fifo_cnt  <= tx_fifo_cnt + 5'h1;
 002839       end else if (tx_fifo_pop && !tx_fifo_empty) begin
 000029         tx_fifo_rptr <= tx_fifo_rptr + 4'h1;
 000029         tx_fifo_cnt  <= tx_fifo_cnt - 5'h1;
              end
            end
          end
        
 003058   always_ff @(posedge clk_i) begin
~003013     if (tx_fifo_push && !tx_fifo_full) begin
 000045       tx_fifo_mem[tx_fifo_wptr] <= tx_fifo_wdata;
            end
          end
        
%000001   always_comb begin
%000001     tx_fifo_rdata = tx_fifo_mem[tx_fifo_rptr];
%000001     tx_fifo_full  = (tx_fifo_cnt == 5'd16);
%000001     tx_fifo_empty = (tx_fifo_cnt == 5'd0);
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       rx_fifo_wptr <= 4'h0;
 000173       rx_fifo_rptr <= 4'h0;
 000173       rx_fifo_cnt  <= 5'h0;
 002913     end else begin
~002911       if (rx_fifo_push && rx_fifo_pop) begin
%000000         rx_fifo_wptr <= rx_fifo_wptr + 4'h1;
%000000         rx_fifo_rptr <= rx_fifo_rptr + 4'h1;
 002895       end else if (rx_fifo_push && !rx_fifo_full) begin
 000018         rx_fifo_wptr <= rx_fifo_wptr + 4'h1;
 000018         rx_fifo_cnt  <= rx_fifo_cnt + 5'h1;
~002893       end else if (rx_fifo_pop && !rx_fifo_empty) begin
%000002         rx_fifo_rptr <= rx_fifo_rptr + 4'h1;
%000002         rx_fifo_cnt  <= rx_fifo_cnt - 5'h1;
              end
            end
          end
        
 003058   always_ff @(posedge clk_i) begin
 003040     if (rx_fifo_push && !rx_fifo_full) begin
 000018       rx_fifo_mem[rx_fifo_wptr] <= rx_fifo_wdata;
            end
          end
        
%000001   always_comb begin
%000001     rx_fifo_rdata = rx_fifo_mem[rx_fifo_rptr];
%000001     rx_fifo_full  = (rx_fifo_cnt == 5'd16);
%000001     rx_fifo_empty = (rx_fifo_cnt == 5'd0);
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       cmd_fifo_wptr <= 2'h0;
 000173       cmd_fifo_rptr <= 2'h0;
 000173       cmd_fifo_cnt  <= 3'h0;
 002913     end else begin
~002879       if (cmd_fifo_push && cmd_fifo_pop) begin
%000000         cmd_fifo_wptr <= cmd_fifo_wptr + 2'h1;
%000000         cmd_fifo_rptr <= cmd_fifo_rptr + 2'h1;
 002879       end else if (cmd_fifo_push && !cmd_fifo_full) begin
 000034         cmd_fifo_wptr <= cmd_fifo_wptr + 2'h1;
 000034         cmd_fifo_cnt  <= cmd_fifo_cnt + 3'h1;
 002845       end else if (cmd_fifo_pop && !cmd_fifo_empty) begin
 000034         cmd_fifo_rptr <= cmd_fifo_rptr + 2'h1;
 000034         cmd_fifo_cnt  <= cmd_fifo_cnt - 3'h1;
              end
            end
          end
        
 003058   always_ff @(posedge clk_i) begin
 003024     if (cmd_fifo_push && !cmd_fifo_full) begin
 000034       cmd_fifo_mem_direction[cmd_fifo_wptr] <= cmd_fifo_wdata_direction;
 000034       cmd_fifo_mem_csaat[cmd_fifo_wptr]     <= cmd_fifo_wdata_csaat;
 000034       cmd_fifo_mem_speed[cmd_fifo_wptr]     <= cmd_fifo_wdata_speed;
 000034       cmd_fifo_mem_len[cmd_fifo_wptr]       <= cmd_fifo_wdata_len;
            end
          end
        
%000001   always_comb begin
%000001     cmd_fifo_rdata_direction = cmd_fifo_mem_direction[cmd_fifo_rptr];
%000001     cmd_fifo_rdata_csaat     = cmd_fifo_mem_csaat[cmd_fifo_rptr];
%000001     cmd_fifo_rdata_speed     = cmd_fifo_mem_speed[cmd_fifo_rptr];
%000001     cmd_fifo_rdata_len       = cmd_fifo_mem_len[cmd_fifo_rptr];
%000001     cmd_fifo_full  = (cmd_fifo_cnt == 3'd4);
%000001     cmd_fifo_empty = (cmd_fifo_cnt == 3'd0);
          end
        
 016740   always_comb begin
 016740     tx_fifo_push  = 1'b0;
 016740     tx_fifo_wdata = 8'h0;
 016470     if (tl_is_write && (tl_addr == ADDR_TXDATA)) begin
 000270       tx_fifo_push  = 1'b1;
 000270       tx_fifo_wdata = tl_wdata[7:0];
            end
          end
        
 016740   always_comb begin
 016740     rx_fifo_pop = 1'b0;
 016728     if (tl_is_read && (tl_addr == ADDR_RXDATA)) begin
 000012       rx_fifo_pop = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     cmd_fifo_push           = 1'b0;
 016740     cmd_fifo_wdata_direction = 2'd0;
 016740     cmd_fifo_wdata_csaat     = 1'b0;
 016740     cmd_fifo_wdata_speed     = 2'd0;
 016740     cmd_fifo_wdata_len       = 9'd0;
 016740     cmd_invalid_evt          = 1'b0;
 016524     if (tl_is_write && (tl_addr == ADDR_COMMAND)) begin
 000202       if (cmd_fifo_full) begin
 000014         cmd_invalid_evt = 1'b1;
 000202       end else begin
 000202         cmd_fifo_push            = 1'b1;
 000202         cmd_fifo_wdata_len       = tl_wdata[8:0];
 000202         cmd_fifo_wdata_speed     = tl_wdata[10:9];
 000202         cmd_fifo_wdata_csaat     = tl_wdata[11];
 000202         cmd_fifo_wdata_direction = tl_wdata[13:12];
              end
            end
          end
        
%000001   always_comb begin
%000001     clk_div_active = (fsm_state != FSM_IDLE);
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       clk_div_cnt <= 16'h0;
 002913     end else begin
 002246       if (clk_div_active) begin
 001411         if (clk_div_cnt == reg_clkdiv) begin
 000835           clk_div_cnt <= 16'h0;
 001411         end else begin
 001411           clk_div_cnt <= clk_div_cnt + 16'h1;
                end
 000667       end else begin
 000667         clk_div_cnt <= 16'h0;
              end
            end
          end
        
 016740   always_comb begin
 016740     clk_div_tick = clk_div_active && (clk_div_cnt == reg_clkdiv);
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       sclk_int <= 1'b0;
 002913     end else begin
 000814       if (fsm_state != FSM_DATA_XFER) begin
 000814         sclk_int <= reg_cpol;
 001303       end else if (clk_div_tick) begin
 000796         sclk_int <= ~sclk_int;
              end
            end
          end
        
 016740   always_comb begin
 016102     if (reg_cpol) begin
 000638       leading_edge  = clk_div_tick && sclk_int;
 000638       trailing_edge = clk_div_tick && !sclk_int;
 016102     end else begin
 016102       leading_edge  = clk_div_tick && !sclk_int;
 016102       trailing_edge = clk_div_tick && sclk_int;
            end
          end
        
 016740   always_comb begin
 016087     if (reg_cpha) begin
 000653       sample_edge = trailing_edge;
 000653       output_edge = leading_edge;
 016087     end else begin
 016087       sample_edge = leading_edge;
 016087       output_edge = trailing_edge;
            end
          end
        
 016740   always_comb begin
 016740     need_tx = active_cmd_valid &&
 016740               (active_cmd_direction == DIR_TX || active_cmd_direction == DIR_BIDIR);
 016740     need_rx = active_cmd_valid &&
 016740               (active_cmd_direction == DIR_RX || active_cmd_direction == DIR_BIDIR);
          end
        
 016740   always_comb begin
 016740     byte_done    = (bit_cnt == 3'd7) && sample_edge;
 016740     segment_done = byte_done && (byte_cnt == active_cmd_len);
          end
        
 016740   always_comb begin
 016740     tx_underflow_evt = 1'b0;
 016725     if (fsm_state == FSM_DATA_XFER && need_tx && bit_cnt == 3'd0 &&
 014588         !first_bit_out && tx_fifo_empty && output_edge) begin
 000015       tx_underflow_evt = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     rx_overflow_evt = 1'b0;
~016734     if (fsm_state == FSM_DATA_XFER && byte_done && need_rx && rx_fifo_full) begin
%000006       rx_overflow_evt = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     tx_fifo_pop = 1'b0;
 016700     if (fsm_state == FSM_DATA_XFER && need_tx && byte_done && !tx_fifo_empty) begin
 000040       tx_fifo_pop = 1'b1;
            end
 016634     if (fsm_state == FSM_CS_SETUP && timing_done && need_tx && !tx_fifo_empty) begin
 000106       tx_fifo_pop = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     rx_fifo_push  = 1'b0;
 016740     rx_fifo_wdata = shift_rx;
 016634     if (fsm_state == FSM_DATA_XFER && byte_done && need_rx && !rx_fifo_full) begin
 000106       rx_fifo_push = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     cmd_fifo_pop = 1'b0;
 016740     spi_done_evt = 1'b0;
        
 016740     case (fsm_state)
 004607       FSM_IDLE: begin
 014430         if (reg_spien && !cmd_fifo_empty) begin
 000150           cmd_fifo_pop = 1'b1;
                end
              end
 000217       FSM_CS_HOLD: begin
 000172         if (timing_done) begin
 000172           spi_done_evt = 1'b1;
                end
              end
 000347       FSM_CS_IDLE: begin
 016222         if (timing_done && !cmd_fifo_empty) begin
 000046           cmd_fifo_pop = 1'b1;
                end
              end
 011569       default: ;
            endcase
        
~016735     if (fsm_state == FSM_DATA_XFER && segment_done && active_cmd_csaat && !cmd_fifo_empty) begin
%000005       cmd_fifo_pop = 1'b1;
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       active_cmd_direction <= 2'd0;
 000173       active_cmd_csaat     <= 1'b0;
 000173       active_cmd_speed     <= 2'd0;
 000173       active_cmd_len       <= 9'd0;
 000173       active_cmd_valid     <= 1'b0;
 002913     end else begin
 002879       if (cmd_fifo_pop && !cmd_fifo_empty) begin
 000034         active_cmd_direction <= cmd_fifo_rdata_direction;
 000034         active_cmd_csaat     <= cmd_fifo_rdata_csaat;
 000034         active_cmd_speed     <= cmd_fifo_rdata_speed;
 000034         active_cmd_len       <= cmd_fifo_rdata_len;
 000034         active_cmd_valid     <= 1'b1;
              end
 002881       if (fsm_state == FSM_CS_HOLD && timing_done) begin
 000032         active_cmd_valid <= 1'b0;
              end
 002889       if (fsm_state == FSM_CS_IDLE && timing_done && cmd_fifo_empty) begin
 000024         active_cmd_valid <= 1'b0;
              end
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       fsm_state <= FSM_IDLE;
 002913     end else begin
 002913       fsm_state <= fsm_next;
            end
          end
        
 016740   always_comb begin
 016740     fsm_next = fsm_state;
        
 016740     case (fsm_state)
 004607       FSM_IDLE: begin
 014430         if (reg_spien && !cmd_fifo_empty) begin
 000150           fsm_next = FSM_CS_SETUP;
                end
              end
        
 000216       FSM_CS_SETUP: begin
 000170         if (timing_done) begin
 000170           fsm_next = FSM_DATA_XFER;
                end
              end
        
 011353       FSM_DATA_XFER: begin
 011176         if (segment_done) begin
~000172           if (active_cmd_csaat) begin
%000005             if (!cmd_fifo_empty) begin
%000005               fsm_next = FSM_DATA_XFER;
                    end
 000172           end else begin
 000172             fsm_next = FSM_CS_HOLD;
                  end
                end
              end
        
 000217       FSM_CS_HOLD: begin
 000172         if (timing_done) begin
 000172           fsm_next = FSM_CS_IDLE;
                end
              end
        
 000347       FSM_CS_IDLE: begin
 000176         if (timing_done) begin
 000130           if (!cmd_fifo_empty) begin
 000046             fsm_next = FSM_CS_SETUP;
 000130           end else begin
 000130             fsm_next = FSM_IDLE;
                  end
                end
              end
        
%000000       default: begin
%000000         fsm_next = FSM_IDLE;
              end
            endcase
        
~016734     if (!reg_spien && fsm_state != FSM_IDLE) begin
%000006       fsm_next = FSM_IDLE;
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       timing_cnt <= 4'h0;
 002913     end else begin
 002913       case (fsm_state)
 000667         FSM_IDLE: begin
 000667           timing_cnt <= 4'h0;
                end
 000042         FSM_CS_SETUP: begin
~002840           if (clk_div_tick || reg_csn_lead == 4'h0) begin
~000032             if (timing_cnt < reg_csn_lead) begin
%000003               timing_cnt <= timing_cnt + 4'h1;
                    end
                  end
                end
 000041         FSM_CS_HOLD: begin
~002845           if (clk_div_tick || reg_csn_trail == 4'h0) begin
~000031             if (timing_cnt < reg_csn_trail) begin
%000003               timing_cnt <= timing_cnt + 4'h1;
                    end
                  end
                end
 000064         FSM_CS_IDLE: begin
 002663           if (clk_div_tick || reg_csn_idle == 4'h0) begin
 000028             if (timing_cnt < reg_csn_idle) begin
 000012               timing_cnt <= timing_cnt + 4'h1;
                    end
                  end
                end
 002099         FSM_DATA_XFER: begin
 002066           if (segment_done) begin
 000033             timing_cnt <= 4'h0;
                  end
                end
%000000         default: begin
%000000           timing_cnt <= 4'h0;
                end
              endcase
            end
          end
        
 016740   always_comb begin
 016740     timing_done = 1'b0;
 016740     case (fsm_state)
 000216       FSM_CS_SETUP: begin
 000165         if (reg_csn_lead == 4'h0) begin
 000165           timing_done = 1'b1;
 000051         end else begin
 000051           timing_done = (timing_cnt == reg_csn_lead);
                end
              end
 000217       FSM_CS_HOLD: begin
 000167         if (reg_csn_trail == 4'h0) begin
 000167           timing_done = 1'b1;
 000050         end else begin
 000050           timing_done = (timing_cnt == reg_csn_trail);
                end
              end
 000347       FSM_CS_IDLE: begin
 000192         if (reg_csn_idle == 4'h0) begin
 000155           timing_done = 1'b1;
 000192         end else begin
 000192           timing_done = (timing_cnt == reg_csn_idle);
                end
              end
 015960       default: timing_done = 1'b0;
            endcase
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       bit_cnt      <= 3'd0;
 000173       byte_cnt     <= 9'd0;
 000173       shift_tx     <= 8'h0;
 000173       shift_rx     <= 8'h0;
 000173       first_bit_out <= 1'b0;
 002913     end else begin
 002913       case (fsm_state)
 000042         FSM_CS_SETUP: begin
~000033           if (timing_done) begin
 000033             bit_cnt      <= 3'd0;
 000033             byte_cnt     <= 9'd0;
 000033             first_bit_out <= 1'b0;
~000021             if (need_tx && !tx_fifo_empty) begin
 000021               shift_tx <= tx_fifo_rdata;
 000012             end else begin
 000012               shift_tx <= 8'h0;
                    end
 000033             shift_rx <= 8'h0;
                  end
                end
        
 002099         FSM_DATA_XFER: begin
~002880           if (segment_done && active_cmd_csaat && !cmd_fifo_empty) begin
%000001             bit_cnt       <= 3'd0;
%000001             byte_cnt      <= 9'd0;
%000001             first_bit_out <= 1'b0;
%000001             if ((cmd_fifo_rdata_direction == DIR_TX || cmd_fifo_rdata_direction == DIR_BIDIR)
%000001                 && !tx_fifo_empty) begin
%000001               shift_tx <= tx_fifo_rdata;
%000000             end else begin
%000000               shift_tx <= 8'h0;
                    end
%000001             shift_rx <= 8'h0;
 002098           end else begin
 002064             if (output_edge && !first_bit_out) begin
 000034               first_bit_out <= 1'b1;
                    end
        
 001686             if (sample_edge) begin
 000412               shift_rx <= {shift_rx[6:0], miso_i};
 000362               if (bit_cnt == 3'd7) begin
 000050                 bit_cnt <= 3'd0;
 000032                 if (byte_cnt < active_cmd_len) begin
 000018                   byte_cnt <= byte_cnt + 9'd1;
~000015                   if (need_tx && !tx_fifo_empty) begin
%000003                     shift_tx <= tx_fifo_rdata;
                          end
                        end
 000362               end else begin
 000362                 bit_cnt <= bit_cnt + 3'd1;
                      end
                    end
        
 001856             if (output_edge && need_tx) begin
 000242               shift_tx <= {shift_tx[6:0], 1'b0};
                    end
                  end
                end
        
 000667         FSM_IDLE: begin
 000667           bit_cnt       <= 3'd0;
 000667           byte_cnt      <= 9'd0;
 000667           shift_tx      <= 8'h0;
 000667           shift_rx      <= 8'h0;
 000667           first_bit_out <= 1'b0;
                end
        
 000105         default: ;
              endcase
            end
          end
        
 016740   always_comb begin
 014243     if (reg_output_en) begin
 014243       mosi_o = (fsm_state == FSM_DATA_XFER && need_tx) ? shift_tx[7] : 1'b0;
 002497     end else begin
 002497       mosi_o = 1'b0;
            end
          end
        
 016740   always_comb begin
 014243     if (reg_output_en) begin
 014243       sclk_o = sclk_int;
 002497     end else begin
 002497       sclk_o = reg_cpol;
            end
          end
        
 016740   always_comb begin
 016740     csn_o = 4'hF;
 014243     if (reg_output_en) begin
 014243       case (fsm_state)
 011780         FSM_CS_SETUP, FSM_DATA_XFER, FSM_CS_HOLD: begin
 011780           csn_o[reg_csid] = 1'b0;
                end
 002463         default: ;
              endcase
            end
          end
        
 016740   always_comb begin
 016740     error_status_set = 3'h0;
~016740     if (tx_underflow_evt && reg_error_enable[0]) begin
%000000       error_status_set[0] = 1'b1;
            end
~016734     if (rx_overflow_evt && reg_error_enable[1]) begin
%000006       error_status_set[1] = 1'b1;
            end
 016726     if (cmd_invalid_evt && reg_error_enable[2]) begin
 000014       error_status_set[2] = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     error_status_clr = 3'h0;
 016728     if (tl_is_write && (tl_addr == ADDR_ERROR_STATUS)) begin
 000012       error_status_clr = tl_wdata[2:0];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_error_status <= 3'h0;
 002913     end else begin
 002913       reg_error_status <= (reg_error_status | error_status_set) & ~error_status_clr;
            end
          end
        
 016740   always_comb begin
 016740     intr_state_set = reg_intr_test;
 016568     if (spi_done_evt) begin
 000172       intr_state_set[0] = 1'b1;
            end
 014214     if (!rx_fifo_empty && rx_fifo_cnt >= 5'd4) begin
 002526       intr_state_set[1] = 1'b1;
            end
 016505     if (tx_fifo_cnt <= 5'd4) begin
 016505       intr_state_set[2] = 1'b1;
            end
~015446     if (|reg_error_status) begin
 001294       intr_state_set[3] = 1'b1;
            end
          end
        
 016740   always_comb begin
 016740     intr_state_clr = 4'h0;
 016728     if (tl_is_write && (tl_addr == ADDR_INTR_STATE)) begin
 000012       intr_state_clr = tl_wdata[3:0];
            end
          end
        
 003086   always_ff @(posedge clk_i or negedge rst_ni) begin
 002913     if (!rst_ni) begin
 000173       reg_intr_state <= 4'h0;
 002913     end else begin
 002913       reg_intr_state <= (reg_intr_state | intr_state_set) & ~intr_state_clr;
            end
          end
        
%000001   always_comb begin
%000001     intr_o = reg_intr_state & reg_intr_enable;
          end
        
          assign alert_o = 1'b0;
        
        endmodule
        
