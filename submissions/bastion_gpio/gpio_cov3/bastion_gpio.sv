//      // verilator_coverage annotation
        module bastion_gpio
          import dv_common_pkg::*;
        (
 001037   input  logic        clk_i,
 000027   input  logic        rst_ni,
 000210   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~000090   input  logic [2:0]  tl_a_opcode_i,
~000104   input  logic [31:0] tl_a_address_i,
 000060   input  logic [31:0] tl_a_data_i,
 000027   input  logic [3:0]  tl_a_mask_i,
%000005   input  logic [7:0]  tl_a_source_i,
~000027   input  logic [1:0]  tl_a_size_i,
 000210   output logic        tl_d_valid_o,
 000093   input  logic        tl_d_ready_i,
~000035   output logic [2:0]  tl_d_opcode_o,
 000034   output logic [31:0] tl_d_data_o,
%000005   output logic [7:0]  tl_d_source_o,
%000000   output logic        tl_d_error_o,
~000011   input  logic [31:0] gpio_i,
%000009   output logic [31:0] gpio_o,
%000008   output logic [31:0] gpio_oe_o,
~000011   output logic [31:0] intr_o,
%000000   output logic        alert_o
        );
        
          localparam logic [31:0] ADDR_DATA_IN              = 32'h00;
          localparam logic [31:0] ADDR_DATA_OUT             = 32'h04;
          localparam logic [31:0] ADDR_DIR                  = 32'h08;
          localparam logic [31:0] ADDR_INTR_STATE           = 32'h0C;
          localparam logic [31:0] ADDR_INTR_ENABLE          = 32'h10;
          localparam logic [31:0] ADDR_INTR_TEST            = 32'h14;
          localparam logic [31:0] ADDR_INTR_CTRL_EN_RISING  = 32'h18;
          localparam logic [31:0] ADDR_INTR_CTRL_EN_FALLING = 32'h1C;
          localparam logic [31:0] ADDR_INTR_CTRL_EN_LVLHIGH = 32'h20;
          localparam logic [31:0] ADDR_INTR_CTRL_EN_LVLLOW  = 32'h24;
          localparam logic [31:0] ADDR_MASKED_OUT_LOWER     = 32'h28;
          localparam logic [31:0] ADDR_MASKED_OUT_UPPER     = 32'h2C;
        
%000009   logic [31:0] reg_data_out;
%000008   logic [31:0] reg_dir;
~000020   logic [31:0] reg_intr_state;
%000009   logic [31:0] reg_intr_enable;
%000005   logic [31:0] reg_intr_test;
%000006   logic [31:0] reg_intr_ctrl_en_rising;
%000004   logic [31:0] reg_intr_ctrl_en_falling;
%000004   logic [31:0] reg_intr_ctrl_en_lvlhigh;
%000004   logic [31:0] reg_intr_ctrl_en_lvllow;
        
~000011   logic [31:0] gpio_sync_q1;
~000011   logic [31:0] gpio_sync_q2;
~000011   logic [31:0] gpio_sync_prev;
        
~000011   logic [31:0] rising_edge_det;
%000006   logic [31:0] falling_edge_det;
        
%000004   logic [31:0] intr_rising;
%000002   logic [31:0] intr_falling;
%000003   logic [31:0] intr_lvlhigh;
%000004   logic [31:0] intr_lvllow;
~000012   logic [31:0] intr_combined;
        
~000017   logic [31:0] intr_state_set;
~000011   logic [31:0] intr_state_clr;
        
 000210   logic        tl_req_valid;
 000120   logic        tl_is_write;
 000090   logic        tl_is_read;
~000104   logic [31:0] tl_addr;
 000060   logic [31:0] tl_wdata;
 000101   logic [31:0] tl_rdata;
%000000   logic        tl_error;
%000005   logic [7:0]  tl_source;
        
 000210   logic        pending_resp;
 000034   logic [31:0] resp_data;
