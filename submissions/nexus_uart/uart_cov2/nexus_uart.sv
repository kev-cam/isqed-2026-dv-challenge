//      // verilator_coverage annotation
        module nexus_uart
          import dv_common_pkg::*;
        (
 285827   input  logic        clk_i,
 000030   input  logic        rst_ni,
        
 000309   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~000081   input  logic [2:0]  tl_a_opcode_i,
~000167   input  logic [31:0] tl_a_address_i,
 000116   input  logic [31:0] tl_a_data_i,
 000033   input  logic [3:0]  tl_a_mask_i,
%000003   input  logic [7:0]  tl_a_source_i,
~000030   input  logic [1:0]  tl_a_size_i,
        
 000309   output logic        tl_d_valid_o,
 000120   input  logic        tl_d_ready_i,
~000058   output logic [2:0]  tl_d_opcode_o,
~000027   output logic [31:0] tl_d_data_o,
%000003   output logic [7:0]  tl_d_source_o,
%000004   output logic        tl_d_error_o,
        
 000177   output logic        uart_tx_o,
 000114   input  logic        uart_rx_i,
%000007   output logic [6:0]  intr_o,
%000000   output logic        alert_o
        );
        
          localparam int unsigned FIFO_DEPTH = 32;
          localparam int unsigned FIFO_AW    = 5;
          localparam int unsigned NUM_IRQS   = 7;
        
          localparam logic [31:0] ADDR_CTRL       = 32'h00;
          localparam logic [31:0] ADDR_STATUS     = 32'h04;
          localparam logic [31:0] ADDR_TXDATA     = 32'h08;
          localparam logic [31:0] ADDR_RXDATA     = 32'h0C;
          localparam logic [31:0] ADDR_FIFO_CTRL  = 32'h10;
          localparam logic [31:0] ADDR_INTR_STATE = 32'h14;
          localparam logic [31:0] ADDR_INTR_ENABLE = 32'h18;
          localparam logic [31:0] ADDR_INTR_TEST  = 32'h1C;
        
          typedef enum logic [3:0] {
            TX_IDLE,
            TX_START,
            TX_DATA,
            TX_PARITY,
            TX_STOP,
            TX_STOP2
          } tx_state_e;
        
          typedef enum logic [3:0] {
            RX_IDLE,
            RX_START_DET,
            RX_DATA,
            RX_PARITY,
            RX_STOP,
            RX_STOP2
          } rx_state_e;
        
 000017   logic        ctrl_tx_enable;
 000017   logic        ctrl_rx_enable;
~000016   logic [15:0] ctrl_baud_divisor;
%000005   logic [1:0]  ctrl_parity_mode;
%000002   logic        ctrl_stop_bits;
%000009   logic        ctrl_loopback_en;
~000017   logic [31:0] ctrl_reg;
        
%000004   logic [4:0]  fifo_ctrl_tx_watermark;
%000006   logic [4:0]  fifo_ctrl_rx_watermark;
%000005   logic        fifo_ctrl_tx_rst;
%000009   logic        fifo_ctrl_rx_rst;
        
~000018   logic [NUM_IRQS-1:0] intr_state;
~000010   logic [NUM_IRQS-1:0] intr_enable;
~000075   logic [NUM_IRQS-1:0] intr_hw_set;
        
%000005   logic [7:0]  tx_fifo_mem [FIFO_DEPTH];
~000058   logic [FIFO_AW:0] tx_wptr;
~000039   logic [FIFO_AW:0] tx_rptr;
 000037   logic        tx_fifo_empty;
%000002   logic        tx_fifo_full;
~000086   logic [5:0]  tx_fifo_level;
 000106   logic        tx_fifo_push;
 000067   logic        tx_fifo_pop;
 000054   logic [7:0]  tx_fifo_wdata;
 000036   logic [7:0]  tx_fifo_rdata;
        
%000005   logic [7:0]  rx_fifo_mem [FIFO_DEPTH];
~000050   logic [FIFO_AW:0] rx_wptr;
~000010   logic [FIFO_AW:0] rx_rptr;
 000019   logic        rx_fifo_empty;
