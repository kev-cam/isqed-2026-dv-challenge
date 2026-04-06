//      // verilator_coverage annotation
        module nexus_uart
          import dv_common_pkg::*;
        (
 267835   input  logic        clk_i,
 000020   input  logic        rst_ni,
        
 000165   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~000054   input  logic [2:0]  tl_a_opcode_i,
~000076   input  logic [31:0] tl_a_address_i,
~000055   input  logic [31:0] tl_a_data_i,
 000020   input  logic [3:0]  tl_a_mask_i,
%000000   input  logic [7:0]  tl_a_source_i,
~000020   input  logic [1:0]  tl_a_size_i,
        
 000165   output logic        tl_d_valid_o,
 000109   input  logic        tl_d_ready_i,
~000038   output logic [2:0]  tl_d_opcode_o,
~000021   output logic [31:0] tl_d_data_o,
%000000   output logic [7:0]  tl_d_source_o,
%000000   output logic        tl_d_error_o,
        
 000094   output logic        uart_tx_o,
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
        
 000014   logic        ctrl_tx_enable;
 000015   logic        ctrl_rx_enable;
~000014   logic [15:0] ctrl_baud_divisor;
%000004   logic [1:0]  ctrl_parity_mode;
%000001   logic        ctrl_stop_bits;
%000007   logic        ctrl_loopback_en;
~000015   logic [31:0] ctrl_reg;
        
%000002   logic [4:0]  fifo_ctrl_tx_watermark;
%000001   logic [4:0]  fifo_ctrl_rx_watermark;
%000003   logic        fifo_ctrl_tx_rst;
%000007   logic        fifo_ctrl_rx_rst;
        
~000015   logic [NUM_IRQS-1:0] intr_state;
%000008   logic [NUM_IRQS-1:0] intr_enable;
~000045   logic [NUM_IRQS-1:0] intr_hw_set;
        
%000004   logic [7:0]  tx_fifo_mem [FIFO_DEPTH];
~000024   logic [FIFO_AW:0] tx_wptr;
~000021   logic [FIFO_AW:0] tx_rptr;
 000033   logic        tx_fifo_empty;
%000000   logic        tx_fifo_full;
~000036   logic [5:0]  tx_fifo_level;
 000038   logic        tx_fifo_push;
 000033   logic        tx_fifo_pop;
~000021   logic [7:0]  tx_fifo_wdata;
 000017   logic [7:0]  tx_fifo_rdata;
        
%000005   logic [7:0]  rx_fifo_mem [FIFO_DEPTH];
~000034   logic [FIFO_AW:0] rx_wptr;
~000010   logic [FIFO_AW:0] rx_rptr;
 000018   logic        rx_fifo_empty;
%000001   logic        rx_fifo_full;
~000034   logic [5:0]  rx_fifo_level;
 000054   logic        rx_fifo_push;
 000010   logic        rx_fifo_pop;
~000023   logic [7:0]  rx_fifo_wdata;
~000012   logic [7:0]  rx_fifo_rdata;
        
%000001   logic        rx_overrun_sticky;
%000002   logic        rx_parity_err_sticky;
%000009   logic        rx_frame_err_sticky;
        
~000056   tx_state_e   tx_state;
~077336   logic [15:0] tx_baud_cnt;
 000353   logic        tx_baud_tick;
 000132   logic [2:0]  tx_bit_idx;
~000013   logic [7:0]  tx_shift_reg;
%000005   logic        tx_parity_bit;
        
~000098   rx_state_e   rx_state;
~061090   logic [15:0] rx_baud_cnt;
 007939   logic        rx_os_tick;
 003964   logic [3:0]  rx_os_cnt;
 000220   logic [2:0]  rx_bit_idx;
~000023   logic [7:0]  rx_shift_reg;
 000091   logic        rx_parity_calc;
        
 000096   logic        rx_expected_parity;
        
 000137   logic        rx_serial_in;
 000137   logic        rx_serial_q;
 000137   logic        rx_serial_qq;
        
~041413   logic [31:0] rx_timeout_cnt;
 000043   logic        rx_timeout_event;
~000014   logic [31:0] rx_timeout_thresh;
 000052   logic        rx_active;
        
 000165   logic        tl_req_valid;
 000055   logic        tl_req_write;
~000076   logic [31:0] tl_req_addr;
~000055   logic [31:0] tl_req_wdata;
~000028   logic [31:0] tl_rsp_rdata;
%000000   logic        tl_rsp_error;
 000165   logic        tl_rsp_pending;
        
 1340224   always_comb begin
~1340224     tl_req_valid = tl_a_valid_i & tl_a_ready_o;
~1340224     tl_req_write = (tl_a_opcode_i == 3'd0) || (tl_a_opcode_i == 3'd1);
 1340224     tl_req_addr  = {tl_a_address_i[31:2], 2'b00};
 1340224     tl_req_wdata = tl_a_data_i;
          end
        
 1340224   always_comb begin
~1340224     tl_a_ready_o = !tl_rsp_pending || tl_d_ready_i;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       tl_rsp_pending <= 1'b0;
 000119       tl_d_valid_o   <= 1'b0;
 000119       tl_d_opcode_o  <= 3'd0;
 000119       tl_d_data_o    <= 32'd0;
 000119       tl_d_source_o  <= 8'd0;
 000119       tl_d_error_o   <= 1'b0;
 267735     end else begin
 267570       if (tl_rsp_pending && tl_d_ready_i) begin
 000165         tl_rsp_pending <= 1'b0;
 000165         tl_d_valid_o   <= 1'b0;
              end
 267570       if (tl_req_valid) begin
 000165         tl_rsp_pending <= 1'b1;
 000165         tl_d_valid_o   <= 1'b1;
 000165         tl_d_opcode_o  <= tl_req_write ? 3'd0 : 3'd1;
 000165         tl_d_data_o    <= tl_rsp_rdata;
 000165         tl_d_source_o  <= tl_a_source_i;
 000165         tl_d_error_o   <= tl_rsp_error;
              end
            end
          end
        
 1340224   always_comb begin
 1340224     tl_rsp_rdata = 32'h0;
 1340224     tl_rsp_error = 1'b0;
 1340224     tx_fifo_push = 1'b0;
 1340224     tx_fifo_wdata = 8'h0;
 1340224     rx_fifo_pop  = 1'b0;
        
 1339234     if (tl_req_valid) begin
 000666       if (tl_req_write) begin
 000666         case (tl_req_addr)
                  ADDR_CTRL,
                  ADDR_TXDATA,
                  ADDR_FIFO_CTRL,
                  ADDR_INTR_STATE,
                  ADDR_INTR_ENABLE,
 000666           ADDR_INTR_TEST: ;
                  ADDR_STATUS,
%000000           ADDR_RXDATA: tl_rsp_error = 1'b1;
%000000           default: tl_rsp_error = 1'b1;
                endcase
        
 000438         if (tl_req_addr == ADDR_TXDATA) begin
 000228           tx_fifo_push  = 1'b1;
 000228           tx_fifo_wdata = tl_req_wdata[7:0];
                end
 000324       end else begin
 000324         case (tl_req_addr)
%000000           ADDR_CTRL:        tl_rsp_rdata = ctrl_reg;
 000120           ADDR_STATUS:      tl_rsp_rdata = {13'b0, rx_frame_err_sticky, rx_parity_err_sticky,
 000120                                              rx_overrun_sticky, rx_fifo_level, tx_fifo_level,
 000120                                              rx_fifo_full, rx_fifo_empty, tx_fifo_full, tx_fifo_empty};
%000000           ADDR_TXDATA:      begin tl_rsp_rdata = 32'h0; tl_rsp_error = 1'b1; end
 000060           ADDR_RXDATA:      begin
 000060                               tl_rsp_rdata = {24'h0, rx_fifo_rdata};
 000170                               rx_fifo_pop  = ~rx_fifo_empty;
                                    end
%000006           ADDR_FIFO_CTRL:   tl_rsp_rdata = {20'b0, 2'b0, fifo_ctrl_rx_watermark, fifo_ctrl_tx_watermark};
 000138           ADDR_INTR_STATE:  tl_rsp_rdata = {25'b0, intr_state};
%000000           ADDR_INTR_ENABLE: tl_rsp_rdata = {25'b0, intr_enable};
%000000           ADDR_INTR_TEST:   tl_rsp_rdata = 32'h0;
%000000           default:          tl_rsp_error = 1'b1;
                endcase
              end
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       ctrl_reg          <= 32'h0;
 000119       ctrl_tx_enable    <= 1'b0;
 000119       ctrl_rx_enable    <= 1'b0;
 000119       ctrl_baud_divisor <= 16'h0;
 000119       ctrl_parity_mode  <= 2'b00;
 000119       ctrl_stop_bits    <= 1'b0;
 000119       ctrl_loopback_en  <= 1'b0;
 267710     end else if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_CTRL) begin
 000025       ctrl_reg          <= tl_req_wdata;
 000025       ctrl_tx_enable    <= tl_req_wdata[0];
 000025       ctrl_rx_enable    <= tl_req_wdata[1];
 000025       ctrl_baud_divisor <= tl_req_wdata[17:2];
 000025       ctrl_parity_mode  <= tl_req_wdata[19:18];
 000025       ctrl_stop_bits    <= tl_req_wdata[20];
 000025       ctrl_loopback_en  <= tl_req_wdata[21];
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       fifo_ctrl_tx_watermark <= 5'd1;
 000119       fifo_ctrl_rx_watermark <= 5'd1;
 000119       fifo_ctrl_tx_rst       <= 1'b0;
 000119       fifo_ctrl_rx_rst       <= 1'b0;
 267735     end else begin
~267732       if (fifo_ctrl_tx_rst) fifo_ctrl_tx_rst <= 1'b0;
~267728       if (fifo_ctrl_rx_rst) fifo_ctrl_rx_rst <= 1'b0;
        
~267727       if (tl_req_valid && tl_req_write && tl_req_addr == ADDR_FIFO_CTRL) begin
%000008         fifo_ctrl_tx_watermark <= tl_req_wdata[4:0];
%000008         fifo_ctrl_rx_watermark <= tl_req_wdata[9:5];
%000008         fifo_ctrl_tx_rst       <= tl_req_wdata[10];
%000008         fifo_ctrl_rx_rst       <= tl_req_wdata[11];
              end
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       intr_state  <= '0;
 000119       intr_enable <= '0;
 267735     end else begin
 267735       intr_state <= intr_state | intr_hw_set;
        
 267624       if (tl_req_valid && tl_req_write) begin
 000099         if (tl_req_addr == ADDR_INTR_STATE) begin
 000012           intr_state <= (intr_state | intr_hw_set) & ~tl_req_wdata[NUM_IRQS-1:0];
                end
 000090         if (tl_req_addr == ADDR_INTR_ENABLE) begin
 000021           intr_enable <= tl_req_wdata[NUM_IRQS-1:0];
                end
~000104         if (tl_req_addr == ADDR_INTR_TEST) begin
%000007           intr_state <= intr_state | intr_hw_set | tl_req_wdata[NUM_IRQS-1:0];
                end
              end
            end
          end
        
%000001   always_comb begin
%000001     intr_o = intr_state & intr_enable;
          end
        
 1340224   always_comb begin
 1340224     tx_fifo_empty = (tx_wptr == tx_rptr);
~1340224     tx_fifo_full  = (tx_wptr[FIFO_AW] != tx_rptr[FIFO_AW]) &&
 1340224                     (tx_wptr[FIFO_AW-1:0] == tx_rptr[FIFO_AW-1:0]);
 1340224     tx_fifo_level = tx_wptr - tx_rptr;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       tx_wptr <= '0;
%000003     end else if (fifo_ctrl_tx_rst) begin
%000003       tx_wptr <= '0;
~267694     end else if (tx_fifo_push && !tx_fifo_full) begin
 000038       tx_fifo_mem[tx_wptr[FIFO_AW-1:0]] <= tx_fifo_wdata;
 000038       tx_wptr <= tx_wptr + 1'b1;
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       tx_rptr <= '0;
%000003     end else if (fifo_ctrl_tx_rst) begin
%000003       tx_rptr <= '0;
 267699     end else if (tx_fifo_pop && !tx_fifo_empty) begin
 000033       tx_rptr <= tx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     tx_fifo_rdata = tx_fifo_mem[tx_rptr[FIFO_AW-1:0]];
          end
        
 1340224   always_comb begin
 1340224     rx_fifo_empty = (rx_wptr == rx_rptr);
 1340224     rx_fifo_full  = (rx_wptr[FIFO_AW] != rx_rptr[FIFO_AW]) &&
 1340224                     (rx_wptr[FIFO_AW-1:0] == rx_rptr[FIFO_AW-1:0]);
 1340224     rx_fifo_level = rx_wptr - rx_rptr;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_wptr <= '0;
%000007     end else if (fifo_ctrl_rx_rst) begin
%000007       rx_wptr <= '0;
 267674     end else if (rx_fifo_push && !rx_fifo_full) begin
 000054       rx_fifo_mem[rx_wptr[FIFO_AW-1:0]] <= rx_fifo_wdata;
 000054       rx_wptr <= rx_wptr + 1'b1;
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_rptr <= '0;
%000007     end else if (fifo_ctrl_rx_rst) begin
%000007       rx_rptr <= '0;
 267718     end else if (rx_fifo_pop && !rx_fifo_empty) begin
 000010       rx_rptr <= rx_rptr + 1'b1;
            end
          end
        
%000001   always_comb begin
%000001     rx_fifo_rdata = rx_fifo_mem[rx_rptr[FIFO_AW-1:0]];
          end
        
 000033   logic tx_fifo_pop_req;
          assign tx_fifo_pop = tx_fifo_pop_req;
        
 1340224   always_comb begin
 1340224     tx_baud_tick = (tx_baud_cnt == ctrl_baud_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       tx_baud_cnt <= 16'h0;
 267735     end else begin
 154487       if (tx_state == TX_IDLE || tx_baud_tick) begin
 113248         tx_baud_cnt <= 16'h0;
 154487       end else begin
 154487         tx_baud_cnt <= tx_baud_cnt + 16'h1;
              end
            end
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       tx_state     <= TX_IDLE;
 000119       uart_tx_o    <= 1'b1;
 000119       tx_bit_idx   <= 3'h0;
 000119       tx_shift_reg <= 8'h0;
 000119       tx_parity_bit <= 1'b0;
 000119       tx_fifo_pop_req <= 1'b0;
 267735     end else begin
 267735       tx_fifo_pop_req <= 1'b0;
        
 267735       case (tx_state)
 112895         TX_IDLE: begin
 112895           uart_tx_o <= 1'b1;
 260979           if (ctrl_tx_enable && !tx_fifo_empty) begin
 000033             tx_shift_reg <= tx_fifo_rdata;
 000033             tx_fifo_pop_req <= 1'b1;
 000033             tx_state <= TX_START;
 000033             tx_bit_idx <= 3'h0;
 000011             if (ctrl_parity_mode == 2'b01)
 000011               tx_parity_bit <= ^tx_fifo_rdata;
 000011             else if (ctrl_parity_mode == 2'b10)
 000011               tx_parity_bit <= ~(^tx_fifo_rdata);
                    else
 000011               tx_parity_bit <= 1'b0;
                  end
                end
        
 015048         TX_START: begin
 015048           uart_tx_o <= 1'b0;
 015015           if (tx_baud_tick) begin
 000033             tx_state <= TX_DATA;
 000033             tx_bit_idx <= 3'h0;
                  end
                end
        
 120384         TX_DATA: begin
 120384           uart_tx_o <= tx_shift_reg[tx_bit_idx];
 120120           if (tx_baud_tick) begin
 000231             if (tx_bit_idx == 3'd7) begin
 000022               if (ctrl_parity_mode != 2'b00)
 000022                 tx_state <= TX_PARITY;
                      else
 000011                 tx_state <= TX_STOP;
 000231             end else begin
 000231               tx_bit_idx <= tx_bit_idx + 3'h1;
                    end
                  end
                end
        
 004104         TX_PARITY: begin
 004104           uart_tx_o <= tx_parity_bit;
 004082           if (tx_baud_tick) begin
 000022             tx_state <= TX_STOP;
                  end
                end
        
 015048         TX_STOP: begin
 015048           uart_tx_o <= 1'b1;
 015015           if (tx_baud_tick) begin
~000032             if (ctrl_stop_bits)
%000001               tx_state <= TX_STOP2;
                    else
 000032               tx_state <= TX_IDLE;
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
        
 1340224   always_comb begin
 1340224     rx_serial_in = ctrl_loopback_en ? uart_tx_o : uart_rx_i;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_serial_q  <= 1'b1;
 000119       rx_serial_qq <= 1'b1;
 267735     end else begin
 267735       rx_serial_q  <= rx_serial_in;
 267735       rx_serial_qq <= rx_serial_q;
            end
          end
        
~000014   logic [15:0] rx_os_divisor;
%000001   always_comb begin
%000001     rx_os_divisor = {4'b0, ctrl_baud_divisor[15:4]};
          end
        
 1340224   always_comb begin
 1340224     rx_os_tick = (rx_baud_cnt == rx_os_divisor) && (ctrl_baud_divisor != 16'h0);
          end
        
 1340224   always_comb begin
 1209947     if (ctrl_parity_mode == 2'b01)
 130277       rx_expected_parity = rx_parity_calc;
            else
 1209947       rx_expected_parity = ~rx_parity_calc;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_baud_cnt <= 16'h0;
 267735     end else begin
 146573       if (rx_state == RX_IDLE || rx_os_tick) begin
 146573         rx_baud_cnt <= 16'h0;
 121162       end else begin
 121162         rx_baud_cnt <= rx_baud_cnt + 16'h1;
              end
            end
          end
        
 000054   logic        rx_push_valid;
~000023   logic [7:0]  rx_push_data;
%000002   logic        rx_parity_error_det;
 000042   logic        rx_frame_error_det;
%000001   logic        rx_overflow_det;
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_state       <= RX_IDLE;
 000119       rx_os_cnt      <= 4'h0;
 000119       rx_bit_idx     <= 3'h0;
 000119       rx_shift_reg   <= 8'h0;
 000119       rx_parity_calc <= 1'b0;
 000119       rx_push_valid  <= 1'b0;
 000119       rx_push_data   <= 8'h0;
 000119       rx_parity_error_det <= 1'b0;
 000119       rx_frame_error_det  <= 1'b0;
 000119       rx_overflow_det     <= 1'b0;
 000119       rx_active      <= 1'b0;
 267735     end else begin
 267735       rx_push_valid       <= 1'b0;
 267735       rx_parity_error_det <= 1'b0;
 267735       rx_frame_error_det  <= 1'b0;
 267735       rx_overflow_det     <= 1'b0;
        
 267735       case (rx_state)
 138634         RX_IDLE: begin
 138634           rx_os_cnt  <= 4'h0;
 138634           rx_bit_idx <= 3'h0;
 138634           rx_active  <= 1'b0;
 174965           if (ctrl_rx_enable && rx_serial_qq == 1'b0) begin
 000093             rx_state  <= RX_START_DET;
 000093             rx_os_cnt <= 4'h1;
 000093             rx_active <= 1'b1;
                  end
                end
        
 013040         RX_START_DET: begin
 012296           if (rx_os_tick) begin
 000744             rx_os_cnt <= rx_os_cnt + 4'h1;
 000651             if (rx_os_cnt == 4'd8) begin
 000055               if (rx_serial_qq == 1'b0) begin
 000055                 rx_state      <= RX_DATA;
 000055                 rx_os_cnt     <= 4'h0;
 000055                 rx_bit_idx    <= 3'h0;
 000055                 rx_parity_calc <= 1'b0;
 000038               end else begin
 000038                 rx_state <= RX_IDLE;
                      end
                    end
                  end
                end
        
 107448         RX_DATA: begin
 100793           if (rx_os_tick) begin
 006655             rx_os_cnt <= rx_os_cnt + 4'h1;
 006270             if (rx_os_cnt == 4'd15) begin
 000385               rx_os_cnt <= 4'h0;
                    end
 006215             if (rx_os_cnt == 4'd8) begin
 000440               rx_shift_reg[rx_bit_idx] <= rx_serial_qq;
 000440               rx_parity_calc <= rx_parity_calc ^ rx_serial_qq;
 000385               if (rx_bit_idx == 3'd7) begin
~000051                 if (ctrl_parity_mode != 2'b00)
%000004                   rx_state <= RX_PARITY;
                        else
 000051                   rx_state <= RX_STOP;
 000055                 rx_os_cnt <= 4'h0;
 000385               end else begin
 000385                 rx_bit_idx <= rx_bit_idx + 3'h1;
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
        
 007992         RX_STOP: begin
 007497           if (rx_os_tick) begin
 000495             rx_os_cnt <= rx_os_cnt + 4'h1;
~000495             if (rx_os_cnt == 4'd15) begin
%000000               rx_os_cnt <= 4'h0;
                    end
 000440             if (rx_os_cnt == 4'd8) begin
 000042               if (rx_serial_qq == 1'b0) begin
 000042                 rx_frame_error_det <= 1'b1;
                      end
~000054               if (ctrl_stop_bits) begin
%000001                 rx_state  <= RX_STOP2;
%000001                 rx_os_cnt <= 4'h0;
 000054               end else begin
~000053                 if (rx_fifo_full) begin
%000001                   rx_overflow_det <= 1'b1;
 000053                 end else begin
 000053                   rx_push_valid <= 1'b1;
 000053                   rx_push_data  <= rx_shift_reg;
                        end
 000054                 rx_state <= RX_IDLE;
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
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_overrun_sticky    <= 1'b0;
 000119       rx_parity_err_sticky <= 1'b0;
 000119       rx_frame_err_sticky  <= 1'b0;
 267735     end else begin
~267728       if (fifo_ctrl_rx_rst) begin
%000007         rx_overrun_sticky    <= 1'b0;
%000007         rx_parity_err_sticky <= 1'b0;
%000007         rx_frame_err_sticky  <= 1'b0;
 267728       end else begin
~267727         if (rx_overflow_det)     rx_overrun_sticky    <= 1'b1;
~267726         if (rx_parity_error_det) rx_parity_err_sticky <= 1'b1;
 267686         if (rx_frame_error_det)  rx_frame_err_sticky  <= 1'b1;
              end
            end
          end
        
%000001   always_comb begin
%000001     rx_timeout_thresh = {16'h0, ctrl_baud_divisor} * 32'd16;
          end
        
 267854   always_ff @(posedge clk_i or negedge rst_ni) begin
 267735     if (!rst_ni) begin
 000119       rx_timeout_cnt   <= 32'h0;
 000119       rx_timeout_event <= 1'b0;
 267735     end else begin
 267735       rx_timeout_event <= 1'b0;
 138541       if (rx_active || rx_state != RX_IDLE) begin
 129194         rx_timeout_cnt <= 32'h0;
 092362       end else if (!rx_fifo_empty && ctrl_rx_enable) begin
 092326         if (rx_serial_qq == 1'b1) begin
 082822           if (rx_timeout_cnt < rx_timeout_thresh) begin
 082822             rx_timeout_cnt <= rx_timeout_cnt + 32'h1;
 009504           end else begin
 009504             rx_timeout_event <= 1'b1;
                  end
 000036         end else begin
 000036           rx_timeout_cnt <= 32'h0;
                end
 046179       end else begin
 046179         rx_timeout_cnt <= 32'h0;
              end
            end
          end
        
 1340224   always_comb begin
 1340224     intr_hw_set = '0;
        
 1050822     if (tx_fifo_level <= {1'b0, fifo_ctrl_tx_watermark} && ctrl_tx_enable)
 1050822       intr_hw_set[0] = 1'b1;
        
 771420     if (rx_fifo_level >= {1'b0, fifo_ctrl_rx_watermark} && ctrl_rx_enable)
 568804       intr_hw_set[1] = 1'b1;
        
 1048820     if (tx_fifo_empty && ctrl_tx_enable)
 1048820       intr_hw_set[2] = 1'b1;
        
~1340219     if (rx_overflow_det)
%000005       intr_hw_set[3] = 1'b1;
        
 1340014     if (rx_frame_error_det)
 000210       intr_hw_set[4] = 1'b1;
        
 1340214     if (rx_parity_error_det)
 000010       intr_hw_set[5] = 1'b1;
        
 1292607     if (rx_timeout_event)
 047617       intr_hw_set[6] = 1'b1;
          end
        
          assign alert_o = 1'b0;
        
        endmodule
        
