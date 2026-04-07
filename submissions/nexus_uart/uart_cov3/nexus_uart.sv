//      // verilator_coverage annotation
        module nexus_uart
          import dv_common_pkg::*;
        (
 356649   input  logic        clk_i,
 000037   input  logic        rst_ni,
        
 000569   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~000155   input  logic [2:0]  tl_a_opcode_i,
~000319   input  logic [31:0] tl_a_address_i,
 000179   input  logic [31:0] tl_a_data_i,
 000041   input  logic [3:0]  tl_a_mask_i,
%000004   input  logic [7:0]  tl_a_source_i,
~000037   input  logic [1:0]  tl_a_size_i,
        
 000569   output logic        tl_d_valid_o,
 000134   input  logic        tl_d_ready_i,
~000069   output logic [2:0]  tl_d_opcode_o,
~000042   output logic [31:0] tl_d_data_o,
%000004   output logic [7:0]  tl_d_source_o,
%000004   output logic        tl_d_error_o,
        
 000372   output logic        uart_tx_o,
 000114   input  logic        uart_rx_i,
%000009   output logic [6:0]  intr_o,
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
        
 000020   logic        ctrl_tx_enable;
 000020   logic        ctrl_rx_enable;
~000017   logic [15:0] ctrl_baud_divisor;
%000006   logic [1:0]  ctrl_parity_mode;
%000005   logic        ctrl_stop_bits;
 000012   logic        ctrl_loopback_en;
~000020   logic [31:0] ctrl_reg;
        
%000005   logic [4:0]  fifo_ctrl_tx_watermark;
~000036   logic [4:0]  fifo_ctrl_rx_watermark;
%000007   logic        fifo_ctrl_tx_rst;
 000011   logic        fifo_ctrl_rx_rst;
        
~000023   logic [NUM_IRQS-1:0] intr_state;
~000011   logic [NUM_IRQS-1:0] intr_enable;
~000126   logic [NUM_IRQS-1:0] intr_hw_set;
        
%000005   logic [7:0]  tx_fifo_mem [FIFO_DEPTH];
~000102   logic [FIFO_AW:0] tx_wptr;
~000077   logic [FIFO_AW:0] tx_rptr;
 000053   logic        tx_fifo_empty;
%000002   logic        tx_fifo_full;
~000168   logic [5:0]  tx_fifo_level;
 000194   logic        tx_fifo_push;
 000143   logic        tx_fifo_pop;
 000101   logic [7:0]  tx_fifo_wdata;
 000062   logic [7:0]  tx_fifo_rdata;
        
%000006   logic [7:0]  rx_fifo_mem [FIFO_DEPTH];
~000089   logic [FIFO_AW:0] rx_wptr;
~000030   logic [FIFO_AW:0] rx_rptr;
 000022   logic        rx_fifo_empty;
%000002   logic        rx_fifo_full;
~000108   logic [5:0]  rx_fifo_level;
 000161   logic        rx_fifo_push;
 000049   logic        rx_fifo_pop;
 000062   logic [7:0]  rx_fifo_wdata;
 000020   logic [7:0]  rx_fifo_rdata;
        
%000002   logic        rx_overrun_sticky;
%000003   logic        rx_parity_err_sticky;
 000013   logic        rx_frame_err_sticky;
        
~000201   tx_state_e   tx_state;
~117174   logic [15:0] tx_baud_cnt;
 001467   logic        tx_baud_tick;
 000564   logic [2:0]  tx_bit_idx;
 000052   logic [7:0]  tx_shift_reg;
%000006   logic        tx_parity_bit;
        
~000317   rx_state_e   rx_state;
~097144   logic [15:0] rx_baud_cnt;
 023901   logic        rx_os_tick;
 011924   logic [3:0]  rx_os_cnt;
 000657   logic [2:0]  rx_bit_idx;
 000063   logic [7:0]  rx_shift_reg;
 000287   logic        rx_parity_calc;
        
 000293   logic        rx_expected_parity;
        
 000414   logic        rx_serial_in;
 000414   logic        rx_serial_q;
 000414   logic        rx_serial_qq;
        
~045978   logic [31:0] rx_timeout_cnt;
 000044   logic        rx_timeout_event;
~000017   logic [31:0] rx_timeout_thresh;
 000159   logic        rx_active;
        
 000569   logic        tl_req_valid;
 000156   logic        tl_req_write;
~000319   logic [31:0] tl_req_addr;
 000179   logic [31:0] tl_req_wdata;
~000084   logic [31:0] tl_rsp_rdata;
%000006   logic        tl_rsp_error;
 000569   logic        tl_rsp_pending;
        
 1785196   always_comb begin
~1785196     tl_req_valid = tl_a_valid_i & tl_a_ready_o;
~1785196     tl_req_write = (tl_a_opcode_i == 3'd0) || (tl_a_opcode_i == 3'd1);
 1785196     tl_req_addr  = {tl_a_address_i[31:2], 2'b00};
 1785196     tl_req_wdata = tl_a_data_i;
          end
        
 1785196   always_comb begin
~1785196     tl_a_ready_o = !tl_rsp_pending || tl_d_ready_i;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       tl_rsp_pending <= 1'b0;
 000221       tl_d_valid_o   <= 1'b0;
 000221       tl_d_opcode_o  <= 3'd0;
 000221       tl_d_data_o    <= 32'd0;
 000221       tl_d_source_o  <= 8'd0;
 000221       tl_d_error_o   <= 1'b0;
 356464     end else begin
 355895       if (tl_rsp_pending && tl_d_ready_i) begin
 000569         tl_rsp_pending <= 1'b0;
 000569         tl_d_valid_o   <= 1'b0;
              end
 355895       if (tl_req_valid) begin
 000569         tl_rsp_pending <= 1'b1;
 000569         tl_d_valid_o   <= 1'b1;
 000569         tl_d_opcode_o  <= tl_req_write ? 3'd0 : 3'd1;
 000569         tl_d_data_o    <= tl_rsp_rdata;
 000569         tl_d_source_o  <= tl_a_source_i;
 000569         tl_d_error_o   <= tl_rsp_error;
              end
            end
          end
        
 1785196   always_comb begin
 1785196     tl_rsp_rdata = 32'h0;
 1785196     tl_rsp_error = 1'b0;
 1785196     tx_fifo_push = 1'b0;
 1785196     tx_fifo_wdata = 8'h0;
 1785196     rx_fifo_pop  = 1'b0;
        
 1781782     if (tl_req_valid) begin
 002484       if (tl_req_write) begin
 002484         case (tl_req_addr)
                  ADDR_CTRL,
                  ADDR_TXDATA,
                  ADDR_FIFO_CTRL,
                  ADDR_INTR_STATE,
                  ADDR_INTR_ENABLE,
 002466           ADDR_INTR_TEST: ;
                  ADDR_STATUS,
 000012           ADDR_RXDATA: tl_rsp_error = 1'b1;
%000006           default: tl_rsp_error = 1'b1;
                endcase
        
 001320         if (tl_req_addr == ADDR_TXDATA) begin
 001164           tx_fifo_push  = 1'b1;
 001164           tx_fifo_wdata = tl_req_wdata[7:0];
                end
 000930       end else begin
 000930         case (tl_req_addr)
 000102           ADDR_CTRL:        tl_rsp_rdata = ctrl_reg;
 000144           ADDR_STATUS:      tl_rsp_rdata = {13'b0, rx_frame_err_sticky, rx_parity_err_sticky,
 000144                                              rx_overrun_sticky, rx_fifo_level, tx_fifo_level,
 000144                                              rx_fifo_full, rx_fifo_empty, tx_fifo_full, tx_fifo_empty};
 000012           ADDR_TXDATA:      begin tl_rsp_rdata = 32'h0; tl_rsp_error = 1'b1; end
 000396           ADDR_RXDATA:      begin
 000396                               tl_rsp_rdata = {24'h0, rx_fifo_rdata};
 000521                               rx_fifo_pop  = ~rx_fifo_empty;
                                    end
 000018           ADDR_FIFO_CTRL:   tl_rsp_rdata = {20'b0, 2'b0, fifo_ctrl_rx_watermark, fifo_ctrl_tx_watermark};
 000192           ADDR_INTR_STATE:  tl_rsp_rdata = {25'b0, intr_state};
 000054           ADDR_INTR_ENABLE: tl_rsp_rdata = {25'b0, intr_enable};
%000006           ADDR_INTR_TEST:   tl_rsp_rdata = 32'h0;
%000006           default:          tl_rsp_error = 1'b1;
                endcase
              end
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       ctrl_reg          <= 32'h0;
 000221       ctrl_tx_enable    <= 1'b0;
 000221       ctrl_rx_enable    <= 1'b0;
 000221       ctrl_baud_divisor <= 16'h0;
 000221       ctrl_parity_mode  <= 2'b00;
 000221       ctrl_stop_bits    <= 1'b0;
 000221       ctrl_loopback_en  <= 1'b0;
 356407     end else if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_CTRL) begin
 000057       ctrl_reg          <= tl_req_wdata;
 000057       ctrl_tx_enable    <= tl_req_wdata[0];
 000057       ctrl_rx_enable    <= tl_req_wdata[1];
 000057       ctrl_baud_divisor <= tl_req_wdata[17:2];
 000057       ctrl_parity_mode  <= tl_req_wdata[19:18];
 000057       ctrl_stop_bits    <= tl_req_wdata[20];
 000057       ctrl_loopback_en  <= tl_req_wdata[21];
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       fifo_ctrl_tx_watermark <= 5'd1;
 000221       fifo_ctrl_rx_watermark <= 5'd1;
 000221       fifo_ctrl_tx_rst       <= 1'b0;
 000221       fifo_ctrl_rx_rst       <= 1'b0;
 356464     end else begin
~356457       if (fifo_ctrl_tx_rst) fifo_ctrl_tx_rst <= 1'b0;
 356453       if (fifo_ctrl_rx_rst) fifo_ctrl_rx_rst <= 1'b0;
        
 356370       if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_FIFO_CTRL) begin
 000094         fifo_ctrl_tx_watermark <= tl_req_wdata[4:0];
 000094         fifo_ctrl_rx_watermark <= tl_req_wdata[9:5];
 000094         fifo_ctrl_tx_rst       <= tl_req_wdata[10];
 000094         fifo_ctrl_rx_rst       <= tl_req_wdata[11];
              end
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       intr_state  <= '0;
 000221       intr_enable <= '0;
 356464     end else begin
 356464       intr_state <= intr_state | intr_hw_set;
        
 356050       if (tl_req_valid && tl_req_write) begin
 000394         if (tl_req_addr == ADDR_INTR_STATE) begin
 000020           intr_state <= (intr_state | intr_hw_set) & ~tl_req_wdata[NUM_IRQS-1:0];
                end
 000383         if (tl_req_addr == ADDR_INTR_ENABLE) begin
 000031           intr_enable <= tl_req_wdata[NUM_IRQS-1:0];
                end
 000399         if (tl_req_addr == ADDR_INTR_TEST) begin
 000015           intr_state <= intr_state | intr_hw_set | tl_req_wdata[NUM_IRQS-1:0];
                end
              end
            end
          end
        
%000001   always_comb begin
%000001     intr_o = intr_state & intr_enable;
          end
        
 1785196   always_comb begin
 1785196     tx_fifo_empty = (tx_wptr == tx_rptr);
 1785196     tx_fifo_full  = (tx_wptr[FIFO_AW] != tx_rptr[FIFO_AW]) &&
 1785196                     (tx_wptr[FIFO_AW-1:0] == tx_rptr[FIFO_AW-1:0]);
 1785196     tx_fifo_level = tx_wptr - tx_rptr;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       tx_wptr <= '0;
%000007     end else if (fifo_ctrl_tx_rst) begin
%000007       tx_wptr <= '0;
 356265     end else if (tx_fifo_push && !tx_fifo_full) begin
 000192       tx_fifo_mem[tx_wptr[FIFO_AW-1:0]] <= tx_fifo_wdata;
 000192       tx_wptr <= tx_wptr + 1'b1;
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       tx_rptr <= '0;
%000007     end else if (fifo_ctrl_tx_rst) begin
%000007       tx_rptr <= '0;
 356314     end else if (tx_fifo_pop && !tx_fifo_empty) begin
 000143       tx_rptr <= tx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     tx_fifo_rdata = tx_fifo_mem[tx_rptr[FIFO_AW-1:0]];
          end
        
 1785196   always_comb begin
 1785196     rx_fifo_empty = (rx_wptr == rx_rptr);
 1785196     rx_fifo_full  = (rx_wptr[FIFO_AW] != rx_rptr[FIFO_AW]) &&
 1785196                     (rx_wptr[FIFO_AW-1:0] == rx_rptr[FIFO_AW-1:0]);
 1785196     rx_fifo_level = rx_wptr - rx_rptr;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_wptr <= '0;
 000011     end else if (fifo_ctrl_rx_rst) begin
 000011       rx_wptr <= '0;
 356292     end else if (rx_fifo_push && !rx_fifo_full) begin
 000161       rx_fifo_mem[rx_wptr[FIFO_AW-1:0]] <= rx_fifo_wdata;
 000161       rx_wptr <= rx_wptr + 1'b1;
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_rptr <= '0;
 000011     end else if (fifo_ctrl_rx_rst) begin
 000011       rx_rptr <= '0;
 356404     end else if (rx_fifo_pop && !rx_fifo_empty) begin
 000049       rx_rptr <= rx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     rx_fifo_rdata = rx_fifo_mem[rx_rptr[FIFO_AW-1:0]];
          end
        
 000143   logic tx_fifo_pop_req;
          assign tx_fifo_pop = tx_fifo_pop_req;
        
 1785196   always_comb begin
 1785196     tx_baud_tick = (tx_baud_cnt == ctrl_baud_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       tx_baud_cnt <= 16'h0;
 356464     end else begin
 233047       if (tx_state == TX_IDLE || tx_baud_tick) begin
 123417         tx_baud_cnt <= 16'h0;
 233047       end else begin
 233047         tx_baud_cnt <= tx_baud_cnt + 16'h1;
              end
            end
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       tx_state     <= TX_IDLE;
 000221       uart_tx_o    <= 1'b1;
 000221       tx_bit_idx   <= 3'h0;
 000221       tx_shift_reg <= 8'h0;
 000221       tx_parity_bit <= 1'b0;
 000221       tx_fifo_pop_req <= 1'b0;
 356464     end else begin
 356464       tx_fifo_pop_req <= 1'b0;
        
 356464       case (tx_state)
 121950         TX_IDLE: begin
 121950           uart_tx_o <= 1'b1;
 272501           if (ctrl_tx_enable && !tx_fifo_empty) begin
 000143             tx_shift_reg <= tx_fifo_rdata;
 000143             tx_fifo_pop_req <= 1'b1;
 000143             tx_state <= TX_START;
 000143             tx_bit_idx <= 3'h0;
 000021             if (ctrl_parity_mode == 2'b01)
 000021               tx_parity_bit <= ^tx_fifo_rdata;
 000101             else if (ctrl_parity_mode == 2'b10)
 000021               tx_parity_bit <= ~(^tx_fifo_rdata);
                    else
 000101               tx_parity_bit <= 1'b0;
                  end
                end
        
 023116         TX_START: begin
 023116           uart_tx_o <= 1'b0;
 022974           if (tx_baud_tick) begin
 000142             tx_state <= TX_DATA;
 000142             tx_bit_idx <= 3'h0;
                  end
                end
        
 183190         TX_DATA: begin
 183190           uart_tx_o <= tx_shift_reg[tx_bit_idx];
 182063           if (tx_baud_tick) begin
 000987             if (tx_bit_idx == 3'd7) begin
 000098               if (ctrl_parity_mode != 2'b00)
 000042                 tx_state <= TX_PARITY;
                      else
 000098                 tx_state <= TX_STOP;
 000987             end else begin
 000987               tx_bit_idx <= tx_bit_idx + 3'h1;
                    end
                  end
                end
        
 004744         TX_PARITY: begin
 004744           uart_tx_o <= tx_parity_bit;
 004702           if (tx_baud_tick) begin
 000042             tx_state <= TX_STOP;
                  end
                end
        
 022728         TX_STOP: begin
 022728           uart_tx_o <= 1'b1;
 022588           if (tx_baud_tick) begin
 000124             if (ctrl_stop_bits)
 000016               tx_state <= TX_STOP2;
                    else
 000124               tx_state <= TX_IDLE;
                  end
                end
        
 000736         TX_STOP2: begin
 000736           uart_tx_o <= 1'b1;
 000720           if (tx_baud_tick) begin
 000016             tx_state <= TX_IDLE;
                  end
                end
        
%000000         default: tx_state <= TX_IDLE;
              endcase
            end
          end
        
 1785196   always_comb begin
 1785196     rx_serial_in = ctrl_loopback_en ? uart_tx_o : uart_rx_i;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_serial_q  <= 1'b1;
 000221       rx_serial_qq <= 1'b1;
 356464     end else begin
 356464       rx_serial_q  <= rx_serial_in;
 356464       rx_serial_qq <= rx_serial_q;
            end
          end
        
~000017   logic [15:0] rx_os_divisor;
%000001   always_comb begin
%000001     rx_os_divisor = {4'b0, ctrl_baud_divisor[15:4]};
          end
        
 1785196   always_comb begin
 1785196     rx_os_tick = (rx_baud_cnt == rx_os_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 1785196   always_comb begin
 1634713     if (ctrl_parity_mode == 2'b01)
 150483       rx_expected_parity = rx_parity_calc;
            else
 1634713       rx_expected_parity = ~rx_parity_calc;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_baud_cnt <= 16'h0;
 356464     end else begin
 179157       if (rx_state == RX_IDLE || rx_os_tick) begin
 179157         rx_baud_cnt <= 16'h0;
 177307       end else begin
 177307         rx_baud_cnt <= rx_baud_cnt + 16'h1;
              end
            end
          end
        
 000161   logic        rx_push_valid;
 000062   logic [7:0]  rx_push_data;
 000012   logic        rx_parity_error_det;
 000126   logic        rx_frame_error_det;
%000002   logic        rx_overflow_det;
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_state       <= RX_IDLE;
 000221       rx_os_cnt      <= 4'h0;
 000221       rx_bit_idx     <= 3'h0;
 000221       rx_shift_reg   <= 8'h0;
 000221       rx_parity_calc <= 1'b0;
 000221       rx_push_valid  <= 1'b0;
 000221       rx_push_data   <= 8'h0;
 000221       rx_parity_error_det <= 1'b0;
 000221       rx_frame_error_det  <= 1'b0;
 000221       rx_overflow_det     <= 1'b0;
 000221       rx_active      <= 1'b0;
 356464     end else begin
 356464       rx_push_valid       <= 1'b0;
 356464       rx_parity_error_det <= 1'b0;
 356464       rx_frame_error_det  <= 1'b0;
 356464       rx_overflow_det     <= 1'b0;
        
 356464       case (rx_state)
 155257         RX_IDLE: begin
 155257           rx_os_cnt  <= 4'h0;
 155257           rx_bit_idx <= 3'h0;
 155257           rx_active  <= 1'b0;
 212522           if (ctrl_rx_enable && rx_serial_qq == 1'b0) begin
 000276             rx_state  <= RX_START_DET;
 000276             rx_os_cnt <= 4'h1;
 000276             rx_active <= 1'b1;
                  end
                end
        
 020336         RX_START_DET: begin
 018128           if (rx_os_tick) begin
 002208             rx_os_cnt <= rx_os_cnt + 4'h1;
 001932             if (rx_os_cnt == 4'd8) begin
 000165               if (rx_serial_qq == 1'b0) begin
 000165                 rx_state      <= RX_DATA;
 000165                 rx_os_cnt     <= 4'h0;
 000165                 rx_bit_idx    <= 3'h0;
 000165                 rx_parity_calc <= 1'b0;
 000111               end else begin
 000111                 rx_state <= RX_IDLE;
                      end
                    end
                  end
                end
        
 167272         RX_DATA: begin
 147416           if (rx_os_tick) begin
 019856             rx_os_cnt <= rx_os_cnt + 4'h1;
 018708             if (rx_os_cnt == 4'd15) begin
 001148               rx_os_cnt <= 4'h0;
                    end
 018544             if (rx_os_cnt == 4'd8) begin
 001312               rx_shift_reg[rx_bit_idx] <= rx_serial_qq;
 001312               rx_parity_calc <= rx_parity_calc ^ rx_serial_qq;
 001149               if (rx_bit_idx == 3'd7) begin
 000138                 if (ctrl_parity_mode != 2'b00)
 000025                   rx_state <= RX_PARITY;
                        else
 000138                   rx_state <= RX_STOP;
 000163                 rx_os_cnt <= 4'h0;
 001149               end else begin
 001149                 rx_bit_idx <= rx_bit_idx + 3'h1;
                      end
                    end
                  end
                end
        
 000855         RX_PARITY: begin
 000630           if (rx_os_tick) begin
 000225             rx_os_cnt <= rx_os_cnt + 4'h1;
~000225             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
 000200             if (rx_os_cnt == 4'd8) begin
 000013               if (rx_serial_qq != rx_expected_parity) begin
 000012                 rx_parity_error_det <= 1'b1;
                      end
 000025               rx_state  <= RX_STOP;
 000025               rx_os_cnt <= 4'h0;
                    end
                  end
                end
        
 012330         RX_STOP: begin
 010863           if (rx_os_tick) begin
 001467             rx_os_cnt <= rx_os_cnt + 4'h1;
~001467             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
 001304             if (rx_os_cnt == 4'd8) begin
 000121               if (rx_serial_qq == 1'b0) begin
 000121                 rx_frame_error_det <= 1'b1;
                      end
 000147               if (ctrl_stop_bits) begin
 000016                 rx_state  <= RX_STOP2;
 000016                 rx_os_cnt <= 4'h0;
 000147               end else begin
~000145                 if (rx_fifo_full) begin
%000002                   rx_overflow_det <= 1'b1;
 000145                 end else begin
 000145                   rx_push_valid <= 1'b1;
 000145                   rx_push_data  <= rx_shift_reg;
                        end
 000147                 rx_state <= RX_IDLE;
                      end
                    end
                  end
                end
        
 000414         RX_STOP2: begin
 000270           if (rx_os_tick) begin
 000144             rx_os_cnt <= rx_os_cnt + 4'h1;
~000144             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
 000128             if (rx_os_cnt == 4'd8) begin
~000011               if (rx_serial_qq == 1'b0) begin
%000005                 rx_frame_error_det <= 1'b1;
                      end
~000016               if (rx_fifo_full) begin
%000000                 rx_overflow_det <= 1'b1;
 000016               end else begin
 000016                 rx_push_valid <= 1'b1;
 000016                 rx_push_data  <= rx_shift_reg;
                      end
 000016               rx_state <= RX_IDLE;
                    end
                  end
                end
        
%000000         default: rx_state <= RX_IDLE;
              endcase
            end
          end
        
          assign rx_fifo_push  = rx_push_valid;
          assign rx_fifo_wdata = rx_push_data;
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_overrun_sticky    <= 1'b0;
 000221       rx_parity_err_sticky <= 1'b0;
 000221       rx_frame_err_sticky  <= 1'b0;
 356464     end else begin
 356453       if (fifo_ctrl_rx_rst) begin
 000011         rx_overrun_sticky    <= 1'b0;
 000011         rx_parity_err_sticky <= 1'b0;
 000011         rx_frame_err_sticky  <= 1'b0;
 356453       end else begin
~356451         if (rx_overflow_det)     rx_overrun_sticky    <= 1'b1;
 356441         if (rx_parity_error_det) rx_parity_err_sticky <= 1'b1;
 356327         if (rx_frame_error_det)  rx_frame_err_sticky  <= 1'b1;
              end
            end
          end
        
%000001   always_comb begin
%000001     rx_timeout_thresh = {16'h0, ctrl_baud_divisor} * 32'd16;
          end
        
 356685   always_ff @(posedge clk_i or negedge rst_ni) begin
 356464     if (!rst_ni) begin
 000221       rx_timeout_cnt   <= 32'h0;
 000221       rx_timeout_event <= 1'b0;
 356464     end else begin
 356464       rx_timeout_event <= 1'b0;
 201481       if (rx_active || rx_state != RX_IDLE) begin
 201481         rx_timeout_cnt <= 32'h0;
 108106       end else if (!rx_fifo_empty && ctrl_rx_enable) begin
 107967         if (rx_serial_qq == 1'b1) begin
 091923           if (rx_timeout_cnt < rx_timeout_thresh) begin
 091923             rx_timeout_cnt <= rx_timeout_cnt + 32'h1;
 016044           end else begin
 016044             rx_timeout_event <= 1'b1;
                  end
 000139         end else begin
 000139           rx_timeout_cnt <= 32'h0;
                end
 046877       end else begin
 046877         rx_timeout_cnt <= 32'h0;
              end
            end
          end
        
 1785196   always_comb begin
 1785196     intr_hw_set = '0;
        
 1120102     if (tx_fifo_level <= {1'b0, fifo_ctrl_tx_watermark} && ctrl_tx_enable)
 1120102       intr_hw_set[0] = 1'b1;
        
 993662     if (rx_fifo_level >= {1'b0, fifo_ctrl_rx_watermark} && ctrl_rx_enable)
 993662       intr_hw_set[1] = 1'b1;
        
 1103860     if (tx_fifo_empty && ctrl_tx_enable)
 1103860       intr_hw_set[2] = 1'b1;
        
 1785186     if (rx_overflow_det)
 000010       intr_hw_set[3] = 1'b1;
        
 1784566     if (rx_frame_error_det)
 000630       intr_hw_set[4] = 1'b1;
        
 1785136     if (rx_parity_error_det)
 000060       intr_hw_set[5] = 1'b1;
        
 1704879     if (rx_timeout_event)
 080317       intr_hw_set[6] = 1'b1;
          end
        
          assign alert_o = 1'b0;
        
        endmodule
        
