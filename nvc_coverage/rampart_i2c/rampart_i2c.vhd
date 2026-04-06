-- This VHDL was converted from Verilog using the
-- Icarus Verilog VHDL Code Generator 13.0 (devel) (f647ae2cb)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

-- Generated from Verilog module rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1)
--   ADDR_ACQDATA = 52
--   ADDR_CTRL = 0
--   ADDR_FDATA = 12
--   ADDR_FIFO_CTRL = 16
--   ADDR_FIFO_STATUS = 20
--   ADDR_HOST_TIMEOUT_CTRL = 60
--   ADDR_INTR_ENABLE = 68
--   ADDR_INTR_STATE = 64
--   ADDR_INTR_TEST = 72
--   ADDR_OVRD = 24
--   ADDR_RDATA = 8
--   ADDR_STATUS = 4
--   ADDR_TARGET_ID = 48
--   ADDR_TIMING0 = 28
--   ADDR_TIMING1 = 32
--   ADDR_TIMING2 = 36
--   ADDR_TIMING3 = 40
--   ADDR_TIMING4 = 44
--   ADDR_TXDATA = 56
--   FIFO_AW = 6
--   FIFO_DEPTH = 64
--   NUM_IRQS = 16
entity rampart_i2c is
  port (
    alert_o : out std_logic;
    clk_i : in std_logic;
    intr_o : out unsigned(15 downto 0);
    rst_ni : in std_logic;
    scl_i : in std_logic;
    scl_o : out std_logic;
    scl_oe_o : out std_logic;
    sda_i : in std_logic;
    sda_o : out std_logic;
    sda_oe_o : out std_logic;
    tl_a_address_i : in unsigned(31 downto 0);
    tl_a_data_i : in unsigned(31 downto 0);
    tl_a_mask_i : in unsigned(3 downto 0);
    tl_a_opcode_i : in unsigned(2 downto 0);
    tl_a_ready_o : out std_logic;
    tl_a_size_i : in unsigned(1 downto 0);
    tl_a_source_i : in unsigned(7 downto 0);
    tl_a_valid_i : in std_logic;
    tl_d_data_o : out unsigned(31 downto 0);
    tl_d_error_o : out std_logic;
    tl_d_opcode_o : out unsigned(2 downto 0);
    tl_d_ready_i : in std_logic;
    tl_d_source_o : out unsigned(7 downto 0);
    tl_d_valid_o : out std_logic
  );
end entity; 