%000002   logic        rx_fifo_full;
~000050   logic [5:0]  rx_fifo_level;
 000086   logic        rx_fifo_push;
 000010   logic        rx_fifo_pop;
~000039   logic [7:0]  rx_fifo_wdata;
~000012   logic [7:0]  rx_fifo_rdata;
        
%000002   logic        rx_overrun_sticky;
%000002   logic        rx_parity_err_sticky;
 000010   logic        rx_frame_err_sticky;
        
~000090   tx_state_e   tx_state;
~082666   logic [15:0] tx_baud_cnt;
 000683   logic        tx_baud_tick;
 000264   logic [2:0]  tx_bit_idx;
~000029   logic [7:0]  tx_shift_reg;
%000005   logic        tx_parity_bit;
        
~000164   rx_state_e   rx_state;
~065908   logic [15:0] rx_baud_cnt;
 012757   logic        rx_os_tick;
 006373   logic [3:0]  rx_os_cnt;
 000352   logic [2:0]  rx_bit_idx;
~000039   logic [7:0]  rx_shift_reg;
 000140   logic        rx_parity_calc;
        
 000145   logic        rx_expected_parity;
        
 000219   logic        rx_serial_in;
 000219   logic        rx_serial_q;
 000219   logic        rx_serial_qq;
        
~042077   logic [31:0] rx_timeout_cnt;
 000044   logic        rx_timeout_event;
~000016   logic [31:0] rx_timeout_thresh;
 000085   logic        rx_active;
        
 000309   logic        tl_req_valid;
 000082   logic        tl_req_write;
~000167   logic [31:0] tl_req_addr;
 000116   logic [31:0] tl_req_wdata;
~000034   logic [31:0] tl_rsp_rdata;
%000006   logic        tl_rsp_error;
 000309   logic        tl_rsp_pending;
        
 1430523   always_comb begin
