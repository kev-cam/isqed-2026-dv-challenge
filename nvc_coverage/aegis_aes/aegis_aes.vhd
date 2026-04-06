-- This VHDL was converted from Verilog using the
-- Icarus Verilog VHDL Code Generator 13.0 (devel) (f647ae2cb)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

-- Generated from Verilog module aegis_aes (../../duts/aegis_aes/aegis_aes.sv:3)
--   NUM_ROUNDS = 10
entity aegis_aes is
  port (
    alert_o : out std_logic;
    clk_i : in std_logic;
    intr_o : out std_logic;
    rst_ni : in std_logic;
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

-- Generated from Verilog module aegis_aes (../../duts/aegis_aes/aegis_aes.sv:3)
--   NUM_ROUNDS = 10
architecture from_verilog of aegis_aes is
  function xtime4 (
    b : unsigned(7 downto 0)
  ) 
  return unsigned;
  
  function xtime (
    b : unsigned(7 downto 0)
  ) 
  return unsigned;
  
  function sub_word (
    w : unsigned(31 downto 0)
  ) 
  return unsigned;
  
  function sub_bytes_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function sub_bytes_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function shift_rows_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function shift_rows_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function sbox_inv (
    v : unsigned(7 downto 0)
  ) 
  return unsigned;
  
  function sbox_fwd (
    v : unsigned(7 downto 0)
  ) 
  return unsigned;
  
  function rot_word (
    w : unsigned(31 downto 0)
  ) 
  return unsigned;
  
  function mix_single_column_inv (
    din : unsigned(31 downto 0)
  ) 
  return unsigned;
  
  function mix_single_column_fwd (
    din : unsigned(31 downto 0)
  ) 
  return unsigned;
  
  function mix_columns_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function mix_columns_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned;
  
  function get_rcon (
    idx : unsigned(3 downto 0)
  ) 
  return unsigned;
  
  function enc_round (
    s : unsigned(127 downto 0);
    rk : unsigned(127 downto 0);
    last_round : std_logic
  ) 
  return unsigned;
  
  function dec_round (
    s : unsigned(127 downto 0);
    rk : unsigned(127 downto 0);
    last_round : std_logic
  ) 
  return unsigned;
  
  function bswap32 (
    w : unsigned(31 downto 0)
  ) 
  return unsigned;
  
  signal tmp_ivl_0 : std_logic;  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:355
  signal tmp_ivl_10 : unsigned(2 downto 0);  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:408
  signal tmp_ivl_12 : unsigned(2 downto 0);  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:408
  signal tmp_ivl_2 : unsigned(7 downto 0);  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:355
  signal tmp_ivl_26 : unsigned(2 downto 0);  -- Temporary created at 
  signal tmp_ivl_28 : std_logic;  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:493
  signal tmp_ivl_30 : unsigned(2 downto 0);  -- Temporary created at 
  signal tmp_ivl_32 : std_logic;  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:493
  signal tmp_ivl_40 : unsigned(2 downto 0);  -- Temporary created at 
  signal tmp_ivl_42 : std_logic;  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:612
  signal tmp_ivl_44 : unsigned(3 downto 0);  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:612
  signal tmp_ivl_46 : std_logic;  -- Temporary created at ../../duts/aegis_aes/aegis_aes.sv:612
  signal sig_unused_mask : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:355
  signal ctrl_mode_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:308
  signal ctrl_op_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:309
  signal current_rk : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:353
  type data_in_reg_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal data_in_reg : data_in_reg_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:305
  type data_out_next_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal data_out_next : data_out_next_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:346
  type data_out_reg_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal data_out_reg : data_out_reg_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:306
  signal data_out_we : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:347
  signal fsm_q : unsigned(2 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:301
  signal input_ready_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:316
  signal intr_enable_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:319
  signal intr_state_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:318
  type iv_reg_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal iv_reg : iv_reg_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:304
  type ke_last_w_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal ke_last_w : ke_last_w_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:324
  signal key_exp_ctr_q : unsigned(3 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:322
  signal key_exp_done_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:323
  type key_reg_Type is array (3 downto 0) of unsigned(31 downto 0);
  signal key_reg : key_reg_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:303
  signal latched_data : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:332
  signal latched_iv : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:333
  signal latched_key : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:331
  signal output_valid_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:315
  signal rd_pending_q : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:343
  signal round_ctr_q : unsigned(3 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:326
  signal round_finishing : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:345
  type round_key_Type is array (10 downto 0) of unsigned(127 downto 0);
  signal round_key : round_key_Type;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:321
  signal state_nxt : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:329
  signal state_q : unsigned(127 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:328
  signal status_idle : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:349
  signal status_input_ready : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:351
  signal status_output_valid : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:350
  signal tl_addr : unsigned(7 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:337
  signal tl_err : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:341
  signal tl_rd_en : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:336
  signal tl_rdata : unsigned(31 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:339
  signal tl_rvalid : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:340
  signal tl_source_q : unsigned(7 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:342
  signal tl_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:338
  signal tl_wr_en : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:335
  signal trigger_dout_clear : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:313
  signal trigger_key_clear : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:312
  signal trigger_start : std_logic;  -- Declared at ../../duts/aegis_aes/aegis_aes.sv:311
  
  function Reduce_AND(X : std_logic_vector) return std_logic is
    variable R : std_logic := '1';
  begin
    for I in X'Range loop
      R := X(I) and R;
    end loop;
    return R;
  end function;
  
  -- Generated from function bswap32 at ../../duts/aegis_aes/aegis_aes.sv:174
  function bswap32 (
    w : unsigned(31 downto 0)
  ) 
  return unsigned is
    variable bswap32_Result : unsigned(31 downto 0);
  begin
    bswap32_Result := w(0 + 7 downto 0) & w(8 + 7 downto 8) & w(16 + 7 downto 16) & w(24 + 7 downto 24);
    null;
    return bswap32_Result;
  end function;
  
  -- Generated from function dec_round at ../../duts/aegis_aes/aegis_aes.sv:594
  function dec_round (
    s : unsigned(127 downto 0);
    rk : unsigned(127 downto 0);
    last_round : std_logic
  ) 
  return unsigned is
    variable dec_round_Result : unsigned(127 downto 0);
    variable after_ark : unsigned(127 downto 0);
    variable after_isb : unsigned(127 downto 0);
    variable after_isr : unsigned(127 downto 0);
  begin
    after_isr := shift_rows_inv(s);
    after_isb := sub_bytes_inv(after_isr);
    after_ark := after_isb xor rk;
    if last_round = '1' then
      dec_round_Result := after_ark;
      null;
    else
      dec_round_Result := mix_columns_inv(after_ark);
      null;
    end if;
    return dec_round_Result;
  end function;
  
  -- Generated from function enc_round at ../../duts/aegis_aes/aegis_aes.sv:582
  function enc_round (
    s : unsigned(127 downto 0);
    rk : unsigned(127 downto 0);
    last_round : std_logic
  ) 
  return unsigned is
    variable enc_round_Result : unsigned(127 downto 0);
    variable after_mc : unsigned(127 downto 0);
    variable after_sb : unsigned(127 downto 0);
    variable after_sr : unsigned(127 downto 0);
  begin
    after_sb := sub_bytes_fwd(s);
    after_sr := shift_rows_fwd(after_sb);
    if last_round = '1' then
      enc_round_Result := after_sr xor rk;
      null;
    else
      after_mc := mix_columns_fwd(after_sr);
      enc_round_Result := after_mc xor rk;
      null;
    end if;
    return enc_round_Result;
  end function;
  
  -- Generated from function get_rcon at ../../duts/aegis_aes/aegis_aes.sv:186
  function get_rcon (
    idx : unsigned(3 downto 0)
  ) 
  return unsigned is
    variable get_rcon_Result : unsigned(7 downto 0);
  begin
    case idx is
      when X"0" =>
        get_rcon_Result := X"01";
        null;
      when X"1" =>
        get_rcon_Result := X"02";
        null;
      when X"2" =>
        get_rcon_Result := X"04";
        null;
      when X"3" =>
        get_rcon_Result := X"08";
        null;
      when X"4" =>
        get_rcon_Result := X"10";
        null;
      when X"5" =>
        get_rcon_Result := X"20";
        null;
      when X"6" =>
        get_rcon_Result := X"40";
        null;
      when X"7" =>
        get_rcon_Result := X"80";
        null;
      when X"8" =>
        get_rcon_Result := X"1b";
        null;
      when X"9" =>
        get_rcon_Result := X"36";
        null;
      when others =>
        get_rcon_Result := X"00";
        null;
    end case;
    return get_rcon_Result;
  end function;
  
  -- Generated from function mix_columns_fwd at ../../duts/aegis_aes/aegis_aes.sv:283
  function mix_columns_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable mix_columns_fwd_Result : unsigned(127 downto 0);
  begin
    mix_columns_fwd_Result := mix_single_column_fwd(s(96 + 31 downto 96)) & mix_single_column_fwd(s(64 + 31 downto 64)) & mix_single_column_fwd(s(32 + 31 downto 32)) & mix_single_column_fwd(s(0 + 31 downto 0));
    null;
    return mix_columns_fwd_Result;
  end function;
  
  -- Generated from function mix_columns_inv at ../../duts/aegis_aes/aegis_aes.sv:288
  function mix_columns_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable mix_columns_inv_Result : unsigned(127 downto 0);
  begin
    mix_columns_inv_Result := mix_single_column_inv(s(96 + 31 downto 96)) & mix_single_column_inv(s(64 + 31 downto 64)) & mix_single_column_inv(s(32 + 31 downto 32)) & mix_single_column_inv(s(0 + 31 downto 0));
    null;
    return mix_columns_inv_Result;
  end function;
  
  -- Generated from function mix_single_column_fwd at ../../duts/aegis_aes/aegis_aes.sv:248
  function mix_single_column_fwd (
    din : unsigned(31 downto 0)
  ) 
  return unsigned is
    variable mix_single_column_fwd_Result : unsigned(31 downto 0);
    variable d0 : unsigned(7 downto 0);
    variable d1 : unsigned(7 downto 0);
    variable d2 : unsigned(7 downto 0);
    variable d3 : unsigned(7 downto 0);
    variable o0 : unsigned(7 downto 0);
    variable o1 : unsigned(7 downto 0);
    variable o2 : unsigned(7 downto 0);
    variable o3 : unsigned(7 downto 0);
    variable x0 : unsigned(7 downto 0);
    variable x1 : unsigned(7 downto 0);
    variable x2 : unsigned(7 downto 0);
    variable x3 : unsigned(7 downto 0);
    variable xm0 : unsigned(7 downto 0);
    variable xm1 : unsigned(7 downto 0);
    variable xm2 : unsigned(7 downto 0);
    variable xm3 : unsigned(7 downto 0);
  begin
    d0 := din(24 + 7 downto 24);
    d1 := din(16 + 7 downto 16);
    d2 := din(8 + 7 downto 8);
    d3 := din(0 + 7 downto 0);
    x0 := d0 xor d3;
    x1 := d3 xor d2;
    x2 := d2 xor d1;
    x3 := d1 xor d0;
    xm0 := xtime(x0);
    xm1 := xtime(x1);
    xm2 := xtime(x2);
    xm3 := xtime(x3);
    o0 := (d1 xor xm3) xor x1;
    o1 := (d0 xor xm2) xor x1;
    o2 := (d3 xor xm1) xor x3;
    o3 := (d2 xor xm0) xor x3;
    mix_single_column_fwd_Result := o0 & o1 & o2 & o3;
    null;
    return mix_single_column_fwd_Result;
  end function;
  
  -- Generated from function mix_single_column_inv at ../../duts/aegis_aes/aegis_aes.sv:263
  function mix_single_column_inv (
    din : unsigned(31 downto 0)
  ) 
  return unsigned is
    variable mix_single_column_inv_Result : unsigned(31 downto 0);
    variable d0 : unsigned(7 downto 0);
    variable d1 : unsigned(7 downto 0);
    variable d2 : unsigned(7 downto 0);
    variable d3 : unsigned(7 downto 0);
    variable o0 : unsigned(7 downto 0);
    variable o1 : unsigned(7 downto 0);
    variable o2 : unsigned(7 downto 0);
    variable o3 : unsigned(7 downto 0);
    variable x0 : unsigned(7 downto 0);
    variable x1 : unsigned(7 downto 0);
    variable x2 : unsigned(7 downto 0);
    variable x3 : unsigned(7 downto 0);
    variable xm0 : unsigned(7 downto 0);
    variable xm1 : unsigned(7 downto 0);
    variable xm2 : unsigned(7 downto 0);
    variable xm3 : unsigned(7 downto 0);
    variable y0 : unsigned(7 downto 0);
    variable y1 : unsigned(7 downto 0);
    variable y2 : unsigned(7 downto 0);
    variable y2p : unsigned(7 downto 0);
    variable yp0 : unsigned(7 downto 0);
    variable yp1 : unsigned(7 downto 0);
    variable z0 : unsigned(7 downto 0);
    variable z1 : unsigned(7 downto 0);
  begin
    d0 := din(24 + 7 downto 24);
    d1 := din(16 + 7 downto 16);
    d2 := din(8 + 7 downto 8);
    d3 := din(0 + 7 downto 0);
    x0 := d0 xor d3;
    x1 := d3 xor d2;
    x2 := d2 xor d1;
    x3 := d1 xor d0;
    xm0 := xtime(x0);
    xm1 := xtime(x1);
    xm2 := xtime(x2);
    xm3 := xtime(x3);
    yp0 := d3 xor d1;
    yp1 := d2 xor d0;
    y0 := xtime4(yp0);
    y1 := xtime4(yp1);
    y2p := y0 xor y1;
    y2 := xtime(y2p);
    z0 := y2 xor y0;
    z1 := y2 xor y1;
    o0 := ((d1 xor xm3) xor x1) xor z1;
    o1 := ((d0 xor xm2) xor x1) xor z0;
    o2 := ((d3 xor xm1) xor x3) xor z1;
    o3 := ((d2 xor xm0) xor x3) xor z0;
    mix_single_column_inv_Result := o0 & o1 & o2 & o3;
    null;
    return mix_single_column_inv_Result;
  end function;
  
  -- Generated from function rot_word at ../../duts/aegis_aes/aegis_aes.sv:182
  function rot_word (
    w : unsigned(31 downto 0)
  ) 
  return unsigned is
    variable rot_word_Result : unsigned(31 downto 0);
  begin
    rot_word_Result := w(16 + 7 downto 16) & w(8 + 7 downto 8) & w(0 + 7 downto 0) & w(24 + 7 downto 24);
    null;
    return rot_word_Result;
  end function;
  
  -- Generated from function sbox_fwd at ../../duts/aegis_aes/aegis_aes.sv:26
  function sbox_fwd (
    v : unsigned(7 downto 0)
  ) 
  return unsigned is
    variable sbox_fwd_Result : unsigned(7 downto 0);
  begin
    case v is
      when X"00" =>
        sbox_fwd_Result := X"63";
        null;
      when X"01" =>
        sbox_fwd_Result := X"7c";
        null;
      when X"02" =>
        sbox_fwd_Result := X"77";
        null;
      when X"03" =>
        sbox_fwd_Result := X"7b";
        null;
      when X"04" =>
        sbox_fwd_Result := X"f2";
        null;
      when X"05" =>
        sbox_fwd_Result := X"6b";
        null;
      when X"06" =>
        sbox_fwd_Result := X"6f";
        null;
      when X"07" =>
        sbox_fwd_Result := X"c5";
        null;
      when X"08" =>
        sbox_fwd_Result := X"30";
        null;
      when X"09" =>
        sbox_fwd_Result := X"01";
        null;
      when X"0a" =>
        sbox_fwd_Result := X"67";
        null;
      when X"0b" =>
        sbox_fwd_Result := X"2b";
        null;
      when X"0c" =>
        sbox_fwd_Result := X"fe";
        null;
      when X"0d" =>
        sbox_fwd_Result := X"d7";
        null;
      when X"0e" =>
        sbox_fwd_Result := X"ab";
        null;
      when X"0f" =>
        sbox_fwd_Result := X"76";
        null;
      when X"10" =>
        sbox_fwd_Result := X"ca";
        null;
      when X"11" =>
        sbox_fwd_Result := X"82";
        null;
      when X"12" =>
        sbox_fwd_Result := X"c9";
        null;
      when X"13" =>
        sbox_fwd_Result := X"7d";
        null;
      when X"14" =>
        sbox_fwd_Result := X"fa";
        null;
      when X"15" =>
        sbox_fwd_Result := X"59";
        null;
      when X"16" =>
        sbox_fwd_Result := X"47";
        null;
      when X"17" =>
        sbox_fwd_Result := X"f0";
        null;
      when X"18" =>
        sbox_fwd_Result := X"ad";
        null;
      when X"19" =>
        sbox_fwd_Result := X"d4";
        null;
      when X"1a" =>
        sbox_fwd_Result := X"a2";
        null;
      when X"1b" =>
        sbox_fwd_Result := X"af";
        null;
      when X"1c" =>
        sbox_fwd_Result := X"9c";
        null;
      when X"1d" =>
        sbox_fwd_Result := X"a4";
        null;
      when X"1e" =>
        sbox_fwd_Result := X"72";
        null;
      when X"1f" =>
        sbox_fwd_Result := X"c0";
        null;
      when X"20" =>
        sbox_fwd_Result := X"b7";
        null;
      when X"21" =>
        sbox_fwd_Result := X"fd";
        null;
      when X"22" =>
        sbox_fwd_Result := X"93";
        null;
      when X"23" =>
        sbox_fwd_Result := X"26";
        null;
      when X"24" =>
        sbox_fwd_Result := X"36";
        null;
      when X"25" =>
        sbox_fwd_Result := X"3f";
        null;
      when X"26" =>
        sbox_fwd_Result := X"f7";
        null;
      when X"27" =>
        sbox_fwd_Result := X"cc";
        null;
      when X"28" =>
        sbox_fwd_Result := X"34";
        null;
      when X"29" =>
        sbox_fwd_Result := X"a5";
        null;
      when X"2a" =>
        sbox_fwd_Result := X"e5";
        null;
      when X"2b" =>
        sbox_fwd_Result := X"f1";
        null;
      when X"2c" =>
        sbox_fwd_Result := X"71";
        null;
      when X"2d" =>
        sbox_fwd_Result := X"d8";
        null;
      when X"2e" =>
        sbox_fwd_Result := X"31";
        null;
      when X"2f" =>
        sbox_fwd_Result := X"15";
        null;
      when X"30" =>
        sbox_fwd_Result := X"04";
        null;
      when X"31" =>
        sbox_fwd_Result := X"c7";
        null;
      when X"32" =>
        sbox_fwd_Result := X"23";
        null;
      when X"33" =>
        sbox_fwd_Result := X"c3";
        null;
      when X"34" =>
        sbox_fwd_Result := X"18";
        null;
      when X"35" =>
        sbox_fwd_Result := X"96";
        null;
      when X"36" =>
        sbox_fwd_Result := X"05";
        null;
      when X"37" =>
        sbox_fwd_Result := X"9a";
        null;
      when X"38" =>
        sbox_fwd_Result := X"07";
        null;
      when X"39" =>
        sbox_fwd_Result := X"12";
        null;
      when X"3a" =>
        sbox_fwd_Result := X"80";
        null;
      when X"3b" =>
        sbox_fwd_Result := X"e2";
        null;
      when X"3c" =>
        sbox_fwd_Result := X"eb";
        null;
      when X"3d" =>
        sbox_fwd_Result := X"27";
        null;
      when X"3e" =>
        sbox_fwd_Result := X"b2";
        null;
      when X"3f" =>
        sbox_fwd_Result := X"75";
        null;
      when X"40" =>
        sbox_fwd_Result := X"09";
        null;
      when X"41" =>
        sbox_fwd_Result := X"83";
        null;
      when X"42" =>
        sbox_fwd_Result := X"2c";
        null;
      when X"43" =>
        sbox_fwd_Result := X"1a";
        null;
      when X"44" =>
        sbox_fwd_Result := X"1b";
        null;
      when X"45" =>
        sbox_fwd_Result := X"6e";
        null;
      when X"46" =>
        sbox_fwd_Result := X"5a";
        null;
      when X"47" =>
        sbox_fwd_Result := X"a0";
        null;
      when X"48" =>
        sbox_fwd_Result := X"52";
        null;
      when X"49" =>
        sbox_fwd_Result := X"3b";
        null;
      when X"4a" =>
        sbox_fwd_Result := X"d6";
        null;
      when X"4b" =>
        sbox_fwd_Result := X"b3";
        null;
      when X"4c" =>
        sbox_fwd_Result := X"29";
        null;
      when X"4d" =>
        sbox_fwd_Result := X"e3";
        null;
      when X"4e" =>
        sbox_fwd_Result := X"2f";
        null;
      when X"4f" =>
        sbox_fwd_Result := X"84";
        null;
      when X"50" =>
        sbox_fwd_Result := X"53";
        null;
      when X"51" =>
        sbox_fwd_Result := X"d1";
        null;
      when X"52" =>
        sbox_fwd_Result := X"00";
        null;
      when X"53" =>
        sbox_fwd_Result := X"ed";
        null;
      when X"54" =>
        sbox_fwd_Result := X"20";
        null;
      when X"55" =>
        sbox_fwd_Result := X"fc";
        null;
      when X"56" =>
        sbox_fwd_Result := X"b1";
        null;
      when X"57" =>
        sbox_fwd_Result := X"5b";
        null;
      when X"58" =>
        sbox_fwd_Result := X"6a";
        null;
      when X"59" =>
        sbox_fwd_Result := X"cb";
        null;
      when X"5a" =>
        sbox_fwd_Result := X"be";
        null;
      when X"5b" =>
        sbox_fwd_Result := X"39";
        null;
      when X"5c" =>
        sbox_fwd_Result := X"4a";
        null;
      when X"5d" =>
        sbox_fwd_Result := X"4c";
        null;
      when X"5e" =>
        sbox_fwd_Result := X"58";
        null;
      when X"5f" =>
        sbox_fwd_Result := X"cf";
        null;
      when X"60" =>
        sbox_fwd_Result := X"d0";
        null;
      when X"61" =>
        sbox_fwd_Result := X"ef";
        null;
      when X"62" =>
        sbox_fwd_Result := X"aa";
        null;
      when X"63" =>
        sbox_fwd_Result := X"fb";
        null;
      when X"64" =>
        sbox_fwd_Result := X"43";
        null;
      when X"65" =>
        sbox_fwd_Result := X"4d";
        null;
      when X"66" =>
        sbox_fwd_Result := X"33";
        null;
      when X"67" =>
        sbox_fwd_Result := X"85";
        null;
      when X"68" =>
        sbox_fwd_Result := X"45";
        null;
      when X"69" =>
        sbox_fwd_Result := X"f9";
        null;
      when X"6a" =>
        sbox_fwd_Result := X"02";
        null;
      when X"6b" =>
        sbox_fwd_Result := X"7f";
        null;
      when X"6c" =>
        sbox_fwd_Result := X"50";
        null;
      when X"6d" =>
        sbox_fwd_Result := X"3c";
        null;
      when X"6e" =>
        sbox_fwd_Result := X"9f";
        null;
      when X"6f" =>
        sbox_fwd_Result := X"a8";
        null;
      when X"70" =>
        sbox_fwd_Result := X"51";
        null;
      when X"71" =>
        sbox_fwd_Result := X"a3";
        null;
      when X"72" =>
        sbox_fwd_Result := X"40";
        null;
      when X"73" =>
        sbox_fwd_Result := X"8f";
        null;
      when X"74" =>
        sbox_fwd_Result := X"92";
        null;
      when X"75" =>
        sbox_fwd_Result := X"9d";
        null;
      when X"76" =>
        sbox_fwd_Result := X"38";
        null;
      when X"77" =>
        sbox_fwd_Result := X"f5";
        null;
      when X"78" =>
        sbox_fwd_Result := X"bc";
        null;
      when X"79" =>
        sbox_fwd_Result := X"b6";
        null;
      when X"7a" =>
        sbox_fwd_Result := X"da";
        null;
      when X"7b" =>
        sbox_fwd_Result := X"21";
        null;
      when X"7c" =>
        sbox_fwd_Result := X"10";
        null;
      when X"7d" =>
        sbox_fwd_Result := X"ff";
        null;
      when X"7e" =>
        sbox_fwd_Result := X"f3";
        null;
      when X"7f" =>
        sbox_fwd_Result := X"d2";
        null;
      when X"80" =>
        sbox_fwd_Result := X"cd";
        null;
      when X"81" =>
        sbox_fwd_Result := X"0c";
        null;
      when X"82" =>
        sbox_fwd_Result := X"13";
        null;
      when X"83" =>
        sbox_fwd_Result := X"ec";
        null;
      when X"84" =>
        sbox_fwd_Result := X"5f";
        null;
      when X"85" =>
        sbox_fwd_Result := X"97";
        null;
      when X"86" =>
        sbox_fwd_Result := X"44";
        null;
      when X"87" =>
        sbox_fwd_Result := X"17";
        null;
      when X"88" =>
        sbox_fwd_Result := X"c4";
        null;
      when X"89" =>
        sbox_fwd_Result := X"a7";
        null;
      when X"8a" =>
        sbox_fwd_Result := X"7e";
        null;
      when X"8b" =>
        sbox_fwd_Result := X"3d";
        null;
      when X"8c" =>
        sbox_fwd_Result := X"64";
        null;
      when X"8d" =>
        sbox_fwd_Result := X"5d";
        null;
      when X"8e" =>
        sbox_fwd_Result := X"19";
        null;
      when X"8f" =>
        sbox_fwd_Result := X"73";
        null;
      when X"90" =>
        sbox_fwd_Result := X"60";
        null;
      when X"91" =>
        sbox_fwd_Result := X"81";
        null;
      when X"92" =>
        sbox_fwd_Result := X"4f";
        null;
      when X"93" =>
        sbox_fwd_Result := X"dc";
        null;
      when X"94" =>
        sbox_fwd_Result := X"22";
        null;
      when X"95" =>
        sbox_fwd_Result := X"2a";
        null;
      when X"96" =>
        sbox_fwd_Result := X"90";
        null;
      when X"97" =>
        sbox_fwd_Result := X"88";
        null;
      when X"98" =>
        sbox_fwd_Result := X"46";
        null;
      when X"99" =>
        sbox_fwd_Result := X"ee";
        null;
      when X"9a" =>
        sbox_fwd_Result := X"b8";
        null;
      when X"9b" =>
        sbox_fwd_Result := X"14";
        null;
      when X"9c" =>
        sbox_fwd_Result := X"de";
        null;
      when X"9d" =>
        sbox_fwd_Result := X"5e";
        null;
      when X"9e" =>
        sbox_fwd_Result := X"0b";
        null;
      when X"9f" =>
        sbox_fwd_Result := X"db";
        null;
      when X"a0" =>
        sbox_fwd_Result := X"e0";
        null;
      when X"a1" =>
        sbox_fwd_Result := X"32";
        null;
      when X"a2" =>
        sbox_fwd_Result := X"3a";
        null;
      when X"a3" =>
        sbox_fwd_Result := X"0a";
        null;
      when X"a4" =>
        sbox_fwd_Result := X"49";
        null;
      when X"a5" =>
        sbox_fwd_Result := X"06";
        null;
      when X"a6" =>
        sbox_fwd_Result := X"24";
        null;
      when X"a7" =>
        sbox_fwd_Result := X"5c";
        null;
      when X"a8" =>
        sbox_fwd_Result := X"c2";
        null;
      when X"a9" =>
        sbox_fwd_Result := X"d3";
        null;
      when X"aa" =>
        sbox_fwd_Result := X"ac";
        null;
      when X"ab" =>
        sbox_fwd_Result := X"62";
        null;
      when X"ac" =>
        sbox_fwd_Result := X"91";
        null;
      when X"ad" =>
        sbox_fwd_Result := X"95";
        null;
      when X"ae" =>
        sbox_fwd_Result := X"e4";
        null;
      when X"af" =>
        sbox_fwd_Result := X"79";
        null;
      when X"b0" =>
        sbox_fwd_Result := X"e7";
        null;
      when X"b1" =>
        sbox_fwd_Result := X"c8";
        null;
      when X"b2" =>
        sbox_fwd_Result := X"37";
        null;
      when X"b3" =>
        sbox_fwd_Result := X"6d";
        null;
      when X"b4" =>
        sbox_fwd_Result := X"8d";
        null;
      when X"b5" =>
        sbox_fwd_Result := X"d5";
        null;
      when X"b6" =>
        sbox_fwd_Result := X"4e";
        null;
      when X"b7" =>
        sbox_fwd_Result := X"a9";
        null;
      when X"b8" =>
        sbox_fwd_Result := X"6c";
        null;
      when X"b9" =>
        sbox_fwd_Result := X"56";
        null;
      when X"ba" =>
        sbox_fwd_Result := X"f4";
        null;
      when X"bb" =>
        sbox_fwd_Result := X"ea";
        null;
      when X"bc" =>
        sbox_fwd_Result := X"65";
        null;
      when X"bd" =>
        sbox_fwd_Result := X"7a";
        null;
      when X"be" =>
        sbox_fwd_Result := X"ae";
        null;
      when X"bf" =>
        sbox_fwd_Result := X"08";
        null;
      when X"c0" =>
        sbox_fwd_Result := X"ba";
        null;
      when X"c1" =>
        sbox_fwd_Result := X"78";
        null;
      when X"c2" =>
        sbox_fwd_Result := X"25";
        null;
      when X"c3" =>
        sbox_fwd_Result := X"2e";
        null;
      when X"c4" =>
        sbox_fwd_Result := X"1c";
        null;
      when X"c5" =>
        sbox_fwd_Result := X"a6";
        null;
      when X"c6" =>
        sbox_fwd_Result := X"b4";
        null;
      when X"c7" =>
        sbox_fwd_Result := X"c6";
        null;
      when X"c8" =>
        sbox_fwd_Result := X"e8";
        null;
      when X"c9" =>
        sbox_fwd_Result := X"dd";
        null;
      when X"ca" =>
        sbox_fwd_Result := X"74";
        null;
      when X"cb" =>
        sbox_fwd_Result := X"1f";
        null;
      when X"cc" =>
        sbox_fwd_Result := X"4b";
        null;
      when X"cd" =>
        sbox_fwd_Result := X"bd";
        null;
      when X"ce" =>
        sbox_fwd_Result := X"8b";
        null;
      when X"cf" =>
        sbox_fwd_Result := X"8a";
        null;
      when X"d0" =>
        sbox_fwd_Result := X"70";
        null;
      when X"d1" =>
        sbox_fwd_Result := X"3e";
        null;
      when X"d2" =>
        sbox_fwd_Result := X"b5";
        null;
      when X"d3" =>
        sbox_fwd_Result := X"66";
        null;
      when X"d4" =>
        sbox_fwd_Result := X"48";
        null;
      when X"d5" =>
        sbox_fwd_Result := X"03";
        null;
      when X"d6" =>
        sbox_fwd_Result := X"f6";
        null;
      when X"d7" =>
        sbox_fwd_Result := X"0e";
        null;
      when X"d8" =>
        sbox_fwd_Result := X"61";
        null;
      when X"d9" =>
        sbox_fwd_Result := X"35";
        null;
      when X"da" =>
        sbox_fwd_Result := X"57";
        null;
      when X"db" =>
        sbox_fwd_Result := X"b9";
        null;
      when X"dc" =>
        sbox_fwd_Result := X"86";
        null;
      when X"dd" =>
        sbox_fwd_Result := X"c1";
        null;
      when X"de" =>
        sbox_fwd_Result := X"1d";
        null;
      when X"df" =>
        sbox_fwd_Result := X"9e";
        null;
      when X"e0" =>
        sbox_fwd_Result := X"e1";
        null;
      when X"e1" =>
        sbox_fwd_Result := X"f8";
        null;
      when X"e2" =>
        sbox_fwd_Result := X"98";
        null;
      when X"e3" =>
        sbox_fwd_Result := X"11";
        null;
      when X"e4" =>
        sbox_fwd_Result := X"69";
        null;
      when X"e5" =>
        sbox_fwd_Result := X"d9";
        null;
      when X"e6" =>
        sbox_fwd_Result := X"8e";
        null;
      when X"e7" =>
        sbox_fwd_Result := X"94";
        null;
      when X"e8" =>
        sbox_fwd_Result := X"9b";
        null;
      when X"e9" =>
        sbox_fwd_Result := X"1e";
        null;
      when X"ea" =>
        sbox_fwd_Result := X"87";
        null;
      when X"eb" =>
        sbox_fwd_Result := X"e9";
        null;
      when X"ec" =>
        sbox_fwd_Result := X"ce";
        null;
      when X"ed" =>
        sbox_fwd_Result := X"55";
        null;
      when X"ee" =>
        sbox_fwd_Result := X"28";
        null;
      when X"ef" =>
        sbox_fwd_Result := X"df";
        null;
      when X"f0" =>
        sbox_fwd_Result := X"8c";
        null;
      when X"f1" =>
        sbox_fwd_Result := X"a1";
        null;
      when X"f2" =>
        sbox_fwd_Result := X"89";
        null;
      when X"f3" =>
        sbox_fwd_Result := X"0d";
        null;
      when X"f4" =>
        sbox_fwd_Result := X"bf";
        null;
      when X"f5" =>
        sbox_fwd_Result := X"e6";
        null;
      when X"f6" =>
        sbox_fwd_Result := X"42";
        null;
      when X"f7" =>
        sbox_fwd_Result := X"68";
        null;
      when X"f8" =>
        sbox_fwd_Result := X"41";
        null;
      when X"f9" =>
        sbox_fwd_Result := X"99";
        null;
      when X"fa" =>
        sbox_fwd_Result := X"2d";
        null;
      when X"fb" =>
        sbox_fwd_Result := X"0f";
        null;
      when X"fc" =>
        sbox_fwd_Result := X"b0";
        null;
      when X"fd" =>
        sbox_fwd_Result := X"54";
        null;
      when X"fe" =>
        sbox_fwd_Result := X"bb";
        null;
      when X"ff" =>
        sbox_fwd_Result := X"16";
        null;
      when others =>
        sbox_fwd_Result := X"00";
        null;
    end case;
    return sbox_fwd_Result;
  end function;
  
  -- Generated from function sbox_inv at ../../duts/aegis_aes/aegis_aes.sv:96
  function sbox_inv (
    v : unsigned(7 downto 0)
  ) 
  return unsigned is
    variable sbox_inv_Result : unsigned(7 downto 0);
  begin
    case v is
      when X"00" =>
        sbox_inv_Result := X"52";
        null;
      when X"01" =>
        sbox_inv_Result := X"09";
        null;
      when X"02" =>
        sbox_inv_Result := X"6a";
        null;
      when X"03" =>
        sbox_inv_Result := X"d5";
        null;
      when X"04" =>
        sbox_inv_Result := X"30";
        null;
      when X"05" =>
        sbox_inv_Result := X"36";
        null;
      when X"06" =>
        sbox_inv_Result := X"a5";
        null;
      when X"07" =>
        sbox_inv_Result := X"38";
        null;
      when X"08" =>
        sbox_inv_Result := X"bf";
        null;
      when X"09" =>
        sbox_inv_Result := X"40";
        null;
      when X"0a" =>
        sbox_inv_Result := X"a3";
        null;
      when X"0b" =>
        sbox_inv_Result := X"9e";
        null;
      when X"0c" =>
        sbox_inv_Result := X"81";
        null;
      when X"0d" =>
        sbox_inv_Result := X"f3";
        null;
      when X"0e" =>
        sbox_inv_Result := X"d7";
        null;
      when X"0f" =>
        sbox_inv_Result := X"fb";
        null;
      when X"10" =>
        sbox_inv_Result := X"7c";
        null;
      when X"11" =>
        sbox_inv_Result := X"e3";
        null;
      when X"12" =>
        sbox_inv_Result := X"39";
        null;
      when X"13" =>
        sbox_inv_Result := X"82";
        null;
      when X"14" =>
        sbox_inv_Result := X"9b";
        null;
      when X"15" =>
        sbox_inv_Result := X"2f";
        null;
      when X"16" =>
        sbox_inv_Result := X"ff";
        null;
      when X"17" =>
        sbox_inv_Result := X"87";
        null;
      when X"18" =>
        sbox_inv_Result := X"34";
        null;
      when X"19" =>
        sbox_inv_Result := X"8e";
        null;
      when X"1a" =>
        sbox_inv_Result := X"43";
        null;
      when X"1b" =>
        sbox_inv_Result := X"44";
        null;
      when X"1c" =>
        sbox_inv_Result := X"c4";
        null;
      when X"1d" =>
        sbox_inv_Result := X"de";
        null;
      when X"1e" =>
        sbox_inv_Result := X"e9";
        null;
      when X"1f" =>
        sbox_inv_Result := X"cb";
        null;
      when X"20" =>
        sbox_inv_Result := X"54";
        null;
      when X"21" =>
        sbox_inv_Result := X"7b";
        null;
      when X"22" =>
        sbox_inv_Result := X"94";
        null;
      when X"23" =>
        sbox_inv_Result := X"32";
        null;
      when X"24" =>
        sbox_inv_Result := X"a6";
        null;
      when X"25" =>
        sbox_inv_Result := X"c2";
        null;
      when X"26" =>
        sbox_inv_Result := X"23";
        null;
      when X"27" =>
        sbox_inv_Result := X"3d";
        null;
      when X"28" =>
        sbox_inv_Result := X"ee";
        null;
      when X"29" =>
        sbox_inv_Result := X"4c";
        null;
      when X"2a" =>
        sbox_inv_Result := X"95";
        null;
      when X"2b" =>
        sbox_inv_Result := X"0b";
        null;
      when X"2c" =>
        sbox_inv_Result := X"42";
        null;
      when X"2d" =>
        sbox_inv_Result := X"fa";
        null;
      when X"2e" =>
        sbox_inv_Result := X"c3";
        null;
      when X"2f" =>
        sbox_inv_Result := X"4e";
        null;
      when X"30" =>
        sbox_inv_Result := X"08";
        null;
      when X"31" =>
        sbox_inv_Result := X"2e";
        null;
      when X"32" =>
        sbox_inv_Result := X"a1";
        null;
      when X"33" =>
        sbox_inv_Result := X"66";
        null;
      when X"34" =>
        sbox_inv_Result := X"28";
        null;
      when X"35" =>
        sbox_inv_Result := X"d9";
        null;
      when X"36" =>
        sbox_inv_Result := X"24";
        null;
      when X"37" =>
        sbox_inv_Result := X"b2";
        null;
      when X"38" =>
        sbox_inv_Result := X"76";
        null;
      when X"39" =>
        sbox_inv_Result := X"5b";
        null;
      when X"3a" =>
        sbox_inv_Result := X"a2";
        null;
      when X"3b" =>
        sbox_inv_Result := X"49";
        null;
      when X"3c" =>
        sbox_inv_Result := X"6d";
        null;
      when X"3d" =>
        sbox_inv_Result := X"8b";
        null;
      when X"3e" =>
        sbox_inv_Result := X"d1";
        null;
      when X"3f" =>
        sbox_inv_Result := X"25";
        null;
      when X"40" =>
        sbox_inv_Result := X"72";
        null;
      when X"41" =>
        sbox_inv_Result := X"f8";
        null;
      when X"42" =>
        sbox_inv_Result := X"f6";
        null;
      when X"43" =>
        sbox_inv_Result := X"64";
        null;
      when X"44" =>
        sbox_inv_Result := X"86";
        null;
      when X"45" =>
        sbox_inv_Result := X"68";
        null;
      when X"46" =>
        sbox_inv_Result := X"98";
        null;
      when X"47" =>
        sbox_inv_Result := X"16";
        null;
      when X"48" =>
        sbox_inv_Result := X"d4";
        null;
      when X"49" =>
        sbox_inv_Result := X"a4";
        null;
      when X"4a" =>
        sbox_inv_Result := X"5c";
        null;
      when X"4b" =>
        sbox_inv_Result := X"cc";
        null;
      when X"4c" =>
        sbox_inv_Result := X"5d";
        null;
      when X"4d" =>
        sbox_inv_Result := X"65";
        null;
      when X"4e" =>
        sbox_inv_Result := X"b6";
        null;
      when X"4f" =>
        sbox_inv_Result := X"92";
        null;
      when X"50" =>
        sbox_inv_Result := X"6c";
        null;
      when X"51" =>
        sbox_inv_Result := X"70";
        null;
      when X"52" =>
        sbox_inv_Result := X"48";
        null;
      when X"53" =>
        sbox_inv_Result := X"50";
        null;
      when X"54" =>
        sbox_inv_Result := X"fd";
        null;
      when X"55" =>
        sbox_inv_Result := X"ed";
        null;
      when X"56" =>
        sbox_inv_Result := X"b9";
        null;
      when X"57" =>
        sbox_inv_Result := X"da";
        null;
      when X"58" =>
        sbox_inv_Result := X"5e";
        null;
      when X"59" =>
        sbox_inv_Result := X"15";
        null;
      when X"5a" =>
        sbox_inv_Result := X"46";
        null;
      when X"5b" =>
        sbox_inv_Result := X"57";
        null;
      when X"5c" =>
        sbox_inv_Result := X"a7";
        null;
      when X"5d" =>
        sbox_inv_Result := X"8d";
        null;
      when X"5e" =>
        sbox_inv_Result := X"9d";
        null;
      when X"5f" =>
        sbox_inv_Result := X"84";
        null;
      when X"60" =>
        sbox_inv_Result := X"90";
        null;
      when X"61" =>
        sbox_inv_Result := X"d8";
        null;
      when X"62" =>
        sbox_inv_Result := X"ab";
        null;
      when X"63" =>
        sbox_inv_Result := X"00";
        null;
      when X"64" =>
        sbox_inv_Result := X"8c";
        null;
      when X"65" =>
        sbox_inv_Result := X"bc";
        null;
      when X"66" =>
        sbox_inv_Result := X"d3";
        null;
      when X"67" =>
        sbox_inv_Result := X"0a";
        null;
      when X"68" =>
        sbox_inv_Result := X"f7";
        null;
      when X"69" =>
        sbox_inv_Result := X"e4";
        null;
      when X"6a" =>
        sbox_inv_Result := X"58";
        null;
      when X"6b" =>
        sbox_inv_Result := X"05";
        null;
      when X"6c" =>
        sbox_inv_Result := X"b8";
        null;
      when X"6d" =>
        sbox_inv_Result := X"b3";
        null;
      when X"6e" =>
        sbox_inv_Result := X"45";
        null;
      when X"6f" =>
        sbox_inv_Result := X"06";
        null;
      when X"70" =>
        sbox_inv_Result := X"d0";
        null;
      when X"71" =>
        sbox_inv_Result := X"2c";
        null;
      when X"72" =>
        sbox_inv_Result := X"1e";
        null;
      when X"73" =>
        sbox_inv_Result := X"8f";
        null;
      when X"74" =>
        sbox_inv_Result := X"ca";
        null;
      when X"75" =>
        sbox_inv_Result := X"3f";
        null;
      when X"76" =>
        sbox_inv_Result := X"0f";
        null;
      when X"77" =>
        sbox_inv_Result := X"02";
        null;
      when X"78" =>
        sbox_inv_Result := X"c1";
        null;
      when X"79" =>
        sbox_inv_Result := X"af";
        null;
      when X"7a" =>
        sbox_inv_Result := X"bd";
        null;
      when X"7b" =>
        sbox_inv_Result := X"03";
        null;
      when X"7c" =>
        sbox_inv_Result := X"01";
        null;
      when X"7d" =>
        sbox_inv_Result := X"13";
        null;
      when X"7e" =>
        sbox_inv_Result := X"8a";
        null;
      when X"7f" =>
        sbox_inv_Result := X"6b";
        null;
      when X"80" =>
        sbox_inv_Result := X"3a";
        null;
      when X"81" =>
        sbox_inv_Result := X"91";
        null;
      when X"82" =>
        sbox_inv_Result := X"11";
        null;
      when X"83" =>
        sbox_inv_Result := X"41";
        null;
      when X"84" =>
        sbox_inv_Result := X"4f";
        null;
      when X"85" =>
        sbox_inv_Result := X"67";
        null;
      when X"86" =>
        sbox_inv_Result := X"dc";
        null;
      when X"87" =>
        sbox_inv_Result := X"ea";
        null;
      when X"88" =>
        sbox_inv_Result := X"97";
        null;
      when X"89" =>
        sbox_inv_Result := X"f2";
        null;
      when X"8a" =>
        sbox_inv_Result := X"cf";
        null;
      when X"8b" =>
        sbox_inv_Result := X"ce";
        null;
      when X"8c" =>
        sbox_inv_Result := X"f0";
        null;
      when X"8d" =>
        sbox_inv_Result := X"b4";
        null;
      when X"8e" =>
        sbox_inv_Result := X"e6";
        null;
      when X"8f" =>
        sbox_inv_Result := X"73";
        null;
      when X"90" =>
        sbox_inv_Result := X"96";
        null;
      when X"91" =>
        sbox_inv_Result := X"ac";
        null;
      when X"92" =>
        sbox_inv_Result := X"74";
        null;
      when X"93" =>
        sbox_inv_Result := X"22";
        null;
      when X"94" =>
        sbox_inv_Result := X"e7";
        null;
      when X"95" =>
        sbox_inv_Result := X"ad";
        null;
      when X"96" =>
        sbox_inv_Result := X"35";
        null;
      when X"97" =>
        sbox_inv_Result := X"85";
        null;
      when X"98" =>
        sbox_inv_Result := X"e2";
        null;
      when X"99" =>
        sbox_inv_Result := X"f9";
        null;
      when X"9a" =>
        sbox_inv_Result := X"37";
        null;
      when X"9b" =>
        sbox_inv_Result := X"e8";
        null;
      when X"9c" =>
        sbox_inv_Result := X"1c";
        null;
      when X"9d" =>
        sbox_inv_Result := X"75";
        null;
      when X"9e" =>
        sbox_inv_Result := X"df";
        null;
      when X"9f" =>
        sbox_inv_Result := X"6e";
        null;
      when X"a0" =>
        sbox_inv_Result := X"47";
        null;
      when X"a1" =>
        sbox_inv_Result := X"f1";
        null;
      when X"a2" =>
        sbox_inv_Result := X"1a";
        null;
      when X"a3" =>
        sbox_inv_Result := X"71";
        null;
      when X"a4" =>
        sbox_inv_Result := X"1d";
        null;
      when X"a5" =>
        sbox_inv_Result := X"29";
        null;
      when X"a6" =>
        sbox_inv_Result := X"c5";
        null;
      when X"a7" =>
        sbox_inv_Result := X"89";
        null;
      when X"a8" =>
        sbox_inv_Result := X"6f";
        null;
      when X"a9" =>
        sbox_inv_Result := X"b7";
        null;
      when X"aa" =>
        sbox_inv_Result := X"62";
        null;
      when X"ab" =>
        sbox_inv_Result := X"0e";
        null;
      when X"ac" =>
        sbox_inv_Result := X"aa";
        null;
      when X"ad" =>
        sbox_inv_Result := X"18";
        null;
      when X"ae" =>
        sbox_inv_Result := X"be";
        null;
      when X"af" =>
        sbox_inv_Result := X"1b";
        null;
      when X"b0" =>
        sbox_inv_Result := X"fc";
        null;
      when X"b1" =>
        sbox_inv_Result := X"56";
        null;
      when X"b2" =>
        sbox_inv_Result := X"3e";
        null;
      when X"b3" =>
        sbox_inv_Result := X"4b";
        null;
      when X"b4" =>
        sbox_inv_Result := X"c6";
        null;
      when X"b5" =>
        sbox_inv_Result := X"d2";
        null;
      when X"b6" =>
        sbox_inv_Result := X"79";
        null;
      when X"b7" =>
        sbox_inv_Result := X"20";
        null;
      when X"b8" =>
        sbox_inv_Result := X"9a";
        null;
      when X"b9" =>
        sbox_inv_Result := X"db";
        null;
      when X"ba" =>
        sbox_inv_Result := X"c0";
        null;
      when X"bb" =>
        sbox_inv_Result := X"fe";
        null;
      when X"bc" =>
        sbox_inv_Result := X"78";
        null;
      when X"bd" =>
        sbox_inv_Result := X"cd";
        null;
      when X"be" =>
        sbox_inv_Result := X"5a";
        null;
      when X"bf" =>
        sbox_inv_Result := X"f4";
        null;
      when X"c0" =>
        sbox_inv_Result := X"1f";
        null;
      when X"c1" =>
        sbox_inv_Result := X"dd";
        null;
      when X"c2" =>
        sbox_inv_Result := X"a8";
        null;
      when X"c3" =>
        sbox_inv_Result := X"33";
        null;
      when X"c4" =>
        sbox_inv_Result := X"88";
        null;
      when X"c5" =>
        sbox_inv_Result := X"07";
        null;
      when X"c6" =>
        sbox_inv_Result := X"c7";
        null;
      when X"c7" =>
        sbox_inv_Result := X"31";
        null;
      when X"c8" =>
        sbox_inv_Result := X"b1";
        null;
      when X"c9" =>
        sbox_inv_Result := X"12";
        null;
      when X"ca" =>
        sbox_inv_Result := X"10";
        null;
      when X"cb" =>
        sbox_inv_Result := X"59";
        null;
      when X"cc" =>
        sbox_inv_Result := X"27";
        null;
      when X"cd" =>
        sbox_inv_Result := X"80";
        null;
      when X"ce" =>
        sbox_inv_Result := X"ec";
        null;
      when X"cf" =>
        sbox_inv_Result := X"5f";
        null;
      when X"d0" =>
        sbox_inv_Result := X"60";
        null;
      when X"d1" =>
        sbox_inv_Result := X"51";
        null;
      when X"d2" =>
        sbox_inv_Result := X"7f";
        null;
      when X"d3" =>
        sbox_inv_Result := X"a9";
        null;
      when X"d4" =>
        sbox_inv_Result := X"19";
        null;
      when X"d5" =>
        sbox_inv_Result := X"b5";
        null;
      when X"d6" =>
        sbox_inv_Result := X"4a";
        null;
      when X"d7" =>
        sbox_inv_Result := X"0d";
        null;
      when X"d8" =>
        sbox_inv_Result := X"2d";
        null;
      when X"d9" =>
        sbox_inv_Result := X"e5";
        null;
      when X"da" =>
        sbox_inv_Result := X"7a";
        null;
      when X"db" =>
        sbox_inv_Result := X"9f";
        null;
      when X"dc" =>
        sbox_inv_Result := X"93";
        null;
      when X"dd" =>
        sbox_inv_Result := X"c9";
        null;
      when X"de" =>
        sbox_inv_Result := X"9c";
        null;
      when X"df" =>
        sbox_inv_Result := X"ef";
        null;
      when X"e0" =>
        sbox_inv_Result := X"a0";
        null;
      when X"e1" =>
        sbox_inv_Result := X"e0";
        null;
      when X"e2" =>
        sbox_inv_Result := X"3b";
        null;
      when X"e3" =>
        sbox_inv_Result := X"4d";
        null;
      when X"e4" =>
        sbox_inv_Result := X"ae";
        null;
      when X"e5" =>
        sbox_inv_Result := X"2a";
        null;
      when X"e6" =>
        sbox_inv_Result := X"f5";
        null;
      when X"e7" =>
        sbox_inv_Result := X"b0";
        null;
      when X"e8" =>
        sbox_inv_Result := X"c8";
        null;
      when X"e9" =>
        sbox_inv_Result := X"eb";
        null;
      when X"ea" =>
        sbox_inv_Result := X"bb";
        null;
      when X"eb" =>
        sbox_inv_Result := X"3c";
        null;
      when X"ec" =>
        sbox_inv_Result := X"83";
        null;
      when X"ed" =>
        sbox_inv_Result := X"53";
        null;
      when X"ee" =>
        sbox_inv_Result := X"99";
        null;
      when X"ef" =>
        sbox_inv_Result := X"61";
        null;
      when X"f0" =>
        sbox_inv_Result := X"17";
        null;
      when X"f1" =>
        sbox_inv_Result := X"2b";
        null;
      when X"f2" =>
        sbox_inv_Result := X"04";
        null;
      when X"f3" =>
        sbox_inv_Result := X"7e";
        null;
      when X"f4" =>
        sbox_inv_Result := X"ba";
        null;
      when X"f5" =>
        sbox_inv_Result := X"77";
        null;
      when X"f6" =>
        sbox_inv_Result := X"d6";
        null;
      when X"f7" =>
        sbox_inv_Result := X"26";
        null;
      when X"f8" =>
        sbox_inv_Result := X"e1";
        null;
      when X"f9" =>
        sbox_inv_Result := X"69";
        null;
      when X"fa" =>
        sbox_inv_Result := X"14";
        null;
      when X"fb" =>
        sbox_inv_Result := X"63";
        null;
      when X"fc" =>
        sbox_inv_Result := X"55";
        null;
      when X"fd" =>
        sbox_inv_Result := X"21";
        null;
      when X"fe" =>
        sbox_inv_Result := X"0c";
        null;
      when X"ff" =>
        sbox_inv_Result := X"7d";
        null;
      when others =>
        sbox_inv_Result := X"00";
        null;
    end case;
    return sbox_inv_Result;
  end function;
  
  -- Generated from function shift_rows_fwd at ../../duts/aegis_aes/aegis_aes.sv:222
  function shift_rows_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable shift_rows_fwd_Result : unsigned(127 downto 0);
    variable r : unsigned(127 downto 0);
  begin
    r(24 + 7 downto 24) := s(24 + 7 downto 24);
    r(56 + 7 downto 56) := s(56 + 7 downto 56);
    r(88 + 7 downto 88) := s(88 + 7 downto 88);
    r(120 + 7 downto 120) := s(120 + 7 downto 120);
    r(16 + 7 downto 16) := s(48 + 7 downto 48);
    r(48 + 7 downto 48) := s(80 + 7 downto 80);
    r(80 + 7 downto 80) := s(112 + 7 downto 112);
    r(112 + 7 downto 112) := s(16 + 7 downto 16);
    r(8 + 7 downto 8) := s(72 + 7 downto 72);
    r(40 + 7 downto 40) := s(104 + 7 downto 104);
    r(72 + 7 downto 72) := s(8 + 7 downto 8);
    r(104 + 7 downto 104) := s(40 + 7 downto 40);
    r(0 + 7 downto 0) := s(96 + 7 downto 96);
    r(32 + 7 downto 32) := s(0 + 7 downto 0);
    r(64 + 7 downto 64) := s(32 + 7 downto 32);
    r(96 + 7 downto 96) := s(64 + 7 downto 64);
    shift_rows_fwd_Result := r;
    null;
    return shift_rows_fwd_Result;
  end function;
  
  -- Generated from function shift_rows_inv at ../../duts/aegis_aes/aegis_aes.sv:235
  function shift_rows_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable shift_rows_inv_Result : unsigned(127 downto 0);
    variable r : unsigned(127 downto 0);
  begin
    r(24 + 7 downto 24) := s(24 + 7 downto 24);
    r(56 + 7 downto 56) := s(56 + 7 downto 56);
    r(88 + 7 downto 88) := s(88 + 7 downto 88);
    r(120 + 7 downto 120) := s(120 + 7 downto 120);
    r(16 + 7 downto 16) := s(112 + 7 downto 112);
    r(48 + 7 downto 48) := s(16 + 7 downto 16);
    r(80 + 7 downto 80) := s(48 + 7 downto 48);
    r(112 + 7 downto 112) := s(80 + 7 downto 80);
    r(8 + 7 downto 8) := s(72 + 7 downto 72);
    r(40 + 7 downto 40) := s(104 + 7 downto 104);
    r(72 + 7 downto 72) := s(8 + 7 downto 8);
    r(104 + 7 downto 104) := s(40 + 7 downto 40);
    r(0 + 7 downto 0) := s(32 + 7 downto 32);
    r(32 + 7 downto 32) := s(64 + 7 downto 64);
    r(64 + 7 downto 64) := s(96 + 7 downto 96);
    r(96 + 7 downto 96) := s(0 + 7 downto 0);
    shift_rows_inv_Result := r;
    null;
    return shift_rows_inv_Result;
  end function;
  
  -- Generated from function sub_bytes_fwd at ../../duts/aegis_aes/aegis_aes.sv:196
  function sub_bytes_fwd (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable sub_bytes_fwd_Result : unsigned(127 downto 0);
    variable r : unsigned(127 downto 0);
  begin
    r(0 + 7 downto 0) := sbox_fwd(s(0 + 7 downto 0));
    r(8 + 7 downto 8) := sbox_fwd(s(8 + 7 downto 8));
    r(16 + 7 downto 16) := sbox_fwd(s(16 + 7 downto 16));
    r(24 + 7 downto 24) := sbox_fwd(s(24 + 7 downto 24));
    r(32 + 7 downto 32) := sbox_fwd(s(32 + 7 downto 32));
    r(40 + 7 downto 40) := sbox_fwd(s(40 + 7 downto 40));
    r(48 + 7 downto 48) := sbox_fwd(s(48 + 7 downto 48));
    r(56 + 7 downto 56) := sbox_fwd(s(56 + 7 downto 56));
    r(64 + 7 downto 64) := sbox_fwd(s(64 + 7 downto 64));
    r(72 + 7 downto 72) := sbox_fwd(s(72 + 7 downto 72));
    r(80 + 7 downto 80) := sbox_fwd(s(80 + 7 downto 80));
    r(88 + 7 downto 88) := sbox_fwd(s(88 + 7 downto 88));
    r(96 + 7 downto 96) := sbox_fwd(s(96 + 7 downto 96));
    r(104 + 7 downto 104) := sbox_fwd(s(104 + 7 downto 104));
    r(112 + 7 downto 112) := sbox_fwd(s(112 + 7 downto 112));
    r(120 + 7 downto 120) := sbox_fwd(s(120 + 7 downto 120));
    sub_bytes_fwd_Result := r;
    null;
    return sub_bytes_fwd_Result;
  end function;
  
  -- Generated from function sub_bytes_inv at ../../duts/aegis_aes/aegis_aes.sv:209
  function sub_bytes_inv (
    s : unsigned(127 downto 0)
  ) 
  return unsigned is
    variable sub_bytes_inv_Result : unsigned(127 downto 0);
    variable r : unsigned(127 downto 0);
  begin
    r(0 + 7 downto 0) := sbox_inv(s(0 + 7 downto 0));
    r(8 + 7 downto 8) := sbox_inv(s(8 + 7 downto 8));
    r(16 + 7 downto 16) := sbox_inv(s(16 + 7 downto 16));
    r(24 + 7 downto 24) := sbox_inv(s(24 + 7 downto 24));
    r(32 + 7 downto 32) := sbox_inv(s(32 + 7 downto 32));
    r(40 + 7 downto 40) := sbox_inv(s(40 + 7 downto 40));
    r(48 + 7 downto 48) := sbox_inv(s(48 + 7 downto 48));
    r(56 + 7 downto 56) := sbox_inv(s(56 + 7 downto 56));
    r(64 + 7 downto 64) := sbox_inv(s(64 + 7 downto 64));
    r(72 + 7 downto 72) := sbox_inv(s(72 + 7 downto 72));
    r(80 + 7 downto 80) := sbox_inv(s(80 + 7 downto 80));
    r(88 + 7 downto 88) := sbox_inv(s(88 + 7 downto 88));
    r(96 + 7 downto 96) := sbox_inv(s(96 + 7 downto 96));
    r(104 + 7 downto 104) := sbox_inv(s(104 + 7 downto 104));
    r(112 + 7 downto 112) := sbox_inv(s(112 + 7 downto 112));
    r(120 + 7 downto 120) := sbox_inv(s(120 + 7 downto 120));
    sub_bytes_inv_Result := r;
    null;
    return sub_bytes_inv_Result;
  end function;
  
  -- Generated from function sub_word at ../../duts/aegis_aes/aegis_aes.sv:178
  function sub_word (
    w : unsigned(31 downto 0)
  ) 
  return unsigned is
    variable sub_word_Result : unsigned(31 downto 0);
  begin
    sub_word_Result := sbox_fwd(w(24 + 7 downto 24)) & sbox_fwd(w(16 + 7 downto 16)) & sbox_fwd(w(8 + 7 downto 8)) & sbox_fwd(w(0 + 7 downto 0));
    null;
    return sub_word_Result;
  end function;
  
  -- Generated from function xtime at ../../duts/aegis_aes/aegis_aes.sv:166
  function xtime (
    b : unsigned(7 downto 0)
  ) 
  return unsigned is
    variable xtime_Result : unsigned(7 downto 0);
  begin
    xtime_Result := b(6) & b(5) & b(4) & (b(3) xor b(7)) & (b(2) xor b(7)) & b(1) & (b(0) xor b(7)) & b(7);
    null;
    return xtime_Result;
  end function;
  
  -- Generated from function xtime4 at ../../duts/aegis_aes/aegis_aes.sv:170
  function xtime4 (
    b : unsigned(7 downto 0)
  ) 
  return unsigned is
    variable xtime4_Result : unsigned(7 downto 0);
  begin
    xtime4_Result := xtime(xtime(b));
    null;
    return xtime4_Result;
  end function;
  
  function Boolean_To_Logic(B : Boolean) return std_logic is
  begin
    if B then
      return '1';
    else
      return '0';
    end if;
  end function;
begin
  tl_d_valid_o <= tl_rvalid;
  tl_d_data_o <= tl_rdata;
  tl_d_source_o <= tl_source_q;
  tl_d_error_o <= tl_err;
  
  sv_and_ivl_23: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => intr_o,
      a => intr_state_q & intr_enable_q
    );
  
  sv_or_ivl_34: entity sv2vhdl.sv_or(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => status_idle,
      a => tmp_ivl_28 & tmp_ivl_32
    );
  status_output_valid <= output_valid_q;
  status_input_ready <= input_ready_q;
  
  sv_and_ivl_48: entity sv2vhdl.sv_and(behavioral)
    generic map (
      n => 2
    )
    port map (
      y => round_finishing,
      a => tmp_ivl_42 & tmp_ivl_46
    );
  tmp_ivl_2 <= tmp_ivl_0 & tl_a_mask_i & tl_a_size_i & tl_d_ready_i;
  sig_unused_mask <= Reduce_AND(std_logic_vector(tmp_ivl_2));
  tl_d_opcode_o <= tmp_ivl_10 when rd_pending_q = '1' else tmp_ivl_12;
  tmp_ivl_28 <= '1' when fsm_q = tmp_ivl_26 else '0';
  tmp_ivl_32 <= '1' when fsm_q = tmp_ivl_30 else '0';
  tmp_ivl_42 <= '1' when fsm_q = tmp_ivl_40 else '0';
  tmp_ivl_46 <= '1' when round_ctr_q = tmp_ivl_44 else '0';
  tmp_ivl_0 <= '0';
  tmp_ivl_10 <= "001";
  tmp_ivl_12 <= "000";
  tmp_ivl_26 <= "000";
  tmp_ivl_30 <= "100";
  tmp_ivl_40 <= "011";
  tmp_ivl_44 <= X"a";
  alert_o <= '0';
  tl_a_ready_o <= '1';
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:359)
  process (tl_a_valid_i, tl_a_opcode_i, tl_a_address_i, tl_a_data_i) is
  begin
    tl_wr_en <= Boolean_To_Logic((tl_a_valid_i = '1') and (tl_a_opcode_i = "000"));
    tl_rd_en <= Boolean_To_Logic((tl_a_valid_i = '1') and (tl_a_opcode_i = "100"));
    tl_addr <= tl_a_address_i(0 + 7 downto 0);
    tl_wdata <= tl_a_data_i;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:366)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      tl_rvalid <= '0';
      tl_rdata <= X"00000000";
      tl_err <= '0';
      tl_source_q <= X"00";
      rd_pending_q <= '0';
    elsif rising_edge(clk_i) then
      tl_rvalid <= tl_a_valid_i;
      tl_source_q <= tl_a_source_i;
      tl_err <= '0';
      rd_pending_q <= tl_rd_en;
      if tl_rd_en = '1' then
        case tl_addr is
          when X"00" =>
            tl_rdata <= X"00000000";
          when X"04" =>
            tl_rdata <= X"00000000";
          when X"08" =>
            tl_rdata <= X"00000000";
          when X"0c" =>
            tl_rdata <= X"00000000";
          when X"10" =>
            tl_rdata <= iv_reg(0);
          when X"14" =>
            tl_rdata <= iv_reg(1);
          when X"18" =>
            tl_rdata <= iv_reg(2);
          when X"1c" =>
            tl_rdata <= iv_reg(3);
          when X"20" =>
            tl_rdata <= X"00000000";
          when X"24" =>
            tl_rdata <= X"00000000";
          when X"28" =>
            tl_rdata <= X"00000000";
          when X"2c" =>
            tl_rdata <= X"00000000";
          when X"30" =>
            tl_rdata <= data_out_reg(0);
          when X"34" =>
            tl_rdata <= data_out_reg(1);
          when X"38" =>
            tl_rdata <= data_out_reg(2);
          when X"3c" =>
            tl_rdata <= data_out_reg(3);
          when X"40" =>
            tl_rdata <= "000000000000000000000000000000" & ctrl_op_q & ctrl_mode_q;
          when X"44" =>
            tl_rdata <= X"00000000";
          when X"48" =>
            tl_rdata <= "00000000000000000000000000000" & status_input_ready & status_output_valid & status_idle;
          when X"4c" =>
            tl_rdata <= "0000000000000000000000000000000" & intr_state_q;
          when X"50" =>
            tl_rdata <= "0000000000000000000000000000000" & intr_enable_q;
          when X"54" =>
            tl_rdata <= X"00000000";
          when others =>
            tl_rdata <= X"00000000";
            tl_err <= '1';
        end case;
      else
        tl_rdata <= X"00000000";
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:413)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      trigger_start <= '0';
      trigger_key_clear <= '0';
      trigger_dout_clear <= '0';
    elsif rising_edge(clk_i) then
      trigger_start <= '0';
      trigger_key_clear <= '0';
      trigger_dout_clear <= '0';
      if (tl_wr_en = '1') and (tl_addr = X"44") then
        trigger_start <= tl_wdata(0);
        trigger_key_clear <= tl_wdata(1);
        trigger_dout_clear <= tl_wdata(2);
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:430)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      key_reg(0) <= X"00000000";
      key_reg(1) <= X"00000000";
      key_reg(2) <= X"00000000";
      key_reg(3) <= X"00000000";
      iv_reg(0) <= X"00000000";
      iv_reg(1) <= X"00000000";
      iv_reg(2) <= X"00000000";
      iv_reg(3) <= X"00000000";
      data_in_reg(0) <= X"00000000";
      data_in_reg(1) <= X"00000000";
      data_in_reg(2) <= X"00000000";
      data_in_reg(3) <= X"00000000";
      ctrl_mode_q <= '0';
      ctrl_op_q <= '0';
    elsif rising_edge(clk_i) then
      if trigger_key_clear = '1' then
        key_reg(0) <= X"00000000";
        key_reg(1) <= X"00000000";
        key_reg(2) <= X"00000000";
        key_reg(3) <= X"00000000";
        iv_reg(0) <= X"00000000";
        iv_reg(1) <= X"00000000";
        iv_reg(2) <= X"00000000";
        iv_reg(3) <= X"00000000";
        data_in_reg(0) <= X"00000000";
        data_in_reg(1) <= X"00000000";
        data_in_reg(2) <= X"00000000";
        data_in_reg(3) <= X"00000000";
      else
        if ((round_finishing = '1') and (ctrl_mode_q = '1')) and ((not ctrl_op_q) = '1') then
          iv_reg(0) <= data_out_next(0);
          iv_reg(1) <= data_out_next(1);
          iv_reg(2) <= data_out_next(2);
          iv_reg(3) <= data_out_next(3);
        else
          if ((round_finishing = '1') and (ctrl_mode_q = '1')) and (ctrl_op_q = '1') then
            iv_reg(0) <= latched_data(0 + 31 downto 0);
            iv_reg(1) <= latched_data(32 + 31 downto 32);
            iv_reg(2) <= latched_data(64 + 31 downto 64);
            iv_reg(3) <= latched_data(96 + 31 downto 96);
          else
            if tl_wr_en = '1' then
              case tl_addr is
                when X"00" =>
                  key_reg(0) <= tl_wdata;
                when X"04" =>
                  key_reg(1) <= tl_wdata;
                when X"08" =>
                  key_reg(2) <= tl_wdata;
                when X"0c" =>
                  key_reg(3) <= tl_wdata;
                when X"10" =>
                  iv_reg(0) <= tl_wdata;
                when X"14" =>
                  iv_reg(1) <= tl_wdata;
                when X"18" =>
                  iv_reg(2) <= tl_wdata;
                when X"1c" =>
                  iv_reg(3) <= tl_wdata;
                when X"20" =>
                  data_in_reg(0) <= tl_wdata;
                when X"24" =>
                  data_in_reg(1) <= tl_wdata;
                when X"28" =>
                  data_in_reg(2) <= tl_wdata;
                when X"2c" =>
                  data_in_reg(3) <= tl_wdata;
                when X"40" =>
                  ctrl_mode_q <= tl_wdata(0);
                  ctrl_op_q <= tl_wdata(1);
                when others =>
                  null;
              end case;
            end if;
          end if;
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:474)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      intr_state_q <= '0';
      intr_enable_q <= '0';
    elsif rising_edge(clk_i) then
      if round_finishing = '1' then
        intr_state_q <= '1';
      end if;
      if ((tl_wr_en = '1') and (tl_addr = X"4c")) and (tl_wdata(0) = '1') then
        intr_state_q <= '0';
      end if;
      if (tl_wr_en = '1') and (tl_addr = X"50") then
        intr_enable_q <= tl_wdata(0);
      end if;
      if ((tl_wr_en = '1') and (tl_addr = X"54")) and (tl_wdata(0) = '1') then
        intr_state_q <= '1';
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:497)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      latched_key <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      latched_data <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      latched_iv <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
    elsif rising_edge(clk_i) then
      if (trigger_start = '1') and ((fsm_q = "000") or (fsm_q = "100")) then
        latched_key <= key_reg(3) & key_reg(2) & key_reg(1) & key_reg(0);
        latched_data <= data_in_reg(3) & data_in_reg(2) & data_in_reg(1) & data_in_reg(0);
        latched_iv <= iv_reg(3) & iv_reg(2) & iv_reg(1) & iv_reg(0);
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:509)
  process (clk_i, rst_ni) is
    variable t : unsigned(31 downto 0);
    variable w0 : unsigned(31 downto 0);
    variable w1 : unsigned(31 downto 0);
    variable w2 : unsigned(31 downto 0);
    variable w3 : unsigned(31 downto 0);
  begin
    if (not rst_ni) = '1' then
      round_key(0) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(1) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(2) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(3) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(4) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(5) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(6) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(7) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(8) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(9) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      round_key(10) <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
      key_exp_done_q <= '0';
      key_exp_ctr_q <= X"0";
      ke_last_w(0) <= X"00000000";
      ke_last_w(1) <= X"00000000";
      ke_last_w(2) <= X"00000000";
      ke_last_w(3) <= X"00000000";
    elsif rising_edge(clk_i) then
      if (fsm_q = "001") and ((not key_exp_done_q) = '1') then
        if key_exp_ctr_q = X"0" then
          round_key(0) <= latched_key;
          ke_last_w(0) <= latched_key(0 + 31 downto 0);
          ke_last_w(1) <= latched_key(32 + 31 downto 32);
          ke_last_w(2) <= latched_key(64 + 31 downto 64);
          ke_last_w(3) <= latched_key(96 + 31 downto 96);
          key_exp_ctr_q <= X"1";
        else
          t := sub_word(rot_word(ke_last_w(3))) xor (get_rcon((key_exp_ctr_q - X"1")) & X"000000");
          w0 := ke_last_w(0) xor t;
          w1 := ke_last_w(1) xor w0;
          w2 := ke_last_w(2) xor w1;
          w3 := ke_last_w(3) xor w2;
          case key_exp_ctr_q is
            when X"1" =>
              round_key(1) <= w3 & w2 & w1 & w0;
            when X"2" =>
              round_key(2) <= w3 & w2 & w1 & w0;
            when X"3" =>
              round_key(3) <= w3 & w2 & w1 & w0;
            when X"4" =>
              round_key(4) <= w3 & w2 & w1 & w0;
            when X"5" =>
              round_key(5) <= w3 & w2 & w1 & w0;
            when X"6" =>
              round_key(6) <= w3 & w2 & w1 & w0;
            when X"7" =>
              round_key(7) <= w3 & w2 & w1 & w0;
            when X"8" =>
              round_key(8) <= w3 & w2 & w1 & w0;
            when X"9" =>
              round_key(9) <= w3 & w2 & w1 & w0;
            when X"a" =>
              round_key(10) <= w3 & w2 & w1 & w0;
            when others =>
              null;
          end case;
          ke_last_w(0) <= w0;
          ke_last_w(1) <= w1;
          ke_last_w(2) <= w2;
          ke_last_w(3) <= w3;
          if key_exp_ctr_q = X"a" then
            key_exp_done_q <= '1';
          else
            key_exp_ctr_q <= key_exp_ctr_q + X"1";
          end if;
        end if;
      end if;
      if (trigger_start = '1') and ((fsm_q = "000") or (fsm_q = "100")) then
        key_exp_done_q <= '0';
        key_exp_ctr_q <= X"0";
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:565)
  process (round_ctr_q, ctrl_op_q, round_key, round_key, round_key, round_key, round_key, round_key, round_key, round_key, round_key, round_key, round_key) is
  begin
    case round_ctr_q is
      when X"0" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(10);
        else
          current_rk <= round_key(0);
        end if;
      when X"1" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(9);
        else
          current_rk <= round_key(1);
        end if;
      when X"2" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(8);
        else
          current_rk <= round_key(2);
        end if;
      when X"3" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(7);
        else
          current_rk <= round_key(3);
        end if;
      when X"4" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(6);
        else
          current_rk <= round_key(4);
        end if;
      when X"5" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(5);
        else
          current_rk <= round_key(5);
        end if;
      when X"6" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(4);
        else
          current_rk <= round_key(6);
        end if;
      when X"7" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(3);
        else
          current_rk <= round_key(7);
        end if;
      when X"8" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(2);
        else
          current_rk <= round_key(8);
        end if;
      when X"9" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(1);
        else
          current_rk <= round_key(9);
        end if;
      when X"a" =>
        if ctrl_op_q = '1' then
          current_rk <= round_key(0);
        else
          current_rk <= round_key(10);
        end if;
      when others =>
        current_rk <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
    end case;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:605)
  process (ctrl_op_q, state_q, current_rk, round_ctr_q) is
  begin
    if (not ctrl_op_q) = '1' then
      state_nxt <= enc_round(state_q, current_rk, Boolean_To_Logic(round_ctr_q = X"a"));
    else
      state_nxt <= dec_round(state_q, current_rk, Boolean_To_Logic(round_ctr_q = X"a"));
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:614)
  process (state_nxt, ctrl_op_q, ctrl_mode_q, latched_iv, round_finishing) is
  begin
    data_out_next(0) <= state_nxt(0 + 31 downto 0);
    data_out_next(1) <= state_nxt(32 + 31 downto 32);
    data_out_next(2) <= state_nxt(64 + 31 downto 64);
    data_out_next(3) <= state_nxt(96 + 31 downto 96);
    if (ctrl_op_q = '1') and (ctrl_mode_q = '1') then
      data_out_next(0) <= state_nxt(0 + 31 downto 0) xor latched_iv(0 + 31 downto 0);
      data_out_next(1) <= state_nxt(32 + 31 downto 32) xor latched_iv(32 + 31 downto 32);
      data_out_next(2) <= state_nxt(64 + 31 downto 64) xor latched_iv(64 + 31 downto 64);
      data_out_next(3) <= state_nxt(96 + 31 downto 96) xor latched_iv(96 + 31 downto 96);
    end if;
    data_out_we <= round_finishing;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:628)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      data_out_reg(0) <= X"00000000";
      data_out_reg(1) <= X"00000000";
      data_out_reg(2) <= X"00000000";
      data_out_reg(3) <= X"00000000";
    elsif rising_edge(clk_i) then
      if trigger_dout_clear = '1' then
        data_out_reg(0) <= X"00000000";
        data_out_reg(1) <= X"00000000";
        data_out_reg(2) <= X"00000000";
        data_out_reg(3) <= X"00000000";
      else
        if data_out_we = '1' then
          data_out_reg(0) <= data_out_next(0);
          data_out_reg(1) <= data_out_next(1);
          data_out_reg(2) <= data_out_next(2);
          data_out_reg(3) <= data_out_next(3);
        end if;
      end if;
    end if;
  end process;
  
  -- Generated from always process in aegis_aes (../../duts/aegis_aes/aegis_aes.sv:641)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      fsm_q <= "000";
      round_ctr_q <= X"0";
      output_valid_q <= '0';
      input_ready_q <= '1';
      state_q <= "00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000";
    elsif rising_edge(clk_i) then
      case fsm_q is
        when "000" =>
          if trigger_start = '1' then
            fsm_q <= "001";
            output_valid_q <= '0';
            input_ready_q <= '0';
            round_ctr_q <= X"0";
          end if;
        when "001" =>
          if key_exp_done_q = '1' then
            fsm_q <= "010";
            round_ctr_q <= X"1";
            if (not ctrl_op_q) = '1' then
              if ctrl_mode_q = '1' then
                state_q <= (latched_data xor latched_iv) xor round_key(0);
              else
                state_q <= latched_data xor round_key(0);
              end if;
            else
              state_q <= latched_data xor round_key(10);
            end if;
          end if;
        when "010" =>
          fsm_q <= "011";
        when "011" =>
          state_q <= state_nxt;
          if round_ctr_q < X"a" then
            round_ctr_q <= round_ctr_q + X"1";
          else
            fsm_q <= "100";
            output_valid_q <= '1';
            input_ready_q <= '1';
          end if;
        when "100" =>
          if trigger_start = '1' then
            fsm_q <= "001";
            output_valid_q <= '0';
            input_ready_q <= '0';
            round_ctr_q <= X"0";
          end if;
        when others =>
          fsm_q <= "000";
      end case;
    end if;
  end process;
end architecture;