-- Generated from Verilog module rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1)
--   ADDR_ACQDATA = 52
--   ADDR_CTRL = 0
--   ADDR_FDATA = 12
--   ADDR_FIFO_CTRL = 16
--   ADDR_FIFO_STATUS = 20
--   ADDR_HOST_TIMEOUT_CTRL = 60
--   ADDR_INTR_ENABLE = 68
--   ADDR_INTR_STATE = 64
--   ADDR_INTR_TEST = 72
--   ADDR_OVRD = 24
--   ADDR_RDATA = 8
--   ADDR_STATUS = 4
--   ADDR_TARGET_ID = 48
--   ADDR_TIMING0 = 28
--   ADDR_TIMING1 = 32
--   ADDR_TIMING2 = 36
--   ADDR_TIMING3 = 40
--   ADDR_TIMING4 = 44
--   ADDR_TXDATA = 56
--   FIFO_AW = 6
--   FIFO_DEPTH = 64
--   NUM_IRQS = 16
architecture from_verilog of rampart_i2c is
  signal intr_o_Reg : unsigned(15 downto 0);
  signal scl_oe_o_Reg : std_logic;
  signal sda_oe_o_Reg : std_logic;
  signal tl_a_ready_o_Reg : std_logic;
  signal tl_d_data_o_Reg : unsigned(31 downto 0);
  signal tl_d_error_o_Reg : std_logic;
  signal tl_d_opcode_o_Reg : unsigned(2 downto 0);
  signal tl_d_source_o_Reg : unsigned(7 downto 0);
  signal tl_d_valid_o_Reg : std_logic;
  signal acq_fifo_empty : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:147
  signal acq_fifo_full : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:148
  signal acq_fifo_level : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:149
  type acq_fifo_mem_Type is array (63 downto 0) of unsigned(9 downto 0);
  signal acq_fifo_mem : acq_fifo_mem_Type;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:144
  signal acq_fifo_pop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:151
  signal acq_fifo_push : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:150
  signal acq_fifo_rdata : unsigned(9 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:153
  signal acq_fifo_wdata : unsigned(9 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:152
  signal acq_rptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:146
  signal acq_wptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:145
  signal bus_active : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:201
  signal ctrl_host_enable : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:81
  signal ctrl_line_loopback : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:83
  signal ctrl_reg : unsigned(31 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:84
  signal ctrl_target_enable : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:82
  signal fifo_ctrl_acq_rst : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:158
  signal fifo_ctrl_fmt_rst : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:155
  signal fifo_ctrl_rx_rst : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:156
  signal fifo_ctrl_tx_rst : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:157
  signal fmt_fifo_empty : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:114
  signal fmt_fifo_full : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:115
  signal fmt_fifo_level : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:116
  type fmt_fifo_mem_Type is array (63 downto 0) of unsigned(12 downto 0);
  signal fmt_fifo_mem : fmt_fifo_mem_Type;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:111
  signal fmt_fifo_pop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:118
  signal fmt_fifo_push : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:117
  signal fmt_fifo_rdata : unsigned(12 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:120
  signal fmt_fifo_wdata : unsigned(12 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:119
  signal fmt_overflow_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1285
  signal fmt_pop_req : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:662
  signal fmt_rptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:113
  signal fmt_wptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:112
  signal host_ack_received : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:178
  signal host_arb_lost : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:189
  signal host_bit_idx : unsigned(3 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:176
  signal host_cmd_byte : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:188
  signal host_cmd_nakok : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:187
  signal host_cmd_rcont : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:186
  signal host_cmd_readb : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:185
  signal host_cmd_start : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:183
  signal host_cmd_stop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:184
  signal host_read_byte_cnt : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:179
  signal host_read_rcont : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:181
  signal host_read_shift : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:180
  signal host_read_stop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:182
  signal host_scl_drive_low : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:679
  signal host_scl_oe : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:167
  signal host_sda_drive_low : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:680
  signal host_sda_oe : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:168
  signal host_shift_reg : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:177
  signal host_state : unsigned(3 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:172
  signal host_timeout_cnt : unsigned(19 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:199
  signal host_timeout_en : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:105
  signal host_timeout_event : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:200
  signal host_timeout_val : unsigned(19 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:104
  signal host_timing_cnt : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:175
  signal host_timing_done : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:674
  signal intr_enable : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:108
  signal intr_hw_set : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:109
  signal intr_state : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:107
  signal nak_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1288
  signal ovrd_sclval : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:101
  signal ovrd_sdaval : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:102
  signal ovrd_txovrden : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:100
  signal rx_fifo_empty : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:125
  signal rx_fifo_full : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:126
  signal rx_fifo_level : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:127
  type rx_fifo_mem_Type is array (63 downto 0) of unsigned(7 downto 0);
  signal rx_fifo_mem : rx_fifo_mem_Type;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:122
  signal rx_fifo_pop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:129
  signal rx_fifo_push : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:128
  signal rx_fifo_rdata : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:131
  signal rx_fifo_wdata : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:130
  signal rx_overflow_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1286
  signal rx_push_data : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:997
  signal rx_push_valid : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:996
  signal rx_rptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:124
  signal rx_wptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:123
  signal scl_falling : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:622
  signal scl_in : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:160
  signal scl_in_q : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:162
  signal scl_in_qq : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:164
  signal scl_interference_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1268
  signal scl_rising : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:621
  signal sda_falling : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:624
  signal sda_in : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:161
  signal sda_in_q : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:163
  signal sda_in_qq : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:165
  signal sda_interference_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1267
  signal sda_rising : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:623
  signal sda_unstable_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1269
  signal start_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:625
  signal stop_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:626
  signal target_address : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:97
  signal target_mask : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:98
  signal tgt_addr_match : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:196
  signal tgt_addr_shift : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:191
  signal tgt_bit_idx : unsigned(3 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:193
  signal tgt_rw_bit : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:192
  signal tgt_rx_shift : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:194
  signal tgt_scl_drive_low : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1016
  signal tgt_scl_oe : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:169
  signal tgt_sda_drive_low : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1017
  signal tgt_sda_oe : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:170
  signal tgt_state : unsigned(3 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:173
  signal tgt_stretch_needed : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:197
  signal tgt_tx_shift : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:195
  signal timing_t_buf : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:95
  signal timing_t_f : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:89
  signal timing_t_r : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:88
  signal timing_thd_dat : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:93
  signal timing_thd_sta : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:91
  signal timing_thigh : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:87
  signal timing_tlow : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:86
  signal timing_tsu_dat : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:92
  signal timing_tsu_sta : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:90
  signal timing_tsu_sto : unsigned(15 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:94
  signal tl_req_addr : unsigned(31 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:205
  signal tl_req_mask : unsigned(3 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:207
  signal tl_req_source : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:208
  signal tl_req_valid : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:203
  signal tl_req_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:206
  signal tl_req_write : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:204
  signal tl_rsp_error : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:210
  signal tl_rsp_pending : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:211
  signal tl_rsp_rdata : unsigned(31 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:209
  signal trans_complete_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1289
  signal tx_fifo_empty : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:136
  signal tx_fifo_full : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:137
  signal tx_fifo_level : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:138
  type tx_fifo_mem_Type is array (63 downto 0) of unsigned(7 downto 0);
  signal tx_fifo_mem : tx_fifo_mem_Type;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:133
  signal tx_fifo_pop : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:140
  signal tx_fifo_push : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:139
  signal tx_fifo_rdata : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:142
  signal tx_fifo_wdata : unsigned(7 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:141
  signal tx_overflow_det : std_logic;  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:1287
  signal tx_rptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:135
  signal tx_wptr : unsigned(6 downto 0);  -- Declared at ../../duts/rampart_i2c/rampart_i2c.sv:134
  
  function Boolean_To_Logic(B : Boolean) return std_logic is
  begin
    if B then
      return '1';
    else
      return '0';
    end if;
  end function;
begin
  intr_o <= intr_o_Reg;
  scl_oe_o <= scl_oe_o_Reg;
  sda_oe_o <= sda_oe_o_Reg;
  tl_a_ready_o <= tl_a_ready_o_Reg;
  tl_d_data_o <= tl_d_data_o_Reg;
  tl_d_error_o <= tl_d_error_o_Reg;
  tl_d_opcode_o <= tl_d_opcode_o_Reg;
  tl_d_source_o <= tl_d_source_o_Reg;
  tl_d_valid_o <= tl_d_valid_o_Reg;
  fmt_fifo_pop <= fmt_pop_req;
  host_scl_oe <= host_scl_drive_low;
  host_sda_oe <= host_sda_drive_low;
  rx_fifo_push <= rx_push_valid;
  rx_fifo_wdata <= rx_push_data;
  tgt_scl_oe <= tgt_scl_drive_low;
  tgt_sda_oe <= tgt_sda_drive_low;
  alert_o <= '0';
  scl_o <= '0';
  sda_o <= '0';
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:213)
  process (tl_a_valid_i, tl_a_ready_o_Reg, tl_a_opcode_i, tl_a_address_i, tl_a_data_i, tl_a_mask_i, tl_a_source_i) is
  begin
    tl_req_valid <= tl_a_valid_i and tl_a_ready_o_Reg;
    tl_req_write <= Boolean_To_Logic((tl_a_opcode_i = "000") or (tl_a_opcode_i = "001"));
    tl_req_addr <= tl_a_address_i(2 + 29 downto 2) & "00";
    tl_req_wdata <= tl_a_data_i;
    tl_req_mask <= tl_a_mask_i;
    tl_req_source <= tl_a_source_i;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:223)
  process (tl_rsp_pending, tl_d_ready_i) is
  begin
    tl_a_ready_o_Reg <= Boolean_To_Logic(((not tl_rsp_pending) = '1') or (tl_d_ready_i = '1'));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:227)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tl_rsp_pending <= '0';
      tl_d_valid_o_Reg <= '0';
      tl_d_opcode_o_Reg <= "000";
      tl_d_data_o_Reg <= X"00000000";
      tl_d_source_o_Reg <= X"00";
      tl_d_error_o_Reg <= '0';
    elsif rising_edge(clk_i) then
      if (tl_rsp_pending = '1') and (tl_d_ready_i = '1') then
        tl_rsp_pending <= '0';
        tl_d_valid_o_Reg <= '0';
      end if;
      if tl_req_valid = '1' then
        tl_rsp_pending <= '1';
        tl_d_valid_o_Reg <= '1';
        if tl_req_write = '1' then
          tl_d_opcode_o_Reg <= "000";
        else
          tl_d_opcode_o_Reg <= "001";
        end if;
        tl_d_data_o_Reg <= tl_rsp_rdata;
        tl_d_source_o_Reg <= tl_req_source;
        tl_d_error_o_Reg <= tl_rsp_error;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:251)
  process (tl_req_valid, tl_req_write, tl_req_addr, tl_req_wdata, ctrl_reg, tgt_stretch_needed, bus_active, tgt_state, host_state, rx_fifo_empty, rx_fifo_full, tx_fifo_empty, tx_fifo_full, fmt_fifo_empty, fmt_fifo_full, rx_fifo_rdata, acq_fifo_level, tx_fifo_level, rx_fifo_level, fmt_fifo_level, ovrd_sdaval, ovrd_sclval, ovrd_txovrden, timing_thigh, timing_tlow, timing_t_r, timing_t_f, timing_tsu_sta, timing_thd_sta, timing_tsu_dat, timing_thd_dat, timing_tsu_sto, timing_t_buf, target_mask, target_address, acq_fifo_rdata, acq_fifo_empty, host_timeout_en, host_timeout_val, intr_state, intr_enable) is
  begin
    tl_rsp_rdata <= X"00000000";
    tl_rsp_error <= '0';
    fmt_fifo_push <= '0';
    fmt_fifo_wdata <= "0000000000000";
    rx_fifo_pop <= '0';
    tx_fifo_push <= '0';
    tx_fifo_wdata <= X"00";
    acq_fifo_pop <= '0';
    if tl_req_valid = '1' then
      if tl_req_write = '1' then
        case tl_req_addr is
          when X"00000000" =>
            null;
          when X"0000000c" =>
            null;
          when X"00000010" =>
            null;
          when X"00000018" =>
            null;
          when X"0000001c" =>
            null;
          when X"00000020" =>
            null;
          when X"00000024" =>
            null;
          when X"00000028" =>
            null;
          when X"0000002c" =>
            null;
          when X"00000030" =>
            null;
          when X"00000038" =>
            null;
          when X"0000003c" =>
            null;
          when X"00000040" =>
            null;
          when X"00000044" =>
            null;
          when X"00000048" =>
            null;
          when others =>
            tl_rsp_error <= '1';
        end case;
        if tl_req_addr = X"0000000c" then
          fmt_fifo_push <= '1';
          fmt_fifo_wdata <= tl_req_wdata(0 + 12 downto 0);
        end if;
        if tl_req_addr = X"00000038" then
          tx_fifo_push <= '1';
          tx_fifo_wdata <= tl_req_wdata(0 + 7 downto 0);
        end if;
      else
        case tl_req_addr is
          when X"00000000" =>
            tl_rsp_rdata <= ctrl_reg;
          when X"00000004" =>
            tl_rsp_rdata <= "0000000000000000000000" & tgt_stretch_needed & bus_active & Boolean_To_Logic((tgt_state = X"0")) & Boolean_To_Logic((host_state = X"0")) & rx_fifo_empty & rx_fifo_full & tx_fifo_empty & tx_fifo_full & fmt_fifo_empty & fmt_fifo_full;
          when X"00000008" =>
            tl_rsp_rdata <= X"000000" & rx_fifo_rdata;
            rx_fifo_pop <= not rx_fifo_empty;
          when X"0000000c" =>
            tl_rsp_rdata <= X"00000000";
            tl_rsp_error <= '1';
          when X"00000010" =>
            tl_rsp_rdata <= X"00000000";
          when X"00000014" =>
            tl_rsp_rdata <= X"0" & acq_fifo_level & tx_fifo_level & rx_fifo_level & fmt_fifo_level;
          when X"00000018" =>
            tl_rsp_rdata <= "00000000000000000000000000000" & ovrd_sdaval & ovrd_sclval & ovrd_txovrden;
          when X"0000001c" =>
            tl_rsp_rdata <= timing_thigh & timing_tlow;
          when X"00000020" =>
            tl_rsp_rdata <= timing_t_r & timing_t_f;
          when X"00000024" =>
            tl_rsp_rdata <= timing_tsu_sta & timing_thd_sta;
          when X"00000028" =>
            tl_rsp_rdata <= timing_tsu_dat & timing_thd_dat;
          when X"0000002c" =>
            tl_rsp_rdata <= timing_tsu_sto & timing_t_buf;
          when X"00000030" =>
            tl_rsp_rdata <= "000000000000000000" & target_mask & target_address;
          when X"00000034" =>
            tl_rsp_rdata <= "0000000000000000000000" & acq_fifo_rdata;
            acq_fifo_pop <= not acq_fifo_empty;
          when X"00000038" =>
            tl_rsp_rdata <= X"00000000";
            tl_rsp_error <= '1';
          when X"0000003c" =>
            tl_rsp_rdata <= "00000000000" & host_timeout_en & host_timeout_val;
          when X"00000040" =>
            tl_rsp_rdata <= X"0000" & intr_state;
          when X"00000044" =>
            tl_rsp_rdata <= X"0000" & intr_enable;
          when X"00000048" =>
            tl_rsp_rdata <= X"00000000";
          when others =>
            tl_rsp_error <= '1';
        end case;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:338)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      ctrl_reg <= X"00000000";
      ctrl_host_enable <= '0';
      ctrl_target_enable <= '0';
      ctrl_line_loopback <= '0';
    elsif rising_edge(clk_i) then
      if ((tl_req_valid = '1') and (tl_req_write = '1')) and (tl_req_addr = X"00000000") then
        ctrl_reg <= tl_req_wdata;
        ctrl_host_enable <= tl_req_wdata(0);
        ctrl_target_enable <= tl_req_wdata(1);
        ctrl_line_loopback <= tl_req_wdata(2);
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:352)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      timing_tlow <= X"0000";
      timing_thigh <= X"0000";
      timing_t_f <= X"0000";
      timing_t_r <= X"0000";
      timing_thd_sta <= X"0000";
      timing_tsu_sta <= X"0000";
      timing_thd_dat <= X"0000";
      timing_tsu_dat <= X"0000";
      timing_t_buf <= X"0000";
      timing_tsu_sto <= X"0000";
    elsif rising_edge(clk_i) then
      if (tl_req_valid = '1') and (tl_req_write = '1') then
        case tl_req_addr is
          when X"0000001c" =>
            timing_tlow <= tl_req_wdata(0 + 15 downto 0);
            timing_thigh <= tl_req_wdata(16 + 15 downto 16);
          when X"00000020" =>
            timing_t_f <= tl_req_wdata(0 + 15 downto 0);
            timing_t_r <= tl_req_wdata(16 + 15 downto 16);
          when X"00000024" =>
            timing_thd_sta <= tl_req_wdata(0 + 15 downto 0);
            timing_tsu_sta <= tl_req_wdata(16 + 15 downto 16);
          when X"00000028" =>
            timing_thd_dat <= tl_req_wdata(0 + 15 downto 0);
            timing_tsu_dat <= tl_req_wdata(16 + 15 downto 16);
          when X"0000002c" =>
            timing_t_buf <= tl_req_wdata(0 + 15 downto 0);
            timing_tsu_sto <= tl_req_wdata(16 + 15 downto 16);
          when others =>
            null;
        end case;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:391)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      target_address <= "0000000";
      target_mask <= "0000000";
    elsif rising_edge(clk_i) then
      if ((tl_req_valid = '1') and (tl_req_write = '1')) and (tl_req_addr = X"00000030") then
        target_address <= tl_req_wdata(0 + 6 downto 0);
        target_mask <= tl_req_wdata(7 + 6 downto 7);
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:401)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      ovrd_txovrden <= '0';
      ovrd_sclval <= '1';
      ovrd_sdaval <= '1';
    elsif rising_edge(clk_i) then
      if ((tl_req_valid = '1') and (tl_req_write = '1')) and (tl_req_addr = X"00000018") then
        ovrd_txovrden <= tl_req_wdata(0);
        ovrd_sclval <= tl_req_wdata(1);
        ovrd_sdaval <= tl_req_wdata(2);
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:413)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      host_timeout_val <= X"00000";
      host_timeout_en <= '0';
    elsif rising_edge(clk_i) then
      if ((tl_req_valid = '1') and (tl_req_write = '1')) and (tl_req_addr = X"0000003c") then
        host_timeout_val <= tl_req_wdata(0 + 19 downto 0);
        host_timeout_en <= tl_req_wdata(20);
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:423)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      fifo_ctrl_fmt_rst <= '0';
      fifo_ctrl_rx_rst <= '0';
      fifo_ctrl_tx_rst <= '0';
      fifo_ctrl_acq_rst <= '0';
    elsif rising_edge(clk_i) then
      if fifo_ctrl_fmt_rst = '1' then
        fifo_ctrl_fmt_rst <= '0';
      end if;
      if fifo_ctrl_rx_rst = '1' then
        fifo_ctrl_rx_rst <= '0';
      end if;
      if fifo_ctrl_tx_rst = '1' then
        fifo_ctrl_tx_rst <= '0';
      end if;
      if fifo_ctrl_acq_rst = '1' then
        fifo_ctrl_acq_rst <= '0';
      end if;
      if ((tl_req_valid = '1') and (tl_req_write = '1')) and (tl_req_addr = X"00000010") then
        fifo_ctrl_fmt_rst <= tl_req_wdata(0);
        fifo_ctrl_rx_rst <= tl_req_wdata(1);
        fifo_ctrl_tx_rst <= tl_req_wdata(2);
        fifo_ctrl_acq_rst <= tl_req_wdata(3);
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:444)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      intr_state <= X"0000";
      intr_enable <= X"0000";
    elsif rising_edge(clk_i) then
      intr_state <= intr_state or intr_hw_set;
      if (tl_req_valid = '1') and (tl_req_write = '1') then
        if tl_req_addr = X"00000040" then
          intr_state <= (intr_state or intr_hw_set) and (not tl_req_wdata(0 + 15 downto 0));
        end if;
        if tl_req_addr = X"00000044" then
          intr_enable <= tl_req_wdata(0 + 15 downto 0);
        end if;
        if tl_req_addr = X"00000048" then
          intr_state <= (intr_state or intr_hw_set) or tl_req_wdata(0 + 15 downto 0);
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:465)
  process (intr_state, intr_enable) is
  begin
    intr_o_Reg <= intr_state and intr_enable;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:469)
  process (fmt_wptr, fmt_rptr) is
  begin
    fmt_fifo_empty <= Boolean_To_Logic(fmt_wptr = fmt_rptr);
    fmt_fifo_full <= Boolean_To_Logic((fmt_wptr(6) /= fmt_rptr(6)) and (fmt_wptr(0 + 5 downto 0) = fmt_rptr(0 + 5 downto 0)));
    fmt_fifo_level <= fmt_wptr - fmt_rptr;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:476)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      fmt_wptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_fmt_rst = '1' then
        fmt_wptr <= "0000000";
      else
        if (fmt_fifo_push = '1') and ((not fmt_fifo_full) = '1') then
          fmt_fifo_mem(To_Integer(Resize(fmt_wptr(0 + 5 downto 0), 8))) <= fmt_fifo_wdata;
          fmt_wptr <= fmt_wptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:487)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      fmt_rptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_fmt_rst = '1' then
        fmt_rptr <= "0000000";
      else
        if (fmt_fifo_pop = '1') and ((not fmt_fifo_empty) = '1') then
          fmt_rptr <= fmt_rptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:497)
  process (fmt_rptr, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem, fmt_fifo_mem) is
  begin
    fmt_fifo_rdata <= fmt_fifo_mem(To_Integer(Resize(fmt_rptr(0 + 5 downto 0), 8)));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:501)
  process (rx_wptr, rx_rptr) is
  begin
    rx_fifo_empty <= Boolean_To_Logic(rx_wptr = rx_rptr);
    rx_fifo_full <= Boolean_To_Logic((rx_wptr(6) /= rx_rptr(6)) and (rx_wptr(0 + 5 downto 0) = rx_rptr(0 + 5 downto 0)));
    rx_fifo_level <= rx_wptr - rx_rptr;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:508)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      rx_wptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_rx_rst = '1' then
        rx_wptr <= "0000000";
      else
        if (rx_fifo_push = '1') and ((not rx_fifo_full) = '1') then
          rx_fifo_mem(To_Integer(Resize(rx_wptr(0 + 5 downto 0), 8))) <= rx_fifo_wdata;
          rx_wptr <= rx_wptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:519)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      rx_rptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_rx_rst = '1' then
        rx_rptr <= "0000000";
      else
        if (rx_fifo_pop = '1') and ((not rx_fifo_empty) = '1') then
          rx_rptr <= rx_rptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:529)
  process (rx_rptr, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem) is
  begin
    rx_fifo_rdata <= rx_fifo_mem(To_Integer(Resize(rx_rptr(0 + 5 downto 0), 8)));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:533)
  process (tx_wptr, tx_rptr) is
  begin
    tx_fifo_empty <= Boolean_To_Logic(tx_wptr = tx_rptr);
    tx_fifo_full <= Boolean_To_Logic((tx_wptr(6) /= tx_rptr(6)) and (tx_wptr(0 + 5 downto 0) = tx_rptr(0 + 5 downto 0)));
    tx_fifo_level <= tx_wptr - tx_rptr;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:540)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tx_wptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_tx_rst = '1' then
        tx_wptr <= "0000000";
      else
        if (tx_fifo_push = '1') and ((not tx_fifo_full) = '1') then
          tx_fifo_mem(To_Integer(Resize(tx_wptr(0 + 5 downto 0), 8))) <= tx_fifo_wdata;
          tx_wptr <= tx_wptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:551)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tx_rptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_tx_rst = '1' then
        tx_rptr <= "0000000";
      else
        if (tx_fifo_pop = '1') and ((not tx_fifo_empty) = '1') then
          tx_rptr <= tx_rptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:561)
  process (tx_rptr, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem) is
  begin
    tx_fifo_rdata <= tx_fifo_mem(To_Integer(Resize(tx_rptr(0 + 5 downto 0), 8)));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:565)
  process (acq_wptr, acq_rptr) is
  begin
    acq_fifo_empty <= Boolean_To_Logic(acq_wptr = acq_rptr);
    acq_fifo_full <= Boolean_To_Logic((acq_wptr(6) /= acq_rptr(6)) and (acq_wptr(0 + 5 downto 0) = acq_rptr(0 + 5 downto 0)));
    acq_fifo_level <= acq_wptr - acq_rptr;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:572)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      acq_wptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_acq_rst = '1' then
        acq_wptr <= "0000000";
      else
        if (acq_fifo_push = '1') and ((not acq_fifo_full) = '1') then
          acq_fifo_mem(To_Integer(Resize(acq_wptr(0 + 5 downto 0), 8))) <= acq_fifo_wdata;
          acq_wptr <= acq_wptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:583)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      acq_rptr <= "0000000";
    elsif rising_edge(clk_i) then
      if fifo_ctrl_acq_rst = '1' then
        acq_rptr <= "0000000";
      else
        if (acq_fifo_pop = '1') and ((not acq_fifo_empty) = '1') then
          acq_rptr <= acq_rptr + "0000001";
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:593)
  process (acq_rptr, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem, acq_fifo_mem) is
  begin
    acq_fifo_rdata <= acq_fifo_mem(To_Integer(Resize(acq_rptr(0 + 5 downto 0), 8)));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:597)
  process (ctrl_line_loopback, scl_oe_o_Reg, sda_oe_o_Reg, scl_i, sda_i) is
  begin
    if ctrl_line_loopback = '1' then
      scl_in <= not scl_oe_o_Reg;
      sda_in <= not sda_oe_o_Reg;
    else
      scl_in <= scl_i;
      sda_in <= sda_i;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:607)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      scl_in_q <= '1';
      sda_in_q <= '1';
      scl_in_qq <= '1';
      sda_in_qq <= '1';
    elsif rising_edge(clk_i) then
      scl_in_q <= scl_in;
      sda_in_q <= sda_in;
      scl_in_qq <= scl_in_q;
      sda_in_qq <= sda_in_q;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:628)
  process (scl_in_qq, scl_in_q, sda_in_qq, sda_in_q) is
  begin
    scl_rising <= (not scl_in_qq) and scl_in_q;
    scl_falling <= scl_in_qq and (not scl_in_q);
    sda_rising <= (not sda_in_qq) and sda_in_q;
    sda_falling <= sda_in_qq and (not sda_in_q);
    start_det <= ((scl_in_qq and scl_in_q) and sda_in_qq) and (not sda_in_q);
    stop_det <= ((scl_in_qq and scl_in_q) and (not sda_in_qq)) and sda_in_q;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:637)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      bus_active <= '0';
    elsif rising_edge(clk_i) then
      if start_det = '1' then
        bus_active <= '1';
      else
        if stop_det = '1' then
          bus_active <= '0';
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:652)
  process (ovrd_txovrden, ovrd_sclval, ovrd_sdaval, host_scl_oe, tgt_scl_oe, host_sda_oe, tgt_sda_oe) is
  begin
    if ovrd_txovrden = '1' then
      scl_oe_o_Reg <= not ovrd_sclval;
      sda_oe_o_Reg <= not ovrd_sdaval;
    else
      scl_oe_o_Reg <= host_scl_oe or tgt_scl_oe;
      sda_oe_o_Reg <= host_sda_oe or tgt_sda_oe;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:665)
  process (fmt_fifo_rdata) is
  begin
    host_cmd_byte <= fmt_fifo_rdata(0 + 7 downto 0);
    host_cmd_start <= fmt_fifo_rdata(8);
    host_cmd_stop <= fmt_fifo_rdata(9);
    host_cmd_readb <= fmt_fifo_rdata(10);
    host_cmd_rcont <= fmt_fifo_rdata(11);
    host_cmd_nakok <= fmt_fifo_rdata(12);
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:675)
  process (host_timing_cnt) is
  begin
    host_timing_done <= Boolean_To_Logic(host_timing_cnt = X"0000");
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:682)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      host_state <= X"0";
      host_timing_cnt <= X"0000";
      host_bit_idx <= X"0";
      host_shift_reg <= X"00";
      host_ack_received <= '0';
      host_read_byte_cnt <= X"00";
      host_read_shift <= X"00";
      host_read_rcont <= '0';
      host_read_stop <= '0';
      host_arb_lost <= '0';
      host_scl_drive_low <= '0';
      host_sda_drive_low <= '0';
      fmt_pop_req <= '0';
    elsif rising_edge(clk_i) then
      fmt_pop_req <= '0';
      host_arb_lost <= '0';
      if host_timing_cnt > X"0000" then
        host_timing_cnt <= host_timing_cnt - X"0001";
      end if;
      case host_state is
        when X"0" =>
          host_scl_drive_low <= '0';
          host_sda_drive_low <= '0';
          host_bit_idx <= X"0";
          if (ctrl_host_enable = '1') and ((not fmt_fifo_empty) = '1') then
            if host_cmd_start = '1' then
              host_sda_drive_low <= '0';
              host_scl_drive_low <= '0';
              host_state <= X"1";
              host_timing_cnt <= timing_tsu_sta;
              host_shift_reg <= host_cmd_byte;
            else
              if host_cmd_readb = '1' then
                host_read_byte_cnt <= host_cmd_byte;
                host_read_rcont <= host_cmd_rcont;
                host_read_stop <= host_cmd_stop;
                host_state <= X"6";
                host_bit_idx <= X"0";
                host_scl_drive_low <= '1';
                host_sda_drive_low <= '0';
                host_timing_cnt <= timing_thd_dat;
                fmt_pop_req <= '1';
              else
                host_shift_reg <= host_cmd_byte;
                host_state <= X"4";
                host_bit_idx <= X"0";
                host_scl_drive_low <= '1';
                host_sda_drive_low <= not host_cmd_byte(7);
                host_timing_cnt <= timing_thd_dat;
                fmt_pop_req <= '1';
              end if;
            end if;
          end if;
        when X"1" =>
          if host_timing_done = '1' then
            host_sda_drive_low <= '1';
            host_timing_cnt <= timing_thd_sta;
            host_state <= X"2";
            host_bit_idx <= X"0";
          end if;
        when X"2" =>
          if host_timing_done = '1' then
            if (host_bit_idx = X"0") and (host_scl_drive_low = '0') then
              host_scl_drive_low <= '1';
              host_sda_drive_low <= not host_shift_reg(7);
              host_timing_cnt <= timing_tlow;
              host_bit_idx <= X"0";
            else
              if host_scl_drive_low = '1' then
                host_scl_drive_low <= '0';
                host_timing_cnt <= timing_thigh;
              else
                if ((not host_sda_drive_low) = '1') and ((not sda_in_q) = '1') then
                  host_arb_lost <= '1';
                  host_scl_drive_low <= '0';
                  host_sda_drive_low <= '0';
                  host_state <= X"0";
                  fmt_pop_req <= '1';
                else
                  host_scl_drive_low <= '1';
                  if host_bit_idx < X"7" then
                    host_bit_idx <= host_bit_idx + X"1";
                    host_sda_drive_low <= not host_shift_reg(To_Integer((X"00000006" - Resize(host_bit_idx(0 + 2 downto 0), 32))));
                    host_timing_cnt <= timing_tlow;
                  else
                    host_sda_drive_low <= '0';
                    host_timing_cnt <= timing_tlow;
                    host_state <= X"3";
                    host_bit_idx <= X"0";
                  end if;
                end if;
              end if;
            end if;
          end if;
        when X"3" =>
          if host_timing_done = '1' then
            if host_scl_drive_low = '1' then
              host_scl_drive_low <= '0';
              host_timing_cnt <= timing_thigh;
            else
              host_ack_received <= not sda_in_q;
              host_scl_drive_low <= '1';
              host_timing_cnt <= timing_tlow;
              fmt_pop_req <= '1';
              if (sda_in_q = '1') and ((not host_cmd_nakok) = '1') then
                host_state <= X"8";
              else
                if (host_cmd_stop = '1') and ((not host_cmd_readb) = '1') then
                  host_state <= X"8";
                else
                  if host_cmd_readb = '1' then
                    host_read_byte_cnt <= host_cmd_byte;
                    host_read_rcont <= host_cmd_rcont;
                    host_read_stop <= host_cmd_stop;
                    host_state <= X"6";
                    host_bit_idx <= X"0";
                    host_sda_drive_low <= '0';
                  else
                    host_state <= X"0";
                  end if;
                end if;
              end if;
            end if;
          end if;
        when X"4" =>
          if host_timing_done = '1' then
            if host_scl_drive_low = '1' then
              host_scl_drive_low <= '0';
              host_timing_cnt <= timing_thigh;
            else
              if ((not host_sda_drive_low) = '1') and ((not sda_in_q) = '1') then
                host_arb_lost <= '1';
                host_scl_drive_low <= '0';
                host_sda_drive_low <= '0';
                host_state <= X"0";
              else
                host_scl_drive_low <= '1';
                if host_bit_idx < X"7" then
                  host_bit_idx <= host_bit_idx + X"1";
                  host_sda_drive_low <= not host_shift_reg(To_Integer((X"00000006" - Resize(host_bit_idx(0 + 2 downto 0), 32))));
                  host_timing_cnt <= timing_tlow;
                else
                  host_sda_drive_low <= '0';
                  host_timing_cnt <= timing_tlow;
                  host_state <= X"5";
                  host_bit_idx <= X"0";
                end if;
              end if;
            end if;
          end if;
        when X"5" =>
          if host_timing_done = '1' then
            if host_scl_drive_low = '1' then
              host_scl_drive_low <= '0';
              host_timing_cnt <= timing_thigh;
            else
              host_ack_received <= not sda_in_q;
              host_scl_drive_low <= '1';
              host_timing_cnt <= timing_tlow;
              if (sda_in_q = '1') and ((not host_cmd_nakok) = '1') then
                host_state <= X"8";
              else
                if (not fmt_fifo_empty) = '1' then
                  if fmt_fifo_rdata(8) = '1' then
                    host_state <= X"9";
                  else
                    if fmt_fifo_rdata(10) = '1' then
                      host_read_byte_cnt <= fmt_fifo_rdata(0 + 7 downto 0);
                      host_read_rcont <= fmt_fifo_rdata(11);
                      host_read_stop <= fmt_fifo_rdata(9);
                      host_state <= X"6";
                      host_bit_idx <= X"0";
                      host_sda_drive_low <= '0';
                      fmt_pop_req <= '1';
                    else
                      host_shift_reg <= fmt_fifo_rdata(0 + 7 downto 0);
                      host_sda_drive_low <= not fmt_fifo_rdata(7);
                      host_state <= X"4";
                      host_bit_idx <= X"0";
                      fmt_pop_req <= '1';
                    end if;
                  end if;
                else
                  host_state <= X"8";
                end if;
              end if;
            end if;
          end if;
        when X"6" =>
          if host_timing_done = '1' then
            if host_scl_drive_low = '1' then
              host_scl_drive_low <= '0';
              host_timing_cnt <= timing_thigh;
              host_sda_drive_low <= '0';
            else
              host_read_shift <= host_read_shift(0 + 6 downto 0) & sda_in_q;
              host_scl_drive_low <= '1';
              host_timing_cnt <= timing_tlow;
              if host_bit_idx < X"7" then
                host_bit_idx <= host_bit_idx + X"1";
              else
                host_state <= X"7";
                host_bit_idx <= X"0";
              end if;
            end if;
          end if;
        when X"7" =>
          if host_timing_done = '1' then
            if (host_scl_drive_low = '1') and (host_bit_idx = X"0") then
              if host_read_rcont = '1' then
                host_sda_drive_low <= '1';
              else
                host_sda_drive_low <= '0';
              end if;
              host_scl_drive_low <= '0';
              host_timing_cnt <= timing_thigh;
              host_bit_idx <= X"1";
            else
              host_scl_drive_low <= '1';
              host_sda_drive_low <= '0';
              host_timing_cnt <= timing_tlow;
              host_bit_idx <= X"0";
              if host_read_byte_cnt > X"01" then
                host_read_byte_cnt <= host_read_byte_cnt - X"01";
                host_state <= X"6";
              else
                if host_read_stop = '1' then
                  host_state <= X"8";
                else
                  if (not fmt_fifo_empty) = '1' then
                    if fmt_fifo_rdata(8) = '1' then
                      host_state <= X"9";
                    else
                      host_state <= X"0";
                    end if;
                  else
                    host_state <= X"0";
                  end if;
                end if;
              end if;
            end if;
          end if;
        when X"8" =>
          if host_timing_done = '1' then
            if host_bit_idx = X"0" then
              host_scl_drive_low <= '1';
              host_sda_drive_low <= '1';
              host_timing_cnt <= timing_tlow;
              host_bit_idx <= X"1";
            else
              if host_bit_idx = X"1" then
                host_scl_drive_low <= '0';
                host_timing_cnt <= timing_tsu_sto;
                host_bit_idx <= X"2";
              else
                host_sda_drive_low <= '0';
                host_scl_drive_low <= '0';
                host_timing_cnt <= timing_t_buf;
                host_state <= X"a";
                host_bit_idx <= X"0";
              end if;
            end if;
          end if;
        when X"9" =>
          if host_timing_done = '1' then
            if host_bit_idx = X"0" then
              host_sda_drive_low <= '0';
              host_scl_drive_low <= '1';
              host_timing_cnt <= timing_tlow;
              host_bit_idx <= X"1";
            else
              if host_bit_idx = X"1" then
                host_scl_drive_low <= '0';
                host_timing_cnt <= timing_tsu_sta;
                host_bit_idx <= X"2";
              else
                host_sda_drive_low <= '1';
                host_timing_cnt <= timing_thd_sta;
                host_shift_reg <= fmt_fifo_rdata(0 + 7 downto 0);
                fmt_pop_req <= '1';
                host_state <= X"2";
                host_bit_idx <= X"0";
              end if;
            end if;
          end if;
        when X"a" =>
          if host_timing_done = '1' then
            host_state <= X"0";
          end if;
        when others =>
          host_state <= X"0";
      end case;
      if (not ctrl_host_enable) = '1' then
        host_state <= X"0";
        host_scl_drive_low <= '0';
        host_sda_drive_low <= '0';
        host_timing_cnt <= X"0000";
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:999)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      rx_push_valid <= '0';
      rx_push_data <= X"00";
    elsif rising_edge(clk_i) then
      rx_push_valid <= '0';
      if ((host_state = X"7") and (host_timing_done = '1')) and (host_bit_idx /= X"0") then
        rx_push_valid <= '1';
        rx_push_data <= host_read_shift;
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1019)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tgt_state <= X"0";
      tgt_addr_shift <= "0000000";
      tgt_rw_bit <= '0';
      tgt_bit_idx <= X"0";
      tgt_rx_shift <= X"00";
      tgt_tx_shift <= X"00";
      tgt_addr_match <= '0';
      tgt_stretch_needed <= '0';
      tgt_scl_drive_low <= '0';
      tgt_sda_drive_low <= '0';
      acq_fifo_push <= '0';
      acq_fifo_wdata <= "0000000000";
      tx_fifo_pop <= '0';
    elsif rising_edge(clk_i) then
      acq_fifo_push <= '0';
      tx_fifo_pop <= '0';
      if (stop_det = '1') and (tgt_state /= X"0") then
        if tgt_addr_match = '1' then
          acq_fifo_push <= '1';
          acq_fifo_wdata <= "1000000000";
        end if;
        tgt_state <= X"0";
        tgt_scl_drive_low <= '0';
        tgt_sda_drive_low <= '0';
        tgt_stretch_needed <= '0';
      else
        case tgt_state is
          when X"0" =>
            tgt_scl_drive_low <= '0';
            tgt_sda_drive_low <= '0';
            tgt_bit_idx <= X"0";
            tgt_addr_match <= '0';
            tgt_stretch_needed <= '0';
            if (ctrl_target_enable = '1') and (start_det = '1') then
              tgt_state <= X"2";
              tgt_bit_idx <= X"0";
            end if;
          when X"2" =>
            if start_det = '1' then
              tgt_bit_idx <= X"0";
              tgt_state <= X"2";
            else
              if scl_rising = '1' then
                if tgt_bit_idx < X"7" then
                  tgt_addr_shift <= tgt_addr_shift(0 + 5 downto 0) & sda_in_q;
                  tgt_bit_idx <= tgt_bit_idx + X"1";
                else
                  tgt_rw_bit <= sda_in_q;
                  tgt_bit_idx <= X"0";
                  tgt_addr_match <= Boolean_To_Logic(((tgt_addr_shift xor target_address) and target_mask) = "0000000");
                end if;
              else
                if ((scl_falling = '1') and (tgt_bit_idx = X"0")) and (tgt_addr_shift /= "0000000") then
                  if tgt_addr_match = '1' then
                    tgt_state <= X"3";
                    tgt_sda_drive_low <= '1';
                    acq_fifo_push <= '1';
                    acq_fifo_wdata <= "01" & tgt_addr_shift & tgt_rw_bit;
                  else
                    tgt_state <= X"0";
                    tgt_sda_drive_low <= '0';
                  end if;
                end if;
              end if;
            end if;
          when X"3" =>
            if scl_falling = '1' then
              tgt_sda_drive_low <= '0';
              if tgt_rw_bit = '1' then
                if tx_fifo_empty = '1' then
                  tgt_state <= X"8";
                  tgt_scl_drive_low <= '1';
                  tgt_stretch_needed <= '1';
                else
                  tgt_tx_shift <= tx_fifo_rdata;
                  tx_fifo_pop <= '1';
                  tgt_state <= X"6";
                  tgt_bit_idx <= X"0";
                  tgt_sda_drive_low <= not tx_fifo_rdata(7);
                end if;
              else
                tgt_state <= X"4";
                tgt_bit_idx <= X"0";
              end if;
            end if;
          when X"4" =>
            if start_det = '1' then
              if tgt_addr_match = '1' then
                acq_fifo_push <= '1';
                acq_fifo_wdata <= "1100000000";
              end if;
              tgt_bit_idx <= X"0";
              tgt_state <= X"2";
            else
              if scl_rising = '1' then
                tgt_rx_shift <= tgt_rx_shift(0 + 6 downto 0) & sda_in_q;
                tgt_bit_idx <= tgt_bit_idx + X"1";
              else
                if (scl_falling = '1') and (tgt_bit_idx = X"8") then
                  tgt_bit_idx <= X"0";
                  if acq_fifo_full = '1' then
                    tgt_state <= X"8";
                    tgt_scl_drive_low <= '1';
                    tgt_stretch_needed <= '1';
                  else
                    acq_fifo_push <= '1';
                    acq_fifo_wdata <= "00" & tgt_rx_shift;
                    tgt_state <= X"5";
                    tgt_sda_drive_low <= '1';
                  end if;
                end if;
              end if;
            end if;
          when X"5" =>
            if start_det = '1' then
              tgt_sda_drive_low <= '0';
              if tgt_addr_match = '1' then
                acq_fifo_push <= '1';
                acq_fifo_wdata <= "1100000000";
              end if;
              tgt_bit_idx <= X"0";
              tgt_state <= X"2";
            else
              if scl_falling = '1' then
                tgt_sda_drive_low <= '0';
                tgt_state <= X"4";
                tgt_bit_idx <= X"0";
              end if;
            end if;
          when X"6" =>
            if start_det = '1' then
              tgt_sda_drive_low <= '0';
              if tgt_addr_match = '1' then
                acq_fifo_push <= '1';
                acq_fifo_wdata <= "1100000000";
              end if;
              tgt_bit_idx <= X"0";
              tgt_state <= X"2";
            else
              if scl_falling = '1' then
                if tgt_bit_idx < X"7" then
                  tgt_bit_idx <= tgt_bit_idx + X"1";
                  tgt_sda_drive_low <= not tgt_tx_shift(To_Integer((X"00000006" - Resize(tgt_bit_idx(0 + 2 downto 0), 32))));
                else
                  tgt_sda_drive_low <= '0';
                  tgt_state <= X"7";
                  tgt_bit_idx <= X"0";
                end if;
              end if;
            end if;
          when X"7" =>
            if start_det = '1' then
              if tgt_addr_match = '1' then
                acq_fifo_push <= '1';
                acq_fifo_wdata <= "1100000000";
              end if;
              tgt_bit_idx <= X"0";
              tgt_state <= X"2";
            else
              if scl_rising = '1' then
                if sda_in_q = '1' then
                  tgt_state <= X"0";
                end if;
              else
                if scl_falling = '1' then
                  if tx_fifo_empty = '1' then
                    tgt_state <= X"8";
                    tgt_scl_drive_low <= '1';
                    tgt_stretch_needed <= '1';
                  else
                    tgt_tx_shift <= tx_fifo_rdata;
                    tx_fifo_pop <= '1';
                    tgt_state <= X"6";
                    tgt_bit_idx <= X"0";
                    tgt_sda_drive_low <= not tx_fifo_rdata(7);
                  end if;
                end if;
              end if;
            end if;
          when X"8" =>
            tgt_scl_drive_low <= '1';
            if (tgt_rw_bit = '1') and ((not tx_fifo_empty) = '1') then
              tgt_scl_drive_low <= '0';
              tgt_stretch_needed <= '0';
              tgt_tx_shift <= tx_fifo_rdata;
              tx_fifo_pop <= '1';
              tgt_state <= X"6";
              tgt_bit_idx <= X"0";
              tgt_sda_drive_low <= not tx_fifo_rdata(7);
            else
              if ((not tgt_rw_bit) = '1') and ((not acq_fifo_full) = '1') then
                tgt_scl_drive_low <= '0';
                tgt_stretch_needed <= '0';
                acq_fifo_push <= '1';
                acq_fifo_wdata <= "00" & tgt_rx_shift;
                tgt_state <= X"5";
                tgt_sda_drive_low <= '1';
              end if;
            end if;
          when X"9" =>
            tgt_state <= X"0";
            tgt_scl_drive_low <= '0';
            tgt_sda_drive_low <= '0';
            tgt_stretch_needed <= '0';
          when others =>
            tgt_state <= X"0";
        end case;
      end if;
      if (not ctrl_target_enable) = '1' then
        tgt_state <= X"0";
        tgt_scl_drive_low <= '0';
        tgt_sda_drive_low <= '0';
        tgt_stretch_needed <= '0';
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1245)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      host_timeout_cnt <= X"00000";
      host_timeout_event <= '0';
    elsif rising_edge(clk_i) then
      host_timeout_event <= '0';
      if host_timeout_en = '1' then
        if (not scl_in_q) = '1' then
          if host_timeout_cnt < host_timeout_val then
            host_timeout_cnt <= host_timeout_cnt + X"00001";
          else
            host_timeout_event <= '1';
          end if;
        else
          host_timeout_cnt <= X"00000";
        end if;
      else
        host_timeout_cnt <= X"00000";
      end if;
    end if;
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1271)
  process (ctrl_host_enable, host_scl_drive_low, host_state, scl_in_q, host_sda_drive_low, sda_in_q, scl_in_qq, sda_in_qq, start_det, stop_det, bus_active) is
  begin
    scl_interference_det <= Boolean_To_Logic((((ctrl_host_enable = '1') and ((not host_scl_drive_low) = '1')) and (host_state /= X"0")) and ((not scl_in_q) = '1'));
    sda_interference_det <= Boolean_To_Logic(((((ctrl_host_enable = '1') and ((not host_sda_drive_low) = '1')) and ((host_state = X"4") or (host_state = X"2"))) and ((not sda_in_q) = '1')) and (scl_in_q = '1'));
    sda_unstable_det <= Boolean_To_Logic((((((scl_in_q = '1') and (scl_in_qq = '1')) and (sda_in_q /= sda_in_qq)) and ((not start_det) = '1')) and ((not stop_det) = '1')) and (bus_active = '1'));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1291)
  process (fmt_fifo_push, fmt_fifo_full, rx_fifo_push, rx_fifo_full, tx_fifo_push, tx_fifo_full, host_state, host_timing_done, host_scl_drive_low, sda_in_q, host_cmd_nakok, fmt_fifo_empty) is
  begin
    fmt_overflow_det <= Boolean_To_Logic((fmt_fifo_push = '1') and (fmt_fifo_full = '1'));
    rx_overflow_det <= Boolean_To_Logic((rx_fifo_push = '1') and (rx_fifo_full = '1'));
    tx_overflow_det <= Boolean_To_Logic((tx_fifo_push = '1') and (tx_fifo_full = '1'));
    nak_det <= Boolean_To_Logic((((((host_state = X"3") or (host_state = X"5")) and (host_timing_done = '1')) and ((not host_scl_drive_low) = '1')) and (sda_in_q = '1')) and ((not host_cmd_nakok) = '1'));
    trans_complete_det <= Boolean_To_Logic(((host_state /= X"0") and (fmt_fifo_empty = '1')) and ((host_state = X"a") and (host_timing_done = '1')));
  end process;
  
  -- Generated from always process in rampart_i2c (../../duts/rampart_i2c/rampart_i2c.sv:1305)
  process (fmt_fifo_level, ctrl_host_enable, rx_fifo_level, acq_fifo_level, ctrl_target_enable, rx_overflow_det, nak_det, scl_interference_det, sda_interference_det, tgt_stretch_needed, host_timeout_event, sda_unstable_det, trans_complete_det, tx_fifo_empty, tx_fifo_level, acq_fifo_full, stop_det, tgt_addr_match, host_arb_lost) is
  begin
    intr_hw_set <= X"0000";
    if (fmt_fifo_level <= "0000001") and (ctrl_host_enable = '1') then
      intr_hw_set(0) <= '1';
    end if;
    if (rx_fifo_level >= "0000001") and (ctrl_host_enable = '1') then
      intr_hw_set(1) <= '1';
    end if;
    if (acq_fifo_level >= "0000001") and (ctrl_target_enable = '1') then
      intr_hw_set(2) <= '1';
    end if;
    if rx_overflow_det = '1' then
      intr_hw_set(3) <= '1';
    end if;
    if nak_det = '1' then
      intr_hw_set(4) <= '1';
    end if;
    if scl_interference_det = '1' then
      intr_hw_set(5) <= '1';
    end if;
    if sda_interference_det = '1' then
      intr_hw_set(6) <= '1';
    end if;
    if (tgt_stretch_needed = '1') and (host_timeout_event = '1') then
      intr_hw_set(7) <= '1';
    end if;
    if sda_unstable_det = '1' then
      intr_hw_set(8) <= '1';
    end if;
    if trans_complete_det = '1' then
      intr_hw_set(9) <= '1';
    end if;
    if (tx_fifo_empty = '1') and (ctrl_target_enable = '1') then
      intr_hw_set(10) <= '1';
    end if;
    if (tx_fifo_level <= "0000001") and (ctrl_target_enable = '1') then
      intr_hw_set(11) <= '1';
    end if;
    if (acq_fifo_full = '1') and (ctrl_target_enable = '1') then
      intr_hw_set(12) <= '1';
    end if;
    if ((stop_det = '1') and (tgt_addr_match = '1')) and (ctrl_target_enable = '1') then
      intr_hw_set(13) <= '1';
    end if;
    if host_timeout_event = '1' then
      intr_hw_set(14) <= '1';
    end if;
    if host_arb_lost = '1' then
      intr_hw_set(15) <= '1';
    end if;
  end process;
end architecture;