%000005   logic [7:0]  resp_source;
%000000   logic        resp_error;
 000035   logic        resp_is_read;
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       gpio_sync_q1 <= 32'h0;
 000161       gpio_sync_q2 <= 32'h0;
 000902     end else begin
 000902       gpio_sync_q1 <= gpio_i;
 000902       gpio_sync_q2 <= gpio_sync_q1;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       gpio_sync_prev <= 32'h0;
 000902     end else begin
 000902       gpio_sync_prev <= gpio_sync_q2;
            end
          end
        
%000001   always_comb begin
%000001     rising_edge_det  = gpio_sync_q2 & ~gpio_sync_prev;
%000001     falling_edge_det = ~gpio_sync_q2 & gpio_sync_prev;
          end
        
%000001   always_comb begin
%000001     intr_rising  = rising_edge_det & reg_intr_ctrl_en_rising;
%000001     intr_falling = falling_edge_det & reg_intr_ctrl_en_falling;
%000001     intr_lvlhigh = gpio_sync_q2 & reg_intr_ctrl_en_lvlhigh;
%000001     intr_lvllow  = ~gpio_sync_q2 & reg_intr_ctrl_en_lvllow;
          end
        
%000001   always_comb begin
%000001     intr_combined = intr_rising | intr_falling | intr_lvlhigh | intr_lvllow;
          end
        
%000001   always_comb begin
%000001     intr_state_set = intr_combined | reg_intr_test;
          end
        
 005811   always_comb begin
