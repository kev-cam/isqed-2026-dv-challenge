-- This VHDL was converted from Verilog using the
-- Icarus Verilog VHDL Code Generator 13.0 (devel) (f647ae2cb)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

-- Generated from Verilog module citadel_spi (../../duts/citadel_spi/citadel_spi.sv:1)
--   ADDR_COMMAND = 16
--   ADDR_CONFIGOPTS = 8
--   ADDR_CSID = 12
--   ADDR_CTRL = 0
--   ADDR_ERROR_ENABLE = 28
--   ADDR_ERROR_STATUS = 32
--   ADDR_INTR_ENABLE = 40
--   ADDR_INTR_STATE = 36
--   ADDR_INTR_TEST = 44
--   ADDR_RXDATA = 24
--   ADDR_STATUS = 4
--   ADDR_TXDATA = 20
--   CMD_FIFO_DEPTH = 4
--   RX_FIFO_DEPTH = 16
--   TX_FIFO_DEPTH = 16
entity citadel_spi is
  port (
    alert_o : out std_logic;
    clk_i : in std_logic;
    csn_o : out unsigned(3 downto 0);
    intr_o : out unsigned(3 downto 0);
    miso_i : in std_logic;
    mosi_o : out std_logic;
    rst_ni : in std_logic;
    sclk_o : out std_logic;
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

-- Generated from Verilog module citadel_spi (../../duts/citadel_spi/citadel_spi.sv:1)
--   ADDR_COMMAND = 16
--   ADDR_CONFIGOPTS = 8
--   ADDR_CSID = 12
--   ADDR_CTRL = 0
--   ADDR_ERROR_ENABLE = 28
--   ADDR_ERROR_STATUS = 32
--   ADDR_INTR_ENABLE = 40
--   ADDR_INTR_STATE = 36
--   ADDR_INTR_TEST = 44
--   ADDR_RXDATA = 24
--   ADDR_STATUS = 4
--   ADDR_TXDATA = 20
--   CMD_FIFO_DEPTH = 4
--   RX_FIFO_DEPTH = 16
--   TX_FIFO_DEPTH = 16
architecture from_verilog of citadel_spi is
  signal csn_o_Reg : unsigned(3 downto 0);
  signal intr_o_Reg : unsigned(3 downto 0);
  signal mosi_o_Reg : std_logic;
  signal sclk_o_Reg : std_logic;
  signal tl_a_ready_o_Reg : std_logic;
  signal tl_d_data_o_Reg : unsigned(31 downto 0);
  signal tl_d_error_o_Reg : std_logic;
  signal tl_d_opcode_o_Reg : unsigned(2 downto 0);
  signal tl_d_source_o_Reg : unsigned(7 downto 0);
  signal tl_d_valid_o_Reg : std_logic;
  signal active_cmd_csaat : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:127
  signal active_cmd_direction : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:126
  signal active_cmd_len : unsigned(8 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:129
  signal active_cmd_speed : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:128
  signal active_cmd_valid : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:130
  signal bit_cnt : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:132
  signal byte_cnt : unsigned(8 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:131
  signal byte_done : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:135
  signal clk_div_active : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:121
  signal clk_div_cnt : unsigned(15 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:119
  signal clk_div_tick : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:120
  signal cmd_fifo_cnt : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:102
  signal cmd_fifo_empty : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:104
  signal cmd_fifo_full : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:103
  type cmd_fifo_mem_csaat_Type is array (3 downto 0) of std_logic;
  signal cmd_fifo_mem_csaat : cmd_fifo_mem_csaat_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:97
  type cmd_fifo_mem_direction_Type is array (3 downto 0) of unsigned(1 downto 0);
  signal cmd_fifo_mem_direction : cmd_fifo_mem_direction_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:96
  type cmd_fifo_mem_len_Type is array (3 downto 0) of unsigned(8 downto 0);
  signal cmd_fifo_mem_len : cmd_fifo_mem_len_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:99
  type cmd_fifo_mem_speed_Type is array (3 downto 0) of unsigned(1 downto 0);
  signal cmd_fifo_mem_speed : cmd_fifo_mem_speed_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:98
  signal cmd_fifo_pop : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:106
  signal cmd_fifo_push : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:105
  signal cmd_fifo_rdata_csaat : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:112
  signal cmd_fifo_rdata_direction : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:111
  signal cmd_fifo_rdata_len : unsigned(8 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:114
  signal cmd_fifo_rdata_speed : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:113
  signal cmd_fifo_rptr : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:101
  signal cmd_fifo_wdata_csaat : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:108
  signal cmd_fifo_wdata_direction : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:107
  signal cmd_fifo_wdata_len : unsigned(8 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:110
  signal cmd_fifo_wdata_speed : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:109
  signal cmd_fifo_wptr : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:100
  signal cmd_invalid_evt : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:141
  signal error_status_clr : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:144
  signal error_status_set : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:143
  signal first_bit_out : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:169
  signal fsm_next : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:117
  signal fsm_state : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:116
  signal intr_state_clr : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:146
  signal intr_state_set : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:145
  signal leading_edge : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:165
  signal need_rx : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:138
  signal need_tx : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:137
  signal output_edge : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:168
  signal pending_resp : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:159
  signal reg_clkdiv : unsigned(15 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:61
  signal reg_cpha : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:66
  signal reg_cpol : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:65
  signal reg_csid : unsigned(1 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:67
  signal reg_csn_idle : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:64
  signal reg_csn_lead : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:62
  signal reg_csn_trail : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:63
  signal reg_error_enable : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:68
  signal reg_error_status : unsigned(2 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:69
  signal reg_intr_enable : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:71
  signal reg_intr_state : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:70
  signal reg_intr_test : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:72
  signal reg_output_en : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:60
  signal reg_spien : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:59
  signal resp_data : unsigned(31 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:160
  signal resp_error : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:162
  signal resp_is_read : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:163
  signal resp_source : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:161
  signal rx_fifo_cnt : unsigned(4 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:88
  signal rx_fifo_empty : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:90
  signal rx_fifo_full : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:89
  type rx_fifo_mem_Type is array (15 downto 0) of unsigned(7 downto 0);
  signal rx_fifo_mem : rx_fifo_mem_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:85
  signal rx_fifo_pop : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:92
  signal rx_fifo_push : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:91
  signal rx_fifo_rdata : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:94
  signal rx_fifo_rptr : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:87
  signal rx_fifo_wdata : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:93
  signal rx_fifo_wptr : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:86
  signal rx_overflow_evt : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:140
  signal sample_edge : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:167
  signal sclk_int : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:122
  signal segment_done : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:136
  signal shift_rx : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:134
  signal shift_tx : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:133
  signal spi_done_evt : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:148
  signal timing_cnt : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:123
  signal timing_done : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:124
  signal tl_addr : unsigned(31 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:153
  signal tl_error : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:156
  signal tl_is_read : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:152
  signal tl_is_write : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:151
  signal tl_rdata : unsigned(31 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:155
  signal tl_req_valid : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:150
  signal tl_source : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:157
  signal tl_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:154
  signal trailing_edge : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:166
  signal tx_fifo_cnt : unsigned(4 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:77
  signal tx_fifo_empty : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:79
  signal tx_fifo_full : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:78
  type tx_fifo_mem_Type is array (15 downto 0) of unsigned(7 downto 0);
  signal tx_fifo_mem : tx_fifo_mem_Type;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:74
  signal tx_fifo_pop : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:81
  signal tx_fifo_push : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:80
  signal tx_fifo_rdata : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:83
  signal tx_fifo_rptr : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:76
  signal tx_fifo_wdata : unsigned(7 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:82
  signal tx_fifo_wptr : unsigned(3 downto 0);  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:75
  signal tx_underflow_evt : std_logic;  -- Declared at ../../duts/citadel_spi/citadel_spi.sv:139
  
  function Boolean_To_Logic(B : Boolean) return std_logic is
  begin
    if B then
      return '1';
    else
      return '0';
    end if;
  end function;
  
  function Reduce_OR(X : std_logic_vector) return std_logic is
    variable R : std_logic := '0';
  begin
    for I in X'Range loop
      R := X(I) or R;
    end loop;
    return R;
  end function;
begin
  csn_o <= csn_o_Reg;
  intr_o <= intr_o_Reg;
  mosi_o <= mosi_o_Reg;
  sclk_o <= sclk_o_Reg;
  tl_a_ready_o <= tl_a_ready_o_Reg;
  tl_d_data_o <= tl_d_data_o_Reg;
  tl_d_error_o <= tl_d_error_o_Reg;
  tl_d_opcode_o <= tl_d_opcode_o_Reg;
  tl_d_source_o <= tl_d_source_o_Reg;
  tl_d_valid_o <= tl_d_valid_o_Reg;
  alert_o <= '0';
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:171)
  process is
  begin
    tl_req_valid <= tl_a_valid_i and tl_a_ready_o_Reg;
    wait for 0 ns;  -- Read target of blocking assignment (../../duts/citadel_spi/citadel_spi.sv:173)
    tl_is_write <= Boolean_To_Logic((tl_req_valid = '1') and ((tl_a_opcode_i = "000") or (tl_a_opcode_i = "001")));
    wait for 0 ns;  -- Read target of blocking assignment (../../duts/citadel_spi/citadel_spi.sv:174)
    tl_is_read <= Boolean_To_Logic((tl_req_valid = '1') and (tl_a_opcode_i = "100"));
    tl_addr <= tl_a_address_i(2 + 29 downto 2) & "00";
    tl_wdata <= tl_a_data_i;
    tl_source <= tl_a_source_i;
    wait on tl_a_valid_i, tl_a_ready_o_Reg, tl_a_opcode_i, tl_a_address_i, tl_a_data_i, tl_a_source_i;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:180)
  process (pending_resp, tl_d_ready_i) is
  begin
    tl_a_ready_o_Reg <= (not pending_resp) or tl_d_ready_i;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:184)
  process (tl_addr, reg_output_en, reg_spien, cmd_fifo_empty, cmd_fifo_full, rx_fifo_cnt, rx_fifo_empty, rx_fifo_full, tx_fifo_cnt, tx_fifo_empty, tx_fifo_full, fsm_state, reg_cpha, reg_cpol, reg_csn_idle, reg_csn_trail, reg_csn_lead, reg_clkdiv, reg_csid, rx_fifo_rdata, reg_error_enable, reg_error_status, reg_intr_state, reg_intr_enable, reg_intr_test) is
  begin
    tl_rdata <= X"00000000";
    tl_error <= '0';
    case tl_addr is
      when X"00000000" =>
        tl_rdata <= "000000000000000000000000000000" & reg_output_en & reg_spien;
      when X"00000004" =>
        tl_rdata <= X"0000" & cmd_fifo_empty & cmd_fifo_full & rx_fifo_cnt(0 + 3 downto 0) & rx_fifo_empty & rx_fifo_full & tx_fifo_cnt(0 + 3 downto 0) & tx_fifo_empty & tx_fifo_full & Boolean_To_Logic((fsm_state /= "000")) & Boolean_To_Logic((fsm_state = "000"));
      when X"00000008" =>
        tl_rdata <= "00" & reg_cpha & reg_cpol & reg_csn_idle & reg_csn_trail & reg_csn_lead & reg_clkdiv;
      when X"0000000c" =>
        tl_rdata <= "000000000000000000000000000000" & reg_csid;
      when X"00000010" =>
        tl_rdata <= X"00000000";
      when X"00000014" =>
        tl_rdata <= X"00000000";
      when X"00000018" =>
        tl_rdata <= X"000000" & rx_fifo_rdata;
      when X"0000001c" =>
        tl_rdata <= "00000000000000000000000000000" & reg_error_enable;
      when X"00000020" =>
        tl_rdata <= "00000000000000000000000000000" & reg_error_status;
      when X"00000024" =>
        tl_rdata <= X"0000000" & reg_intr_state;
      when X"00000028" =>
        tl_rdata <= X"0000000" & reg_intr_enable;
      when X"0000002c" =>
        tl_rdata <= X"0000000" & reg_intr_test;
      when others =>
        tl_rdata <= X"00000000";
    end case;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:236)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      pending_resp <= '0';
      resp_data <= X"00000000";
      resp_source <= X"00";
      resp_error <= '0';
      resp_is_read <= '0';
    elsif rising_edge(clk_i) then
      if (pending_resp and tl_d_ready_i) = '1' then
        pending_resp <= '0';
      end if;
      if tl_req_valid = '1' then
        pending_resp <= '1';
        resp_data <= tl_rdata;
        resp_source <= tl_source;
        resp_error <= tl_error;
        resp_is_read <= tl_is_read;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:257)
  process (pending_resp, resp_data, resp_source, resp_error, resp_is_read) is
  begin
    tl_d_valid_o_Reg <= pending_resp;
    tl_d_data_o_Reg <= resp_data;
    tl_d_source_o_Reg <= resp_source;
    tl_d_error_o_Reg <= resp_error;
    if resp_is_read = '1' then
      tl_d_opcode_o_Reg <= "001";
    else
      tl_d_opcode_o_Reg <= "000";
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:265)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_spien <= '0';
      reg_output_en <= '0';
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000000") then
        reg_spien <= tl_wdata(0);
        reg_output_en <= tl_wdata(1);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:275)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_clkdiv <= X"0000";
      reg_csn_lead <= X"0";
      reg_csn_trail <= X"0";
      reg_csn_idle <= X"0";
      reg_cpol <= '0';
      reg_cpha <= '0';
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000008") then
        reg_clkdiv <= tl_wdata(0 + 15 downto 0);
        reg_csn_lead <= tl_wdata(16 + 3 downto 16);
        reg_csn_trail <= tl_wdata(20 + 3 downto 20);
        reg_csn_idle <= tl_wdata(24 + 3 downto 24);
        reg_cpol <= tl_wdata(28);
        reg_cpha <= tl_wdata(29);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:293)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_csid <= "00";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"0000000c") then
        reg_csid <= tl_wdata(0 + 1 downto 0);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:301)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_error_enable <= "000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"0000001c") then
        reg_error_enable <= tl_wdata(0 + 2 downto 0);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:309)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_enable <= X"0";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000028") then
        reg_intr_enable <= tl_wdata(0 + 3 downto 0);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:317)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_test <= X"0";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"0000002c") then
        reg_intr_test <= tl_wdata(0 + 3 downto 0);
      else
        reg_intr_test <= X"0";
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:329)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tx_fifo_wptr <= X"0";
      tx_fifo_rptr <= X"0";
      tx_fifo_cnt <= "00000";
    elsif rising_edge(clk_i) then
      if (tx_fifo_push = '1') and (tx_fifo_pop = '1') then
        tx_fifo_wptr <= tx_fifo_wptr + X"1";
        tx_fifo_rptr <= tx_fifo_rptr + X"1";
      else
        if (tx_fifo_push = '1') and ((not tx_fifo_full) = '1') then
          tx_fifo_wptr <= tx_fifo_wptr + X"1";
          tx_fifo_cnt <= tx_fifo_cnt + "00001";
        else
          if (tx_fifo_pop = '1') and ((not tx_fifo_empty) = '1') then
            tx_fifo_rptr <= tx_fifo_rptr + X"1";
            tx_fifo_cnt <= tx_fifo_cnt - "00001";
          end if;
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:348)
  process (clk_i) is
  begin
    if rising_edge(clk_i) then
      if (tx_fifo_push = '1') and ((not tx_fifo_full) = '1') then
        tx_fifo_mem(To_Integer(Resize(tx_fifo_wptr, 6))) <= tx_fifo_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:354)
  process (tx_fifo_rptr, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_mem, tx_fifo_cnt) is
  begin
    tx_fifo_rdata <= tx_fifo_mem(To_Integer(Resize(tx_fifo_rptr, 6)));
    tx_fifo_full <= Boolean_To_Logic(tx_fifo_cnt = "10000");
    tx_fifo_empty <= Boolean_To_Logic(tx_fifo_cnt = "00000");
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:360)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      rx_fifo_wptr <= X"0";
      rx_fifo_rptr <= X"0";
      rx_fifo_cnt <= "00000";
    elsif rising_edge(clk_i) then
      if (rx_fifo_push = '1') and (rx_fifo_pop = '1') then
        rx_fifo_wptr <= rx_fifo_wptr + X"1";
        rx_fifo_rptr <= rx_fifo_rptr + X"1";
      else
        if (rx_fifo_push = '1') and ((not rx_fifo_full) = '1') then
          rx_fifo_wptr <= rx_fifo_wptr + X"1";
          rx_fifo_cnt <= rx_fifo_cnt + "00001";
        else
          if (rx_fifo_pop = '1') and ((not rx_fifo_empty) = '1') then
            rx_fifo_rptr <= rx_fifo_rptr + X"1";
            rx_fifo_cnt <= rx_fifo_cnt - "00001";
          end if;
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:379)
  process (clk_i) is
  begin
    if rising_edge(clk_i) then
      if (rx_fifo_push = '1') and ((not rx_fifo_full) = '1') then
        rx_fifo_mem(To_Integer(Resize(rx_fifo_wptr, 6))) <= rx_fifo_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:385)
  process (rx_fifo_rptr, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_mem, rx_fifo_cnt) is
  begin
    rx_fifo_rdata <= rx_fifo_mem(To_Integer(Resize(rx_fifo_rptr, 6)));
    rx_fifo_full <= Boolean_To_Logic(rx_fifo_cnt = "10000");
    rx_fifo_empty <= Boolean_To_Logic(rx_fifo_cnt = "00000");
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:391)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      cmd_fifo_wptr <= "00";
      cmd_fifo_rptr <= "00";
      cmd_fifo_cnt <= "000";
    elsif rising_edge(clk_i) then
      if (cmd_fifo_push = '1') and (cmd_fifo_pop = '1') then
        cmd_fifo_wptr <= cmd_fifo_wptr + "01";
        cmd_fifo_rptr <= cmd_fifo_rptr + "01";
      else
        if (cmd_fifo_push = '1') and ((not cmd_fifo_full) = '1') then
          cmd_fifo_wptr <= cmd_fifo_wptr + "01";
          cmd_fifo_cnt <= cmd_fifo_cnt + "001";
        else
          if (cmd_fifo_pop = '1') and ((not cmd_fifo_empty) = '1') then
            cmd_fifo_rptr <= cmd_fifo_rptr + "01";
            cmd_fifo_cnt <= cmd_fifo_cnt - "001";
          end if;
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:410)
  process (clk_i) is
  begin
    if rising_edge(clk_i) then
      if (cmd_fifo_push = '1') and ((not cmd_fifo_full) = '1') then
        cmd_fifo_mem_direction(To_Integer(Resize(cmd_fifo_wptr, 4))) <= cmd_fifo_wdata_direction;
        cmd_fifo_mem_csaat(To_Integer(Resize(cmd_fifo_wptr, 4))) <= cmd_fifo_wdata_csaat;
        cmd_fifo_mem_speed(To_Integer(Resize(cmd_fifo_wptr, 4))) <= cmd_fifo_wdata_speed;
        cmd_fifo_mem_len(To_Integer(Resize(cmd_fifo_wptr, 4))) <= cmd_fifo_wdata_len;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:419)
  process (cmd_fifo_rptr, cmd_fifo_mem_direction, cmd_fifo_mem_direction, cmd_fifo_mem_direction, cmd_fifo_mem_direction, cmd_fifo_mem_csaat, cmd_fifo_mem_csaat, cmd_fifo_mem_csaat, cmd_fifo_mem_csaat, cmd_fifo_mem_speed, cmd_fifo_mem_speed, cmd_fifo_mem_speed, cmd_fifo_mem_speed, cmd_fifo_mem_len, cmd_fifo_mem_len, cmd_fifo_mem_len, cmd_fifo_mem_len, cmd_fifo_cnt) is
  begin
    cmd_fifo_rdata_direction <= cmd_fifo_mem_direction(To_Integer(Resize(cmd_fifo_rptr, 4)));
    cmd_fifo_rdata_csaat <= cmd_fifo_mem_csaat(To_Integer(Resize(cmd_fifo_rptr, 4)));
    cmd_fifo_rdata_speed <= cmd_fifo_mem_speed(To_Integer(Resize(cmd_fifo_rptr, 4)));
    cmd_fifo_rdata_len <= cmd_fifo_mem_len(To_Integer(Resize(cmd_fifo_rptr, 4)));
    cmd_fifo_full <= Boolean_To_Logic(cmd_fifo_cnt = "100");
    cmd_fifo_empty <= Boolean_To_Logic(cmd_fifo_cnt = "000");
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:428)
  process (tl_is_write, tl_addr, tl_wdata) is
  begin
    tx_fifo_push <= '0';
    tx_fifo_wdata <= X"00";
    if (tl_is_write = '1') and (tl_addr = X"00000014") then
      tx_fifo_push <= '1';
      tx_fifo_wdata <= tl_wdata(0 + 7 downto 0);
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:437)
  process (tl_is_read, tl_addr) is
  begin
    rx_fifo_pop <= '0';
    if (tl_is_read = '1') and (tl_addr = X"00000018") then
      rx_fifo_pop <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:444)
  process (tl_is_write, tl_addr, cmd_fifo_full, tl_wdata) is
  begin
    cmd_fifo_push <= '0';
    cmd_fifo_wdata_direction <= "00";
    cmd_fifo_wdata_csaat <= '0';
    cmd_fifo_wdata_speed <= "00";
    cmd_fifo_wdata_len <= "000000000";
    cmd_invalid_evt <= '0';
    if (tl_is_write = '1') and (tl_addr = X"00000010") then
      if cmd_fifo_full = '1' then
        cmd_invalid_evt <= '1';
      else
        cmd_fifo_push <= '1';
        cmd_fifo_wdata_len <= tl_wdata(0 + 8 downto 0);
        cmd_fifo_wdata_speed <= tl_wdata(9 + 1 downto 9);
        cmd_fifo_wdata_csaat <= tl_wdata(11);
        cmd_fifo_wdata_direction <= tl_wdata(12 + 1 downto 12);
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:464)
  process (fsm_state) is
  begin
    clk_div_active <= Boolean_To_Logic(fsm_state /= "000");
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:468)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      clk_div_cnt <= X"0000";
    elsif rising_edge(clk_i) then
      if clk_div_active = '1' then
        if clk_div_cnt = reg_clkdiv then
          clk_div_cnt <= X"0000";
        else
          clk_div_cnt <= clk_div_cnt + X"0001";
        end if;
      else
        clk_div_cnt <= X"0000";
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:484)
  process (clk_div_active, clk_div_cnt, reg_clkdiv) is
  begin
    clk_div_tick <= Boolean_To_Logic((clk_div_active = '1') and (clk_div_cnt = reg_clkdiv));
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:488)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      sclk_int <= '0';
    elsif rising_edge(clk_i) then
      if fsm_state /= "010" then
        sclk_int <= reg_cpol;
      else
        if clk_div_tick = '1' then
          sclk_int <= not sclk_int;
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:500)
  process (reg_cpol, clk_div_tick, sclk_int) is
  begin
    if reg_cpol = '1' then
      leading_edge <= Boolean_To_Logic((clk_div_tick = '1') and (sclk_int = '1'));
      trailing_edge <= Boolean_To_Logic((clk_div_tick = '1') and ((not sclk_int) = '1'));
    else
      leading_edge <= Boolean_To_Logic((clk_div_tick = '1') and ((not sclk_int) = '1'));
      trailing_edge <= Boolean_To_Logic((clk_div_tick = '1') and (sclk_int = '1'));
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:510)
  process (reg_cpha, trailing_edge, leading_edge) is
  begin
    if reg_cpha = '1' then
      sample_edge <= trailing_edge;
      output_edge <= leading_edge;
    else
      sample_edge <= leading_edge;
      output_edge <= trailing_edge;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:520)
  process (active_cmd_valid, active_cmd_direction) is
  begin
    need_tx <= Boolean_To_Logic((active_cmd_valid = '1') and ((active_cmd_direction = "00") or (active_cmd_direction = "10")));
    need_rx <= Boolean_To_Logic((active_cmd_valid = '1') and ((active_cmd_direction = "01") or (active_cmd_direction = "10")));
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:527)
  process is
  begin
    byte_done <= Boolean_To_Logic((bit_cnt = "111") and (sample_edge = '1'));
    wait for 0 ns;  -- Read target of blocking assignment (../../duts/citadel_spi/citadel_spi.sv:529)
    segment_done <= Boolean_To_Logic((byte_done = '1') and (byte_cnt = active_cmd_len));
    wait on bit_cnt, sample_edge, byte_cnt, active_cmd_len;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:532)
  process (fsm_state, need_tx, bit_cnt, first_bit_out, tx_fifo_empty, output_edge) is
  begin
    tx_underflow_evt <= '0';
    if (((((fsm_state = "010") and (need_tx = '1')) and (bit_cnt = "000")) and ((not first_bit_out) = '1')) and (tx_fifo_empty = '1')) and (output_edge = '1') then
      tx_underflow_evt <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:540)
  process (fsm_state, byte_done, need_rx, rx_fifo_full) is
  begin
    rx_overflow_evt <= '0';
    if (((fsm_state = "010") and (byte_done = '1')) and (need_rx = '1')) and (rx_fifo_full = '1') then
      rx_overflow_evt <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:547)
  process (fsm_state, need_tx, byte_done, tx_fifo_empty, timing_done) is
  begin
    tx_fifo_pop <= '0';
    if (((fsm_state = "010") and (need_tx = '1')) and (byte_done = '1')) and ((not tx_fifo_empty) = '1') then
      tx_fifo_pop <= '1';
    end if;
    if (((fsm_state = "001") and (timing_done = '1')) and (need_tx = '1')) and ((not tx_fifo_empty) = '1') then
      tx_fifo_pop <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:557)
  process (shift_rx, fsm_state, byte_done, need_rx, rx_fifo_full) is
  begin
    rx_fifo_push <= '0';
    rx_fifo_wdata <= shift_rx;
    if (((fsm_state = "010") and (byte_done = '1')) and (need_rx = '1')) and ((not rx_fifo_full) = '1') then
      rx_fifo_push <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:565)
  process (fsm_state, reg_spien, cmd_fifo_empty, timing_done, segment_done, active_cmd_csaat) is
  begin
    cmd_fifo_pop <= '0';
    spi_done_evt <= '0';
    case fsm_state is
      when "000" =>
        if (reg_spien = '1') and ((not cmd_fifo_empty) = '1') then
          cmd_fifo_pop <= '1';
        end if;
      when "011" =>
        if timing_done = '1' then
          spi_done_evt <= '1';
        end if;
      when "100" =>
        if (timing_done = '1') and ((not cmd_fifo_empty) = '1') then
          cmd_fifo_pop <= '1';
        end if;
      when others =>
        null;
    end case;
    if (((fsm_state = "010") and (segment_done = '1')) and (active_cmd_csaat = '1')) and ((not cmd_fifo_empty) = '1') then
      cmd_fifo_pop <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:593)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      active_cmd_direction <= "00";
      active_cmd_csaat <= '0';
      active_cmd_speed <= "00";
      active_cmd_len <= "000000000";
      active_cmd_valid <= '0';
    elsif rising_edge(clk_i) then
      if (cmd_fifo_pop = '1') and ((not cmd_fifo_empty) = '1') then
        active_cmd_direction <= cmd_fifo_rdata_direction;
        active_cmd_csaat <= cmd_fifo_rdata_csaat;
        active_cmd_speed <= cmd_fifo_rdata_speed;
        active_cmd_len <= cmd_fifo_rdata_len;
        active_cmd_valid <= '1';
      end if;
      if (fsm_state = "011") and (timing_done = '1') then
        active_cmd_valid <= '0';
      end if;
      if ((fsm_state = "100") and (timing_done = '1')) and (cmd_fifo_empty = '1') then
        active_cmd_valid <= '0';
      end if;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:617)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      fsm_state <= "000";
    elsif rising_edge(clk_i) then
      fsm_state <= fsm_next;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:625)
  process (fsm_state, reg_spien, cmd_fifo_empty, timing_done, segment_done, active_cmd_csaat) is
  begin
    fsm_next <= fsm_state;
    case fsm_state is
      when "000" =>
        if (reg_spien = '1') and ((not cmd_fifo_empty) = '1') then
          fsm_next <= "001";
        end if;
      when "001" =>
        if timing_done = '1' then
          fsm_next <= "010";
        end if;
      when "010" =>
        if segment_done = '1' then
          if active_cmd_csaat = '1' then
            if (not cmd_fifo_empty) = '1' then
              fsm_next <= "010";
            end if;
          else
            fsm_next <= "011";
          end if;
        end if;
      when "011" =>
        if timing_done = '1' then
          fsm_next <= "100";
        end if;
      when "100" =>
        if timing_done = '1' then
          if (not cmd_fifo_empty) = '1' then
            fsm_next <= "001";
          else
            fsm_next <= "000";
          end if;
        end if;
      when others =>
        fsm_next <= "000";
    end case;
    if ((not reg_spien) = '1') and (fsm_state /= "000") then
      fsm_next <= "000";
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:679)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      timing_cnt <= X"0";
    elsif rising_edge(clk_i) then
      case fsm_state is
        when "000" =>
          timing_cnt <= X"0";
        when "001" =>
          if (clk_div_tick = '1') or (reg_csn_lead = X"0") then
            if timing_cnt < reg_csn_lead then
              timing_cnt <= timing_cnt + X"1";
            end if;
          end if;
        when "011" =>
          if (clk_div_tick = '1') or (reg_csn_trail = X"0") then
            if timing_cnt < reg_csn_trail then
              timing_cnt <= timing_cnt + X"1";
            end if;
          end if;
        when "100" =>
          if (clk_div_tick = '1') or (reg_csn_idle = X"0") then
            if timing_cnt < reg_csn_idle then
              timing_cnt <= timing_cnt + X"1";
            end if;
          end if;
        when "010" =>
          if segment_done = '1' then
            timing_cnt <= X"0";
          end if;
        when others =>
          timing_cnt <= X"0";
      end case;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:720)
  process (fsm_state, reg_csn_lead, timing_cnt, reg_csn_trail, reg_csn_idle) is
  begin
    timing_done <= '0';
    case fsm_state is
      when "001" =>
        if reg_csn_lead = X"0" then
          timing_done <= '1';
        else
          timing_done <= Boolean_To_Logic(timing_cnt = reg_csn_lead);
        end if;
      when "011" =>
        if reg_csn_trail = X"0" then
          timing_done <= '1';
        else
          timing_done <= Boolean_To_Logic(timing_cnt = reg_csn_trail);
        end if;
      when "100" =>
        if reg_csn_idle = X"0" then
          timing_done <= '1';
        else
          timing_done <= Boolean_To_Logic(timing_cnt = reg_csn_idle);
        end if;
      when others =>
        timing_done <= '0';
    end case;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:748)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      bit_cnt <= "000";
      byte_cnt <= "000000000";
      shift_tx <= X"00";
      shift_rx <= X"00";
      first_bit_out <= '0';
    elsif rising_edge(clk_i) then
      case fsm_state is
        when "001" =>
          if timing_done = '1' then
            bit_cnt <= "000";
            byte_cnt <= "000000000";
            first_bit_out <= '0';
            if (need_tx = '1') and ((not tx_fifo_empty) = '1') then
              shift_tx <= tx_fifo_rdata;
            else
              shift_tx <= X"00";
            end if;
            shift_rx <= X"00";
          end if;
        when "010" =>
          if ((segment_done = '1') and (active_cmd_csaat = '1')) and ((not cmd_fifo_empty) = '1') then
            bit_cnt <= "000";
            byte_cnt <= "000000000";
            first_bit_out <= '0';
            if ((cmd_fifo_rdata_direction = "00") or (cmd_fifo_rdata_direction = "10")) and ((not tx_fifo_empty) = '1') then
              shift_tx <= tx_fifo_rdata;
            else
              shift_tx <= X"00";
            end if;
            shift_rx <= X"00";
          else
            if (output_edge = '1') and ((not first_bit_out) = '1') then
              first_bit_out <= '1';
            end if;
            if sample_edge = '1' then
              shift_rx <= shift_rx(0 + 6 downto 0) & miso_i;
              if bit_cnt = "111" then
                bit_cnt <= "000";
                if byte_cnt < active_cmd_len then
                  byte_cnt <= byte_cnt + "000000001";
                  if (need_tx = '1') and ((not tx_fifo_empty) = '1') then
                    shift_tx <= tx_fifo_rdata;
                  end if;
                end if;
              else
                bit_cnt <= bit_cnt + "001";
              end if;
            end if;
            if (output_edge = '1') and (need_tx = '1') then
              shift_tx <= shift_tx(0 + 6 downto 0) & '0';
            end if;
          end if;
        when "000" =>
          bit_cnt <= "000";
          byte_cnt <= "000000000";
          shift_tx <= X"00";
          shift_rx <= X"00";
          first_bit_out <= '0';
        when others =>
          null;
      end case;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:822)
  process (reg_output_en, fsm_state, need_tx, shift_tx) is
  begin
    if reg_output_en = '1' then
      if (fsm_state = "010") and (need_tx = '1') then
        mosi_o_Reg <= shift_tx(7);
      else
        mosi_o_Reg <= '0';
      end if;
    else
      mosi_o_Reg <= '0';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:830)
  process (reg_output_en, sclk_int, reg_cpol) is
  begin
    if reg_output_en = '1' then
      sclk_o_Reg <= sclk_int;
    else
      sclk_o_Reg <= reg_cpol;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:838)
  process (reg_output_en, fsm_state, reg_csid) is
  begin
    csn_o_Reg <= X"f";
    if reg_output_en = '1' then
      case fsm_state is
        when "001" =>
          csn_o_Reg(To_Integer(reg_csid)) <= '0';
        when "010" =>
          csn_o_Reg(To_Integer(reg_csid)) <= '0';
        when "011" =>
          csn_o_Reg(To_Integer(reg_csid)) <= '0';
        when others =>
          null;
      end case;
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:850)
  process (tx_underflow_evt, reg_error_enable, rx_overflow_evt, cmd_invalid_evt) is
  begin
    error_status_set <= "000";
    if (tx_underflow_evt = '1') and (reg_error_enable(0) = '1') then
      error_status_set(0) <= '1';
    end if;
    if (rx_overflow_evt = '1') and (reg_error_enable(1) = '1') then
      error_status_set(1) <= '1';
    end if;
    if (cmd_invalid_evt = '1') and (reg_error_enable(2) = '1') then
      error_status_set(2) <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:863)
  process (tl_is_write, tl_addr, tl_wdata) is
  begin
    error_status_clr <= "000";
    if (tl_is_write = '1') and (tl_addr = X"00000020") then
      error_status_clr <= tl_wdata(0 + 2 downto 0);
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:870)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_error_status <= "000";
    elsif rising_edge(clk_i) then
      reg_error_status <= (reg_error_status or error_status_set) and (not error_status_clr);
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:878)
  process (reg_intr_test, spi_done_evt, rx_fifo_empty, rx_fifo_cnt, tx_fifo_cnt, reg_error_status) is
  begin
    intr_state_set <= reg_intr_test;
    if spi_done_evt = '1' then
      intr_state_set(0) <= '1';
    end if;
    if ((not rx_fifo_empty) = '1') and (rx_fifo_cnt >= "00100") then
      intr_state_set(1) <= '1';
    end if;
    if tx_fifo_cnt <= "00100" then
      intr_state_set(2) <= '1';
    end if;
    if Reduce_OR(std_logic_vector(reg_error_status)) = '1' then
      intr_state_set(3) <= '1';
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:894)
  process (tl_is_write, tl_addr, tl_wdata) is
  begin
    intr_state_clr <= X"0";
    if (tl_is_write = '1') and (tl_addr = X"00000024") then
      intr_state_clr <= tl_wdata(0 + 3 downto 0);
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:901)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_state <= X"0";
    elsif rising_edge(clk_i) then
      reg_intr_state <= (reg_intr_state or intr_state_set) and (not intr_state_clr);
    end if;
  end process;
  
  -- Generated from always process in citadel_spi (../../duts/citadel_spi/citadel_spi.sv:909)
  process (reg_intr_state, reg_intr_enable) is
  begin
    intr_o_Reg <= reg_intr_state and reg_intr_enable;
  end process;
end architecture;