~1430523     tl_req_valid = tl_a_valid_i & tl_a_ready_o;
~1430523     tl_req_write = (tl_a_opcode_i == 3'd0) || (tl_a_opcode_i == 3'd1);
 1430523     tl_req_addr  = {tl_a_address_i[31:2], 2'b00};
 1430523     tl_req_wdata = tl_a_data_i;
          end
        
 1430523   always_comb begin
~1430523     tl_a_ready_o = !tl_rsp_pending || tl_d_ready_i;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       tl_rsp_pending <= 1'b0;
 000179       tl_d_valid_o   <= 1'b0;
 000179       tl_d_opcode_o  <= 3'd0;
 000179       tl_d_data_o    <= 32'd0;
 000179       tl_d_source_o  <= 8'd0;
 000179       tl_d_error_o   <= 1'b0;
 285677     end else begin
 285368       if (tl_rsp_pending && tl_d_ready_i) begin
 000309         tl_rsp_pending <= 1'b0;
 000309         tl_d_valid_o   <= 1'b0;
              end
 285368       if (tl_req_valid) begin
 000309         tl_rsp_pending <= 1'b1;
 000309         tl_d_valid_o   <= 1'b1;
 000309         tl_d_opcode_o  <= tl_req_write ? 3'd0 : 3'd1;
 000309         tl_d_data_o    <= tl_rsp_rdata;
 000309         tl_d_source_o  <= tl_a_source_i;
 000309         tl_d_error_o   <= tl_rsp_error;
              end
            end
          end
        
 1430523   always_comb begin
 1430523     tl_rsp_rdata = 32'h0;
 1430523     tl_rsp_error = 1'b0;
 1430523     tx_fifo_push = 1'b0;
 1430523     tx_fifo_wdata = 8'h0;
 1430523     rx_fifo_pop  = 1'b0;
        
 1428669     if (tl_req_valid) begin
 001368       if (tl_req_write) begin
 001368         case (tl_req_addr)
                  ADDR_CTRL,
                  ADDR_TXDATA,
                  ADDR_FIFO_CTRL,
                  ADDR_INTR_STATE,
                  ADDR_INTR_ENABLE,
 001350           ADDR_INTR_TEST: ;
                  ADDR_STATUS,
 000012           ADDR_RXDATA: tl_rsp_error = 1'b1;
%000006           default: tl_rsp_error = 1'b1;
                endcase
        
 000732         if (tl_req_addr == ADDR_TXDATA) begin
 000636           tx_fifo_push  = 1'b1;
 000636           tx_fifo_wdata = tl_req_wdata[7:0];
                end
 000486       end else begin
 000486         case (tl_req_addr)
 000042           ADDR_CTRL:        tl_rsp_rdata = ctrl_reg;
 000138           ADDR_STATUS:      tl_rsp_rdata = {13'b0, rx_frame_err_sticky, rx_parity_err_sticky,
 000138                                              rx_overrun_sticky, rx_fifo_level, tx_fifo_level,
 000138                                              rx_fifo_full, rx_fifo_empty, tx_fifo_full, tx_fifo_empty};
 000012           ADDR_TXDATA:      begin tl_rsp_rdata = 32'h0; tl_rsp_error = 1'b1; end
 000066           ADDR_RXDATA:      begin
 000066                               tl_rsp_rdata = {24'h0, rx_fifo_rdata};
 000310                               rx_fifo_pop  = ~rx_fifo_empty;
                                    end
 000018           ADDR_FIFO_CTRL:   tl_rsp_rdata = {20'b0, 2'b0, fifo_ctrl_rx_watermark, fifo_ctrl_tx_watermark};
 000144           ADDR_INTR_STATE:  tl_rsp_rdata = {25'b0, intr_state};
 000054           ADDR_INTR_ENABLE: tl_rsp_rdata = {25'b0, intr_enable};
%000006           ADDR_INTR_TEST:   tl_rsp_rdata = 32'h0;
%000006           default:          tl_rsp_error = 1'b1;
                endcase
              end
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       ctrl_reg          <= 32'h0;
 000179       ctrl_tx_enable    <= 1'b0;
 000179       ctrl_rx_enable    <= 1'b0;
 000179       ctrl_baud_divisor <= 16'h0;
 000179       ctrl_parity_mode  <= 2'b00;
 000179       ctrl_stop_bits    <= 1'b0;
 000179       ctrl_loopback_en  <= 1'b0;
 285634     end else if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_CTRL) begin
 000043       ctrl_reg          <= tl_req_wdata;
 000043       ctrl_tx_enable    <= tl_req_wdata[0];
 000043       ctrl_rx_enable    <= tl_req_wdata[1];
 000043       ctrl_baud_divisor <= tl_req_wdata[17:2];
 000043       ctrl_parity_mode  <= tl_req_wdata[19:18];
 000043       ctrl_stop_bits    <= tl_req_wdata[20];
 000043       ctrl_loopback_en  <= tl_req_wdata[21];
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       fifo_ctrl_tx_watermark <= 5'd1;
 000179       fifo_ctrl_rx_watermark <= 5'd1;
 000179       fifo_ctrl_tx_rst       <= 1'b0;
 000179       fifo_ctrl_rx_rst       <= 1'b0;
 285677     end else begin
~285672       if (fifo_ctrl_tx_rst) fifo_ctrl_tx_rst <= 1'b0;
~285668       if (fifo_ctrl_rx_rst) fifo_ctrl_rx_rst <= 1'b0;
        
 285650       if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_FIFO_CTRL) begin
 000027         fifo_ctrl_tx_watermark <= tl_req_wdata[4:0];
 000027         fifo_ctrl_rx_watermark <= tl_req_wdata[9:5];
 000027         fifo_ctrl_tx_rst       <= tl_req_wdata[10];
 000027         fifo_ctrl_rx_rst       <= tl_req_wdata[11];
              end
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       intr_state  <= '0;
 000179       intr_enable <= '0;
 285677     end else begin
 285677       intr_state <= intr_state | intr_hw_set;
        
 285449       if (tl_req_valid && tl_req_write) begin
 000216         if (tl_req_addr == ADDR_INTR_STATE) begin
 000012           intr_state <= (intr_state | intr_hw_set) & ~tl_req_wdata[NUM_IRQS-1:0];
                end
 000198         if (tl_req_addr == ADDR_INTR_ENABLE) begin
 000030           intr_enable <= tl_req_wdata[NUM_IRQS-1:0];
                end
~000221         if (tl_req_addr == ADDR_INTR_TEST) begin
%000007           intr_state <= intr_state | intr_hw_set | tl_req_wdata[NUM_IRQS-1:0];
                end
              end
            end
          end
        
%000001   always_comb begin
%000001     intr_o = intr_state & intr_enable;
          end
        
 1430523   always_comb begin
 1430523     tx_fifo_empty = (tx_wptr == tx_rptr);
 1430523     tx_fifo_full  = (tx_wptr[FIFO_AW] != tx_rptr[FIFO_AW]) &&
 1430523                     (tx_wptr[FIFO_AW-1:0] == tx_rptr[FIFO_AW-1:0]);
 1430523     tx_fifo_level = tx_wptr - tx_rptr;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       tx_wptr <= '0;
%000005     end else if (fifo_ctrl_tx_rst) begin
%000005       tx_wptr <= '0;
 285568     end else if (tx_fifo_push && !tx_fifo_full) begin
 000104       tx_fifo_mem[tx_wptr[FIFO_AW-1:0]] <= tx_fifo_wdata;
 000104       tx_wptr <= tx_wptr + 1'b1;
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       tx_rptr <= '0;
%000005     end else if (fifo_ctrl_tx_rst) begin
%000005       tx_rptr <= '0;
 285605     end else if (tx_fifo_pop && !tx_fifo_empty) begin
 000067       tx_rptr <= tx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     tx_fifo_rdata = tx_fifo_mem[tx_rptr[FIFO_AW-1:0]];
          end
        
 1430523   always_comb begin
 1430523     rx_fifo_empty = (rx_wptr == rx_rptr);
 1430523     rx_fifo_full  = (rx_wptr[FIFO_AW] != rx_rptr[FIFO_AW]) &&
 1430523                     (rx_wptr[FIFO_AW-1:0] == rx_rptr[FIFO_AW-1:0]);
 1430523     rx_fifo_level = rx_wptr - rx_rptr;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_wptr <= '0;
%000009     end else if (fifo_ctrl_rx_rst) begin
%000009       rx_wptr <= '0;
 285582     end else if (rx_fifo_push && !rx_fifo_full) begin
 000086       rx_fifo_mem[rx_wptr[FIFO_AW-1:0]] <= rx_fifo_wdata;
 000086       rx_wptr <= rx_wptr + 1'b1;
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_rptr <= '0;
%000009     end else if (fifo_ctrl_rx_rst) begin
%000009       rx_rptr <= '0;
 285658     end else if (rx_fifo_pop && !rx_fifo_empty) begin
 000010       rx_rptr <= rx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     rx_fifo_rdata = rx_fifo_mem[rx_rptr[FIFO_AW-1:0]];
          end
        
 000067   logic tx_fifo_pop_req;
          assign tx_fifo_pop = tx_fifo_pop_req;
        
 1430523   always_comb begin
 1430523     tx_baud_tick = (tx_baud_cnt == ctrl_baud_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       tx_baud_cnt <= 16'h0;
 285677     end else begin
 164817       if (tx_state == TX_IDLE || tx_baud_tick) begin
 120860         tx_baud_cnt <= 16'h0;
 164817       end else begin
 164817         tx_baud_cnt <= tx_baud_cnt + 16'h1;
              end
            end
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       tx_state     <= TX_IDLE;
 000179       uart_tx_o    <= 1'b1;
 000179       tx_bit_idx   <= 3'h0;
 000179       tx_shift_reg <= 8'h0;
 000179       tx_parity_bit <= 1'b0;
 000179       tx_fifo_pop_req <= 1'b0;
 285677     end else begin
 285677       tx_fifo_pop_req <= 1'b0;
        
 285677       case (tx_state)
 120177         TX_IDLE: begin
 120177           uart_tx_o <= 1'b1;
 268548           if (ctrl_tx_enable && !tx_fifo_empty) begin
 000067             tx_shift_reg <= tx_fifo_rdata;
 000067             tx_fifo_pop_req <= 1'b1;
 000067             tx_state <= TX_START;
 000067             tx_bit_idx <= 3'h0;
 000011             if (ctrl_parity_mode == 2'b01)
 000011               tx_parity_bit <= ^tx_fifo_rdata;
 000045             else if (ctrl_parity_mode == 2'b10)
 000011               tx_parity_bit <= ~(^tx_fifo_rdata);
                    else
 000045               tx_parity_bit <= 1'b0;
                  end
                end
        
 016204         TX_START: begin
 016204           uart_tx_o <= 1'b0;
 016138           if (tx_baud_tick) begin
 000066             tx_state <= TX_DATA;
 000066             tx_bit_idx <= 3'h0;
                  end
                end
        
 128832         TX_DATA: begin
 128832           uart_tx_o <= tx_shift_reg[tx_bit_idx];
 128304           if (tx_baud_tick) begin
 000462             if (tx_bit_idx == 3'd7) begin
 000044               if (ctrl_parity_mode != 2'b00)
 000022                 tx_state <= TX_PARITY;
                      else
 000044                 tx_state <= TX_STOP;
 000462             end else begin
 000462               tx_bit_idx <= tx_bit_idx + 3'h1;
                    end
                  end
                end
        
 004104         TX_PARITY: begin
 004104           uart_tx_o <= tx_parity_bit;
 004082           if (tx_baud_tick) begin
 000022             tx_state <= TX_STOP;
                  end
                end
        
 016104         TX_STOP: begin
 016104           uart_tx_o <= 1'b1;
 016038           if (tx_baud_tick) begin
~000065             if (ctrl_stop_bits)
%000001               tx_state <= TX_STOP2;
                    else
 000065               tx_state <= TX_IDLE;
                  end
                end
        
 000256         TX_STOP2: begin
 000256           uart_tx_o <= 1'b1;
~000255           if (tx_baud_tick) begin
%000001             tx_state <= TX_IDLE;
                  end
                end
        
%000000         default: tx_state <= TX_IDLE;
              endcase
            end
          end
        
 1430523   always_comb begin
 1430523     rx_serial_in = ctrl_loopback_en ? uart_tx_o : uart_rx_i;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_serial_q  <= 1'b1;
 000179       rx_serial_qq <= 1'b1;
 285677     end else begin
 285677       rx_serial_q  <= rx_serial_in;
 285677       rx_serial_qq <= rx_serial_q;
            end
          end
        
~000016   logic [15:0] rx_os_divisor;
%000001   always_comb begin
%000001     rx_os_divisor = {4'b0, ctrl_baud_divisor[15:4]};
          end
        
 1430523   always_comb begin
 1430523     rx_os_tick = (rx_baud_cnt == rx_os_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 1430523   always_comb begin
 1300246     if (ctrl_parity_mode == 2'b01)
 130277       rx_expected_parity = rx_parity_calc;
            else
 1300246       rx_expected_parity = ~rx_parity_calc;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_baud_cnt <= 16'h0;
 285677     end else begin
 159697       if (rx_state == RX_IDLE || rx_os_tick) begin
 159697         rx_baud_cnt <= 16'h0;
 125980       end else begin
 125980         rx_baud_cnt <= rx_baud_cnt + 16'h1;
              end
            end
          end
        
 000086   logic        rx_push_valid;
~000039   logic [7:0]  rx_push_data;
%000002   logic        rx_parity_error_det;
 000075   logic        rx_frame_error_det;
%000002   logic        rx_overflow_det;
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_state       <= RX_IDLE;
 000179       rx_os_cnt      <= 4'h0;
 000179       rx_bit_idx     <= 3'h0;
 000179       rx_shift_reg   <= 8'h0;
 000179       rx_parity_calc <= 1'b0;
 000179       rx_push_valid  <= 1'b0;
 000179       rx_push_data   <= 8'h0;
 000179       rx_parity_error_det <= 1'b0;
 000179       rx_frame_error_det  <= 1'b0;
 000179       rx_overflow_det     <= 1'b0;
 000179       rx_active      <= 1'b0;
 285677     end else begin
 285677       rx_push_valid       <= 1'b0;
 285677       rx_parity_error_det <= 1'b0;
 285677       rx_frame_error_det  <= 1'b0;
 285677       rx_overflow_det     <= 1'b0;
        
 285677       case (rx_state)
 146940         RX_IDLE: begin
 146940           rx_os_cnt  <= 4'h0;
 146940           rx_bit_idx <= 3'h0;
 146940           rx_active  <= 1'b0;
 185995           if (ctrl_rx_enable && rx_serial_qq == 1'b0) begin
 000159             rx_state  <= RX_START_DET;
 000159             rx_os_cnt <= 4'h1;
 000159             rx_active <= 1'b1;
                  end
                end
        
 014096         RX_START_DET: begin
 012824           if (rx_os_tick) begin
 001272             rx_os_cnt <= rx_os_cnt + 4'h1;
 001113             if (rx_os_cnt == 4'd8) begin
 000088               if (rx_serial_qq == 1'b0) begin
 000088                 rx_state      <= RX_DATA;
 000088                 rx_os_cnt     <= 4'h0;
 000088                 rx_bit_idx    <= 3'h0;
 000088                 rx_parity_calc <= 1'b0;
 000071               end else begin
 000071                 rx_state <= RX_IDLE;
                      end
                    end
                  end
                end
        
 115434         RX_DATA: begin
 104786           if (rx_os_tick) begin
 010648             rx_os_cnt <= rx_os_cnt + 4'h1;
 010032             if (rx_os_cnt == 4'd15) begin
 000616               rx_os_cnt <= 4'h0;
                    end
 009944             if (rx_os_cnt == 4'd8) begin
 000704               rx_shift_reg[rx_bit_idx] <= rx_serial_qq;
 000704               rx_parity_calc <= rx_parity_calc ^ rx_serial_qq;
 000616               if (rx_bit_idx == 3'd7) begin
~000084                 if (ctrl_parity_mode != 2'b00)
%000004                   rx_state <= RX_PARITY;
                        else
 000084                   rx_state <= RX_STOP;
 000088                 rx_os_cnt <= 4'h0;
 000616               end else begin
 000616                 rx_bit_idx <= rx_bit_idx + 3'h1;
                      end
                    end
                  end
                end
        
 000477         RX_PARITY: begin
 000441           if (rx_os_tick) begin
 000036             rx_os_cnt <= rx_os_cnt + 4'h1;
~000036             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
~000032             if (rx_os_cnt == 4'd8) begin
%000002               if (rx_serial_qq != rx_expected_parity) begin
%000002                 rx_parity_error_det <= 1'b1;
                      end
%000004               rx_state  <= RX_STOP;
%000004               rx_os_cnt <= 4'h0;
                    end
                  end
                end
        
 008586         RX_STOP: begin
 007794           if (rx_os_tick) begin
 000792             rx_os_cnt <= rx_os_cnt + 4'h1;
~000792             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
 000704             if (rx_os_cnt == 4'd8) begin
 000075               if (rx_serial_qq == 1'b0) begin
 000075                 rx_frame_error_det <= 1'b1;
                      end
~000087               if (ctrl_stop_bits) begin
%000001                 rx_state  <= RX_STOP2;
%000001                 rx_os_cnt <= 4'h0;
 000087               end else begin
~000085                 if (rx_fifo_full) begin
%000002                   rx_overflow_det <= 1'b1;
 000085                 end else begin
 000085                   rx_push_valid <= 1'b1;
 000085                   rx_push_data  <= rx_shift_reg;
                        end
 000087                 rx_state <= RX_IDLE;
                      end
                    end
                  end
                end
        
 000144         RX_STOP2: begin
~000135           if (rx_os_tick) begin
%000009             rx_os_cnt <= rx_os_cnt + 4'h1;
%000009             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
%000008             if (rx_os_cnt == 4'd8) begin
%000001               if (rx_serial_qq == 1'b0) begin
%000000                 rx_frame_error_det <= 1'b1;
                      end
%000001               if (rx_fifo_full) begin
%000000                 rx_overflow_det <= 1'b1;
%000001               end else begin
%000001                 rx_push_valid <= 1'b1;
%000001                 rx_push_data  <= rx_shift_reg;
                      end
%000001               rx_state <= RX_IDLE;
                    end
                  end
                end
        
%000000         default: rx_state <= RX_IDLE;
              endcase
            end
          end
        
          assign rx_fifo_push  = rx_push_valid;
          assign rx_fifo_wdata = rx_push_data;
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_overrun_sticky    <= 1'b0;
 000179       rx_parity_err_sticky <= 1'b0;
 000179       rx_frame_err_sticky  <= 1'b0;
 285677     end else begin
~285668       if (fifo_ctrl_rx_rst) begin
%000009         rx_overrun_sticky    <= 1'b0;
%000009         rx_parity_err_sticky <= 1'b0;
%000009         rx_frame_err_sticky  <= 1'b0;
 285668       end else begin
~285666         if (rx_overflow_det)     rx_overrun_sticky    <= 1'b1;
~285666         if (rx_parity_error_det) rx_parity_err_sticky <= 1'b1;
 285593         if (rx_frame_error_det)  rx_frame_err_sticky  <= 1'b1;
              end
            end
          end
        
%000001   always_comb begin
%000001     rx_timeout_thresh = {16'h0, ctrl_baud_divisor} * 32'd16;
          end
        
 285856   always_ff @(posedge clk_i or negedge rst_ni) begin
 285677     if (!rst_ni) begin
 000179       rx_timeout_cnt   <= 32'h0;
 000179       rx_timeout_event <= 1'b0;
 285677     end else begin
 285677       rx_timeout_event <= 1'b0;
 146781       if (rx_active || rx_state != RX_IDLE) begin
 138896         rx_timeout_cnt <= 32'h0;
 100262       end else if (!rx_fifo_empty && ctrl_rx_enable) begin
 100194         if (rx_serial_qq == 1'b1) begin
 084150           if (rx_timeout_cnt < rx_timeout_thresh) begin
 084150             rx_timeout_cnt <= rx_timeout_cnt + 32'h1;
 016044           end else begin
 016044             rx_timeout_event <= 1'b1;
                  end
 000068         end else begin
 000068           rx_timeout_cnt <= 32'h0;
                end
 046519       end else begin
 046519         rx_timeout_cnt <= 32'h0;
              end
            end
          end
        
 1430523   always_comb begin
 1430523     intr_hw_set = '0;
        
 1089353     if (tx_fifo_level <= {1'b0, fifo_ctrl_tx_watermark} && ctrl_tx_enable)
 1089353       intr_hw_set[0] = 1'b1;
        
 775089     if (rx_fifo_level >= {1'b0, fifo_ctrl_rx_watermark} && ctrl_rx_enable)
 655434       intr_hw_set[1] = 1'b1;
        
 1085690     if (tx_fifo_empty && ctrl_tx_enable)
 1085690       intr_hw_set[2] = 1'b1;
        
 1430513     if (rx_overflow_det)
 000010       intr_hw_set[3] = 1'b1;
        
 1430148     if (rx_frame_error_det)
 000375       intr_hw_set[4] = 1'b1;
        
 1430513     if (rx_parity_error_det)
 000010       intr_hw_set[5] = 1'b1;
        
 1350206     if (rx_timeout_event)
 080317       intr_hw_set[6] = 1'b1;
          end
        
          assign alert_o = 1'b0;
        
        endmodule
        