~005811     tl_req_valid = tl_a_valid_i & tl_a_ready_o;
~005811     tl_is_write  = tl_req_valid & ((tl_a_opcode_i == 3'd0) | (tl_a_opcode_i == 3'd1));
 005811     tl_is_read   = tl_req_valid & (tl_a_opcode_i == 3'd4);
 005811     tl_addr      = {tl_a_address_i[31:2], 2'b00};
 005811     tl_wdata     = tl_a_data_i;
 005811     tl_source    = tl_a_source_i;
          end
        
 005811   always_comb begin
~005811     tl_a_ready_o = !pending_resp | tl_d_ready_i;
          end
        
 005811   always_comb begin
 005811     tl_rdata = 32'h0;
 005811     tl_error = 1'b0;
        
 005811     case (tl_addr)
 004845       ADDR_DATA_IN: begin
 004845         tl_rdata = gpio_sync_q2;
              end
 000294       ADDR_DATA_OUT: begin
 000294         tl_rdata = reg_data_out;
              end
 000096       ADDR_DIR: begin
 000096         tl_rdata = reg_dir;
              end
 000162       ADDR_INTR_STATE: begin
 000162         tl_rdata = reg_intr_state;
              end
 000084       ADDR_INTR_ENABLE: begin
 000084         tl_rdata = reg_intr_enable;
              end
 000042       ADDR_INTR_TEST: begin
 000042         tl_rdata = reg_intr_test;
              end
 000066       ADDR_INTR_CTRL_EN_RISING: begin
 000066         tl_rdata = reg_intr_ctrl_en_rising;
              end
 000048       ADDR_INTR_CTRL_EN_FALLING: begin
 000048         tl_rdata = reg_intr_ctrl_en_falling;
              end
 000054       ADDR_INTR_CTRL_EN_LVLHIGH: begin
 000054         tl_rdata = reg_intr_ctrl_en_lvlhigh;
              end
 000048       ADDR_INTR_CTRL_EN_LVLLOW: begin
 000048         tl_rdata = reg_intr_ctrl_en_lvllow;
              end
 000030       ADDR_MASKED_OUT_LOWER: begin
 000030         tl_rdata = {16'h0, reg_data_out[15:0]};
              end
 000030       ADDR_MASKED_OUT_UPPER: begin
 000030         tl_rdata = {16'h0, reg_data_out[31:16]};
              end
 000012       default: begin
 000012         tl_rdata = 32'h0;
              end
            endcase
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       pending_resp <= 1'b0;
 000161       resp_data    <= 32'h0;
 000161       resp_source  <= 8'h0;
 000161       resp_error   <= 1'b0;
 000161       resp_is_read <= 1'b0;
 000902     end else begin
 000692       if (pending_resp & tl_d_ready_i) begin
 000210         pending_resp <= 1'b0;
              end
 000692       if (tl_req_valid) begin
 000210         pending_resp <= 1'b1;
 000210         resp_data    <= tl_rdata;
 000210         resp_source  <= tl_source;
 000210         resp_error   <= tl_error;
 000210         resp_is_read <= tl_is_read;
              end
            end
          end
        
 005811   always_comb begin
 005811     tl_d_valid_o  = pending_resp;
 005811     tl_d_data_o   = resp_data;
 005811     tl_d_source_o = resp_source;
 005811     tl_d_error_o  = resp_error;
 005811     tl_d_opcode_o = resp_is_read ? 3'd1 : 3'd0;
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_data_out <= 32'h0;
 000902     end else begin
 000782       if (tl_is_write) begin
 000120         case (tl_addr)
 000042           ADDR_DATA_OUT: begin
 000042             reg_data_out <= tl_wdata;
                  end
%000003           ADDR_MASKED_OUT_LOWER: begin
~000048             for (int i = 0; i < 16; i++) begin
 000028               if (tl_wdata[i + 16]) begin
 000020                 reg_data_out[i] <= tl_wdata[i];
                      end
                    end
                  end
%000003           ADDR_MASKED_OUT_UPPER: begin
~000048             for (int i = 0; i < 16; i++) begin
 000028               if (tl_wdata[i + 16]) begin
 000028                 reg_data_out[i + 16] <= tl_wdata[i];
                      end
                    end
                  end
 000072           default: ;
                endcase
              end
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_dir <= 32'h0;
 000888     end else if (tl_is_write && (tl_addr == ADDR_DIR)) begin
 000014       reg_dir <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_enable <= 32'h0;
 000890     end else if (tl_is_write && (tl_addr == ADDR_INTR_ENABLE)) begin
 000012       reg_intr_enable <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_test <= 32'h0;
 000902     end else begin
~000897       if (tl_is_write && (tl_addr == ADDR_INTR_TEST)) begin
%000005         reg_intr_test <= tl_wdata;
 000897       end else begin
 000897         reg_intr_test <= 32'h0;
              end
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_ctrl_en_rising <= 32'h0;
~000893     end else if (tl_is_write && (tl_addr == ADDR_INTR_CTRL_EN_RISING)) begin
%000009       reg_intr_ctrl_en_rising <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_ctrl_en_falling <= 32'h0;
~000896     end else if (tl_is_write && (tl_addr == ADDR_INTR_CTRL_EN_FALLING)) begin
%000006       reg_intr_ctrl_en_falling <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_ctrl_en_lvlhigh <= 32'h0;
~000895     end else if (tl_is_write && (tl_addr == ADDR_INTR_CTRL_EN_LVLHIGH)) begin
%000007       reg_intr_ctrl_en_lvlhigh <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_ctrl_en_lvllow <= 32'h0;
~000896     end else if (tl_is_write && (tl_addr == ADDR_INTR_CTRL_EN_LVLLOW)) begin
%000006       reg_intr_ctrl_en_lvllow <= tl_wdata;
            end
          end
        
 001063   always_ff @(posedge clk_i or negedge rst_ni) begin
 000902     if (!rst_ni) begin
 000161       reg_intr_state <= 32'h0;
 000902     end else begin
 000902       reg_intr_state <= (reg_intr_state | intr_state_set) & ~intr_state_clr;
            end
          end
        
 005811   always_comb begin
 005811     intr_state_clr = 32'h0;
 005745     if (tl_is_write && (tl_addr == ADDR_INTR_STATE)) begin
 000066       intr_state_clr = tl_wdata;
            end
          end
        
%000001   always_comb begin
%000001     intr_o = reg_intr_state & reg_intr_enable;
          end
        
%000001   always_comb begin
%000001     gpio_o    = reg_data_out;
%000001     gpio_oe_o = reg_dir;
          end
        
          assign alert_o = 1'b0;
        
        endmodule
        
