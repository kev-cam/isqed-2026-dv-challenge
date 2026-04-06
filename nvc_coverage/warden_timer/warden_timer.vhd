-- This VHDL was converted from Verilog using the
-- Icarus Verilog VHDL Code Generator 13.0 (devel) (f647ae2cb)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

-- Generated from Verilog module warden_timer (../../duts/warden_timer/warden_timer.sv:3)
--   ADDR_INTR_ENABLE = 52
--   ADDR_INTR_STATE = 48
--   ADDR_INTR_TEST = 56
--   ADDR_MAX = 56
--   ADDR_MTIMECMP0_HIGH = 12
--   ADDR_MTIMECMP0_LOW = 8
--   ADDR_MTIMECMP1_HIGH = 20
--   ADDR_MTIMECMP1_LOW = 16
--   ADDR_MTIME_HIGH = 4
--   ADDR_MTIME_LOW = 0
--   ADDR_PRESCALER = 24
--   ADDR_WATCHDOG_BARK_THRESH = 32
--   ADDR_WATCHDOG_BITE_THRESH = 36
--   ADDR_WATCHDOG_COUNT = 44
--   ADDR_WATCHDOG_CTRL = 28
--   ADDR_WATCHDOG_PET = 40
entity warden_timer is
  port (
    alert_o : out std_logic;
    clk_i : in std_logic;
    intr_o : out unsigned(2 downto 0);
    rst_ni : in std_logic;
    tl_a_address_i : in unsigned(31 downto 0);
    tl_a_data_i : in unsigned(31 downto 0);
    tl_a_mask_i : in unsigned(3 downto 0);
    tl_a_opcode_i : in unsigned(2 downto 0);
    tl_a_ready_o : buffer std_logic;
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

-- Generated from Verilog module warden_timer (../../duts/warden_timer/warden_timer.sv:3)
--   ADDR_INTR_ENABLE = 52
--   ADDR_INTR_STATE = 48
--   ADDR_INTR_TEST = 56
--   ADDR_MAX = 56
--   ADDR_MTIMECMP0_HIGH = 12
--   ADDR_MTIMECMP0_LOW = 8
--   ADDR_MTIMECMP1_HIGH = 20
--   ADDR_MTIMECMP1_LOW = 16
--   ADDR_MTIME_HIGH = 4
--   ADDR_MTIME_LOW = 0
--   ADDR_PRESCALER = 24
--   ADDR_WATCHDOG_BARK_THRESH = 32
--   ADDR_WATCHDOG_BITE_THRESH = 36
--   ADDR_WATCHDOG_COUNT = 44
--   ADDR_WATCHDOG_CTRL = 28
--   ADDR_WATCHDOG_PET = 40
architecture from_verilog of warden_timer is
  signal tmp_ivl_100 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:128
  signal tmp_ivl_104 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:129
  signal tmp_ivl_106 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:129
  signal tmp_ivl_108 : unsigned(31 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:130
  signal tmp_ivl_110 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:130
  signal tmp_ivl_119 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:134
  signal tmp_ivl_121 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:134
  signal tmp_ivl_122 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:134
  signal tmp_ivl_127 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:135
  signal tmp_ivl_129 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:135
  signal tmp_ivl_13 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:107
  signal tmp_ivl_130 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:135
  signal tmp_ivl_135 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:136
  signal tmp_ivl_137 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:136
  signal tmp_ivl_138 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:136
  signal tmp_ivl_142 : unsigned(31 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:37
  signal tmp_ivl_144 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:168
  signal tmp_ivl_15 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:107
  signal tmp_ivl_16 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:107
  signal tmp_ivl_18 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:107
  signal tmp_ivl_23 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:108
  signal tmp_ivl_25 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:108
  signal tmp_ivl_26 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:108
  signal tmp_ivl_28 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:108
  signal tmp_ivl_3 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:106
  signal tmp_ivl_33 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:109
  signal tmp_ivl_35 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:109
  signal tmp_ivl_36 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:109
  signal tmp_ivl_38 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:109
  signal tmp_ivl_40 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:111
  signal tmp_ivl_46 : unsigned(2 downto 0);  -- Temporary created at ../../duts/common/dv_common_pkg.sv:3
  signal tmp_ivl_48 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:114
  signal tmp_ivl_5 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:106
  signal tmp_ivl_50 : unsigned(2 downto 0);  -- Temporary created at ../../duts/common/dv_common_pkg.sv:4
  signal tmp_ivl_52 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:115
  signal tmp_ivl_54 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:114
  signal tmp_ivl_58 : unsigned(2 downto 0);  -- Temporary created at ../../duts/common/dv_common_pkg.sv:5
  signal tmp_ivl_6 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:106
  signal tmp_ivl_60 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:116
  signal tmp_ivl_65 : unsigned(29 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:117
  signal tmp_ivl_66 : unsigned(1 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:117
  signal tmp_ivl_78 : unsigned(31 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:43
  signal tmp_ivl_8 : unsigned(7 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:106
  signal tmp_ivl_80 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:123
  signal tmp_ivl_83 : unsigned(1 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:123
  signal tmp_ivl_84 : unsigned(1 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:123
  signal tmp_ivl_86 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:123
  signal tmp_ivl_94 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:127
  signal tmp_ivl_96 : std_logic;  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:127
  signal tmp_ivl_98 : unsigned(31 downto 0);  -- Temporary created at ../../duts/warden_timer/warden_timer.sv:128
  signal addr_valid : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:101
  signal intr_enable_d : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:70
  signal intr_enable_q : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:69
  signal intr_state_d : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:68
  signal intr_state_q : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:67
  signal intr_test_d : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:72
  signal intr_test_q : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:71
  signal masked_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:104
  signal mtime_d : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:46
  signal mtime_q : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:45
  signal mtimecmp0_d : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:48
  signal mtimecmp0_q : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:47
  signal mtimecmp1_d : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:50
  signal mtimecmp1_q : unsigned(63 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:49
  signal pet_write : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:99
  signal prescale_cnt_d : unsigned(11 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:54
  signal prescale_cnt_q : unsigned(11 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:53
  signal prescale_tick : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:100
  signal prescaler_d : unsigned(11 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:52
  signal prescaler_q : unsigned(11 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:51
  signal rd_data : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:102
  signal rsp_data_d : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:91
  signal rsp_data_q : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:90
  signal rsp_error_d : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:95
  signal rsp_error_q : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:94
  signal rsp_opcode_d : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:97
  signal rsp_opcode_q : unsigned(2 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:96
  signal rsp_source_d : unsigned(7 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:93
  signal rsp_source_q : unsigned(7 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:92
  signal rsp_valid_d : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:89
  signal rsp_valid_q : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:88
  signal timer0_expired : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:74
  signal timer1_expired : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:75
  signal tl_addr : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:82
  signal tl_is_read : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:81
  signal tl_is_write : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:80
  signal tl_size : unsigned(1 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:86
  signal tl_source : unsigned(7 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:85
  signal tl_txn_valid : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:79
  signal tl_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:83
  signal tl_wmask : unsigned(3 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:84
  signal wd_bark : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:76
  signal wd_bark_thresh_d : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:61
  signal wd_bark_thresh_q : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:60
  signal wd_bite : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:77
  signal wd_bite_thresh_d : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:63
  signal wd_bite_thresh_q : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:62
  signal wd_count_d : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:65
  signal wd_count_q : unsigned(31 downto 0);  -- Declared at ../../duts/warden_timer/warden_timer.sv:64
  signal wd_enable_d : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:57
  signal wd_enable_q : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:56
  signal wd_lock_d : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:59
  signal wd_lock_q : std_logic;  -- Declared at ../../duts/warden_timer/warden_timer.sv:58
  
  function Boolean_To_Logic(B : Boolean) return std_logic is
  begin
    if B then
      return '1';
    else
      return '0';
    end if;
  end function;
begin
  tmp_ivl_40 <= not rsp_valid_q;
  
  sv_or_ivl_43: entity sv2vhdl.sv_or(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tl_a_ready_o,
      a => tl_d_ready_i & tmp_ivl_40
    );
  
  sv_and_ivl_45: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tl_txn_valid,
      a => tl_a_valid_i & tl_a_ready_o
    );
  
  sv_or_ivl_55: entity sv2vhdl.sv_or(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_54,
      a => tmp_ivl_48 & tmp_ivl_52
    );
  
  sv_and_ivl_57: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tl_is_write,
      a => tl_txn_valid & tmp_ivl_54
    );
  
  sv_and_ivl_63: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tl_is_read,
      a => tl_txn_valid & tmp_ivl_60
    );
  tl_wdata <= tl_a_data_i;
  tl_wmask <= tl_a_mask_i;
  tl_source <= tl_a_source_i;
  tl_size <= tl_a_size_i;
  
  sv_and_ivl_89: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => addr_valid,
      a => tmp_ivl_80 & tmp_ivl_86
    );
  
  sv_and_ivl_97: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_96,
      a => wd_enable_q & tmp_ivl_94
    );
  
  sv_and_ivl_103: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => wd_bark,
      a => tmp_ivl_96 & tmp_ivl_100
    );
  
  sv_and_ivl_107: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_106,
      a => wd_enable_q & tmp_ivl_104
    );
  
  sv_and_ivl_113: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => wd_bite,
      a => tmp_ivl_106 & tmp_ivl_110
    );
  alert_o <= wd_bite;
  
  sv_and_ivl_123: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_122,
      a => tmp_ivl_119 & tmp_ivl_121
    );
  
  sv_and_ivl_131: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_130,
      a => tmp_ivl_127 & tmp_ivl_129
    );
  
  sv_and_ivl_139: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => tmp_ivl_138,
      a => tmp_ivl_135 & tmp_ivl_137
    );
  
  sv_and_ivl_147: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => pet_write,
      a => tl_is_write & tmp_ivl_144
    );
  tl_d_valid_o <= rsp_valid_q;
  tl_d_data_o <= rsp_data_q;
  tl_d_source_o <= rsp_source_q;
  tl_d_error_o <= rsp_error_q;
  tl_d_opcode_o <= rsp_opcode_q;
  tmp_ivl_3 <= tl_wmask(3);
  tmp_ivl_5 <= tl_wdata(24 + 7 downto 24);
  tmp_ivl_8 <= tmp_ivl_5 when tmp_ivl_3 = '1' else tmp_ivl_6;
  tmp_ivl_13 <= tl_wmask(2);
  tmp_ivl_15 <= tl_wdata(16 + 7 downto 16);
  tmp_ivl_18 <= tmp_ivl_15 when tmp_ivl_13 = '1' else tmp_ivl_16;
  tmp_ivl_23 <= tl_wmask(1);
  tmp_ivl_25 <= tl_wdata(8 + 7 downto 8);
  tmp_ivl_28 <= tmp_ivl_25 when tmp_ivl_23 = '1' else tmp_ivl_26;
  tmp_ivl_33 <= tl_wmask(0);
  tmp_ivl_35 <= tl_wdata(0 + 7 downto 0);
  tmp_ivl_38 <= tmp_ivl_35 when tmp_ivl_33 = '1' else tmp_ivl_36;
  tmp_ivl_48 <= '1' when tl_a_opcode_i = tmp_ivl_46 else '0';
  tmp_ivl_52 <= '1' when tl_a_opcode_i = tmp_ivl_50 else '0';
  tmp_ivl_60 <= '1' when tl_a_opcode_i = tmp_ivl_58 else '0';
  tmp_ivl_65 <= tl_a_address_i(2 + 29 downto 2);
  tl_addr <= tmp_ivl_65 & tmp_ivl_66;
  tmp_ivl_80 <= '1' when tmp_ivl_78 >= tl_addr else '0';
  tmp_ivl_83 <= tl_addr(0 + 1 downto 0);
  tmp_ivl_86 <= '1' when tmp_ivl_83 = tmp_ivl_84 else '0';
  timer0_expired <= Boolean_To_Logic(mtime_q >= mtimecmp0_q);
  timer1_expired <= Boolean_To_Logic(mtime_q >= mtimecmp1_q);
  tmp_ivl_94 <= '1' when wd_count_q >= wd_bark_thresh_q else '0';
  tmp_ivl_100 <= '1' when wd_bark_thresh_q /= tmp_ivl_98 else '0';
  tmp_ivl_104 <= '1' when wd_count_q >= wd_bite_thresh_q else '0';
  tmp_ivl_110 <= '1' when wd_bite_thresh_q /= tmp_ivl_108 else '0';
  tmp_ivl_119 <= intr_state_q(0);
  tmp_ivl_121 <= intr_enable_q(0);
  tmp_ivl_127 <= intr_state_q(1);
  tmp_ivl_129 <= intr_enable_q(1);
  tmp_ivl_135 <= intr_state_q(2);
  tmp_ivl_137 <= intr_enable_q(2);
  prescale_tick <= Boolean_To_Logic(prescale_cnt_q = prescaler_q);
  tmp_ivl_144 <= '1' when tl_addr = tmp_ivl_142 else '0';
  masked_wdata <= tmp_ivl_8 & tmp_ivl_18 & tmp_ivl_28 & tmp_ivl_38;
  intr_o <= tmp_ivl_138 & tmp_ivl_130 & tmp_ivl_122;
  tmp_ivl_108 <= X"00000000";
  tmp_ivl_142 <= X"00000028";
  tmp_ivl_16 <= X"00";
  tmp_ivl_26 <= X"00";
  tmp_ivl_36 <= X"00";
  tmp_ivl_46 <= "000";
  tmp_ivl_50 <= "001";
  tmp_ivl_58 <= "100";
  tmp_ivl_6 <= X"00";
  tmp_ivl_66 <= "00";
  tmp_ivl_78 <= X"00000038";
  tmp_ivl_84 <= "00";
  tmp_ivl_98 <= X"00000000";
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:140)
  process (prescale_cnt_q, mtime_q, prescale_tick) is
  begin
    prescale_cnt_d <= prescale_cnt_q;
    mtime_d <= mtime_q;
    if prescale_tick = '1' then
      prescale_cnt_d <= X"000";
      mtime_d <= mtime_q + X"0000000000000001";
    else
      prescale_cnt_d <= prescale_cnt_q + X"001";
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:152)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      prescale_cnt_q <= X"000";
    elsif rising_edge(clk_i) then
      prescale_cnt_q <= prescale_cnt_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:160)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      mtime_q <= X"0000000000000000";
    elsif rising_edge(clk_i) then
      mtime_q <= mtime_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:170)
  process (wd_count_q, pet_write, wd_enable_q) is
  begin
    wd_count_d <= wd_count_q;
    if pet_write = '1' then
      wd_count_d <= X"00000000";
    else
      if wd_enable_q = '1' then
        wd_count_d <= wd_count_q + X"00000001";
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:180)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      wd_count_q <= X"00000000";
    elsif rising_edge(clk_i) then
      wd_count_q <= wd_count_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:188)
  process is
  begin
    intr_state_d <= intr_state_q;
    if timer0_expired = '1' then
      intr_state_d(0) <= '1';
    end if;
    if timer1_expired = '1' then
      intr_state_d(1) <= '1';
    end if;
    if wd_bark = '1' then
      intr_state_d(2) <= '1';
    end if;
    if (tl_is_write = '1') and (tl_addr = X"00000030") then
      wait for 0 ns;  -- Read target of blocking assignment (../../duts/warden_timer/warden_timer.sv:204)
      intr_state_d <= intr_state_d and (not masked_wdata(0 + 2 downto 0));
    end if;
    if (tl_is_write = '1') and (tl_addr = X"00000038") then
      wait for 0 ns;  -- Read target of blocking assignment (../../duts/warden_timer/warden_timer.sv:208)
      intr_state_d <= intr_state_d or masked_wdata(0 + 2 downto 0);
    end if;
    wait on intr_state_q, timer0_expired, timer1_expired, wd_bark, tl_is_write, tl_addr, masked_wdata;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:212)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      intr_state_q <= "000";
    elsif rising_edge(clk_i) then
      intr_state_q <= intr_state_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:220)
  process (mtimecmp0_q, tl_is_write, tl_addr, tl_wmask, tl_wdata) is
  begin
    mtimecmp0_d <= mtimecmp0_q;
    if (tl_is_write = '1') and (tl_addr = X"00000008") then
      if tl_wmask(0) = '1' then
        mtimecmp0_d(0 + 7 downto 0) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        mtimecmp0_d(8 + 7 downto 8) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        mtimecmp0_d(16 + 7 downto 16) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        mtimecmp0_d(24 + 7 downto 24) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
    if (tl_is_write = '1') and (tl_addr = X"0000000c") then
      if tl_wmask(0) = '1' then
        mtimecmp0_d(32 + 7 downto 32) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        mtimecmp0_d(40 + 7 downto 40) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        mtimecmp0_d(48 + 7 downto 48) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        mtimecmp0_d(56 + 7 downto 56) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:238)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      mtimecmp0_q <= X"0000000000000000";
    elsif rising_edge(clk_i) then
      mtimecmp0_q <= mtimecmp0_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:246)
  process (mtimecmp1_q, tl_is_write, tl_addr, tl_wmask, tl_wdata) is
  begin
    mtimecmp1_d <= mtimecmp1_q;
    if (tl_is_write = '1') and (tl_addr = X"00000010") then
      if tl_wmask(0) = '1' then
        mtimecmp1_d(0 + 7 downto 0) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        mtimecmp1_d(8 + 7 downto 8) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        mtimecmp1_d(16 + 7 downto 16) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        mtimecmp1_d(24 + 7 downto 24) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
    if (tl_is_write = '1') and (tl_addr = X"00000014") then
      if tl_wmask(0) = '1' then
        mtimecmp1_d(32 + 7 downto 32) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        mtimecmp1_d(40 + 7 downto 40) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        mtimecmp1_d(48 + 7 downto 48) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        mtimecmp1_d(56 + 7 downto 56) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:264)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      mtimecmp1_q <= X"0000000000000000";
    elsif rising_edge(clk_i) then
      mtimecmp1_q <= mtimecmp1_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:272)
  process (prescaler_q, tl_is_write, tl_addr, masked_wdata) is
  begin
    prescaler_d <= prescaler_q;
    if (tl_is_write = '1') and (tl_addr = X"00000018") then
      prescaler_d <= masked_wdata(0 + 11 downto 0);
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:280)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      prescaler_q <= X"000";
    elsif rising_edge(clk_i) then
      prescaler_q <= prescaler_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:288)
  process (wd_enable_q, wd_lock_q, tl_is_write, tl_addr, masked_wdata) is
  begin
    wd_enable_d <= wd_enable_q;
    wd_lock_d <= wd_lock_q;
    if (tl_is_write = '1') and (tl_addr = X"0000001c") then
      if (not wd_lock_q) = '1' then
        wd_enable_d <= masked_wdata(0);
        wd_lock_d <= masked_wdata(1);
      else
        wd_lock_d <= wd_lock_q or masked_wdata(1);
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:302)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      wd_enable_q <= '0';
      wd_lock_q <= '0';
    elsif rising_edge(clk_i) then
      wd_enable_q <= wd_enable_d;
      wd_lock_q <= wd_lock_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:312)
  process (wd_bark_thresh_q, tl_is_write, tl_addr, wd_lock_q, tl_wmask, tl_wdata) is
  begin
    wd_bark_thresh_d <= wd_bark_thresh_q;
    if ((tl_is_write = '1') and (tl_addr = X"00000020")) and ((not wd_lock_q) = '1') then
      if tl_wmask(0) = '1' then
        wd_bark_thresh_d(0 + 7 downto 0) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        wd_bark_thresh_d(8 + 7 downto 8) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        wd_bark_thresh_d(16 + 7 downto 16) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        wd_bark_thresh_d(24 + 7 downto 24) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:323)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      wd_bark_thresh_q <= X"00000000";
    elsif rising_edge(clk_i) then
      wd_bark_thresh_q <= wd_bark_thresh_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:331)
  process (wd_bite_thresh_q, tl_is_write, tl_addr, wd_lock_q, tl_wmask, tl_wdata) is
  begin
    wd_bite_thresh_d <= wd_bite_thresh_q;
    if ((tl_is_write = '1') and (tl_addr = X"00000024")) and ((not wd_lock_q) = '1') then
      if tl_wmask(0) = '1' then
        wd_bite_thresh_d(0 + 7 downto 0) <= tl_wdata(0 + 7 downto 0);
      end if;
      if tl_wmask(1) = '1' then
        wd_bite_thresh_d(8 + 7 downto 8) <= tl_wdata(8 + 7 downto 8);
      end if;
      if tl_wmask(2) = '1' then
        wd_bite_thresh_d(16 + 7 downto 16) <= tl_wdata(16 + 7 downto 16);
      end if;
      if tl_wmask(3) = '1' then
        wd_bite_thresh_d(24 + 7 downto 24) <= tl_wdata(24 + 7 downto 24);
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:342)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      wd_bite_thresh_q <= X"00000000";
    elsif rising_edge(clk_i) then
      wd_bite_thresh_q <= wd_bite_thresh_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:350)
  process (intr_enable_q, tl_is_write, tl_addr, masked_wdata) is
  begin
    intr_enable_d <= intr_enable_q;
    if (tl_is_write = '1') and (tl_addr = X"00000034") then
      intr_enable_d <= masked_wdata(0 + 2 downto 0);
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:358)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      intr_enable_q <= "000";
    elsif rising_edge(clk_i) then
      intr_enable_q <= intr_enable_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:366)
  process (intr_test_q, tl_is_write, tl_addr, masked_wdata) is
  begin
    intr_test_d <= intr_test_q;
    if (tl_is_write = '1') and (tl_addr = X"00000038") then
      intr_test_d <= masked_wdata(0 + 2 downto 0);
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:374)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      intr_test_q <= "000";
    elsif rising_edge(clk_i) then
      intr_test_q <= intr_test_d;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:382)
  process (tl_addr, mtime_q, mtimecmp0_q, mtimecmp1_q, prescaler_q, wd_lock_q, wd_enable_q, wd_bark_thresh_q, wd_bite_thresh_q, wd_count_q, intr_state_q, intr_enable_q, intr_test_q) is
  begin
    rd_data <= X"00000000";
    case tl_addr is
      when X"00000000" =>
        rd_data <= mtime_q(0 + 31 downto 0);
      when X"00000004" =>
        rd_data <= mtime_q(32 + 31 downto 32);
      when X"00000008" =>
        rd_data <= mtimecmp0_q(0 + 31 downto 0);
      when X"0000000c" =>
        rd_data <= mtimecmp0_q(32 + 31 downto 32);
      when X"00000010" =>
        rd_data <= mtimecmp1_q(0 + 31 downto 0);
      when X"00000014" =>
        rd_data <= mtimecmp1_q(32 + 31 downto 32);
      when X"00000018" =>
        rd_data <= X"00000" & prescaler_q;
      when X"0000001c" =>
        rd_data <= "000000000000000000000000000000" & wd_lock_q & wd_enable_q;
      when X"00000020" =>
        rd_data <= wd_bark_thresh_q;
      when X"00000024" =>
        rd_data <= wd_bite_thresh_q;
      when X"00000028" =>
        rd_data <= X"00000000";
      when X"0000002c" =>
        rd_data <= wd_count_q;
      when X"00000030" =>
        rd_data <= "00000000000000000000000000000" & intr_state_q;
      when X"00000034" =>
        rd_data <= "00000000000000000000000000000" & intr_enable_q;
      when X"00000038" =>
        rd_data <= "00000000000000000000000000000" & intr_test_q;
      when others =>
        rd_data <= X"00000000";
    end case;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:452)
  process (rsp_valid_q, rsp_data_q, rsp_source_q, rsp_error_q, rsp_opcode_q, tl_d_ready_i, tl_txn_valid, tl_source, addr_valid, tl_is_read, rd_data) is
  begin
    rsp_valid_d <= rsp_valid_q;
    rsp_data_d <= rsp_data_q;
    rsp_source_d <= rsp_source_q;
    rsp_error_d <= rsp_error_q;
    rsp_opcode_d <= rsp_opcode_q;
    if (tl_d_ready_i or (not rsp_valid_q)) = '1' then
      if tl_txn_valid = '1' then
        rsp_valid_d <= '1';
        rsp_source_d <= tl_source;
        rsp_error_d <= not addr_valid;
        if tl_is_read = '1' then
          rsp_data_d <= rd_data;
          rsp_opcode_d <= "001";
        else
          rsp_data_d <= X"00000000";
          rsp_opcode_d <= "000";
        end if;
      else
        rsp_valid_d <= '0';
      end if;
    end if;
  end process;
  
  -- Generated from always process in warden_timer (../../duts/warden_timer/warden_timer.sv:478)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      rsp_valid_q <= '0';
      rsp_data_q <= X"00000000";
      rsp_source_q <= X"00";
      rsp_error_q <= '0';
      rsp_opcode_q <= "000";
    elsif rising_edge(clk_i) then
      rsp_valid_q <= rsp_valid_d;
      rsp_data_q <= rsp_data_d;
      rsp_source_q <= rsp_source_d;
      rsp_error_q <= rsp_error_d;
      rsp_opcode_q <= rsp_opcode_d;
    end if;
  end process;
end architecture;

