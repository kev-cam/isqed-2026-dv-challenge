-- This VHDL was converted from Verilog using the
-- Icarus Verilog VHDL Code Generator 13.0 (devel) (f647ae2cb)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

-- Generated from Verilog module bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:1)
--   ADDR_DATA_IN = 0
--   ADDR_DATA_OUT = 4
--   ADDR_DIR = 8
--   ADDR_INTR_CTRL_EN_FALLING = 28
--   ADDR_INTR_CTRL_EN_LVLHIGH = 32
--   ADDR_INTR_CTRL_EN_LVLLOW = 36
--   ADDR_INTR_CTRL_EN_RISING = 24
--   ADDR_INTR_ENABLE = 16
--   ADDR_INTR_STATE = 12
--   ADDR_INTR_TEST = 20
--   ADDR_MASKED_OUT_LOWER = 40
--   ADDR_MASKED_OUT_UPPER = 44
entity bastion_gpio is
  port (
    alert_o : out std_logic;
    clk_i : in std_logic;
    gpio_i : in unsigned(31 downto 0);
    gpio_o : out unsigned(31 downto 0);
    gpio_oe_o : out unsigned(31 downto 0);
    intr_o : out unsigned(31 downto 0);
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

-- Generated from Verilog module bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:1)
--   ADDR_DATA_IN = 0
--   ADDR_DATA_OUT = 4
--   ADDR_DIR = 8
--   ADDR_INTR_CTRL_EN_FALLING = 28
--   ADDR_INTR_CTRL_EN_LVLHIGH = 32
--   ADDR_INTR_CTRL_EN_LVLLOW = 36
--   ADDR_INTR_CTRL_EN_RISING = 24
--   ADDR_INTR_ENABLE = 16
--   ADDR_INTR_STATE = 12
--   ADDR_INTR_TEST = 20
--   ADDR_MASKED_OUT_LOWER = 40
--   ADDR_MASKED_OUT_UPPER = 44
architecture from_verilog of bastion_gpio is
  signal gpio_o_Reg : unsigned(31 downto 0);
  signal gpio_oe_o_Reg : unsigned(31 downto 0);
  signal intr_o_Reg : unsigned(31 downto 0);
  signal tl_a_ready_o_Reg : std_logic;
  signal tl_d_data_o_Reg : unsigned(31 downto 0);
  signal tl_d_error_o_Reg : std_logic;
  signal tl_d_opcode_o_Reg : unsigned(2 downto 0);
  signal tl_d_source_o_Reg : unsigned(7 downto 0);
  signal tl_d_valid_o_Reg : std_logic;
  signal falling_edge_det : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:55
  signal gpio_sync_prev : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:52
  signal gpio_sync_q1 : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:50
  signal gpio_sync_q2 : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:51
  signal intr_combined : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:61
  signal intr_falling : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:58
  signal intr_lvlhigh : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:59
  signal intr_lvllow : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:60
  signal intr_rising : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:57
  signal intr_state_clr : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:64
  signal intr_state_set : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:63
  signal pending_resp : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:75
  signal reg_data_out : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:40
  signal reg_dir : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:41
  signal reg_intr_ctrl_en_falling : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:46
  signal reg_intr_ctrl_en_lvlhigh : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:47
  signal reg_intr_ctrl_en_lvllow : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:48
  signal reg_intr_ctrl_en_rising : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:45
  signal reg_intr_enable : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:43
  signal reg_intr_state : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:42
  signal reg_intr_test : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:44
  signal resp_data : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:76
  signal resp_error : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:78
  signal resp_is_read : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:79
  signal resp_source : unsigned(7 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:77
  signal rising_edge_det : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:54
  signal tl_addr : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:69
  signal tl_error : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:72
  signal tl_is_read : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:68
  signal tl_is_write : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:67
  signal tl_rdata : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:71
  signal tl_req_valid : std_logic;  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:66
  signal tl_source : unsigned(7 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:73
  signal tl_wdata : unsigned(31 downto 0);  -- Declared at ../../duts/bastion_gpio/bastion_gpio.sv:70
  
  function Boolean_To_Logic(B : Boolean) return std_logic is
  begin
    if B then
      return '1';
    else
      return '0';
    end if;
  end function;
begin
  gpio_o <= gpio_o_Reg;
  gpio_oe_o <= gpio_oe_o_Reg;
  intr_o <= intr_o_Reg;
  tl_a_ready_o <= tl_a_ready_o_Reg;
  tl_d_data_o <= tl_d_data_o_Reg;
  tl_d_error_o <= tl_d_error_o_Reg;
  tl_d_opcode_o <= tl_d_opcode_o_Reg;
  tl_d_source_o <= tl_d_source_o_Reg;
  tl_d_valid_o <= tl_d_valid_o_Reg;
  alert_o <= '0';
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:81)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      gpio_sync_q1 <= X"00000000";
      gpio_sync_q2 <= X"00000000";
    elsif rising_edge(clk_i) then
      gpio_sync_q1 <= gpio_i;
      gpio_sync_q2 <= gpio_sync_q1;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:91)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      gpio_sync_prev <= X"00000000";
    elsif rising_edge(clk_i) then
      gpio_sync_prev <= gpio_sync_q2;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:99)
  process (gpio_sync_q2, gpio_sync_prev) is
  begin
    rising_edge_det <= gpio_sync_q2 and (not gpio_sync_prev);
    falling_edge_det <= (not gpio_sync_q2) and gpio_sync_prev;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:104)
  process (rising_edge_det, reg_intr_ctrl_en_rising, falling_edge_det, reg_intr_ctrl_en_falling, gpio_sync_q2, reg_intr_ctrl_en_lvlhigh, reg_intr_ctrl_en_lvllow) is
  begin
    intr_rising <= rising_edge_det and reg_intr_ctrl_en_rising;
    intr_falling <= falling_edge_det and reg_intr_ctrl_en_falling;
    intr_lvlhigh <= gpio_sync_q2 and reg_intr_ctrl_en_lvlhigh;
    intr_lvllow <= (not gpio_sync_q2) and reg_intr_ctrl_en_lvllow;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:111)
  process (intr_rising, intr_falling, intr_lvlhigh, intr_lvllow) is
  begin
    intr_combined <= ((intr_rising or intr_falling) or intr_lvlhigh) or intr_lvllow;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:115)
  process (intr_combined, reg_intr_test) is
  begin
    intr_state_set <= intr_combined or reg_intr_test;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:119)
  process is
  begin
    tl_req_valid <= tl_a_valid_i and tl_a_ready_o_Reg;
    wait for 0 ns;  -- Read target of blocking assignment (../../duts/bastion_gpio/bastion_gpio.sv:121)
    tl_is_write <= Boolean_To_Logic((tl_req_valid = '1') and ((tl_a_opcode_i = "000") or (tl_a_opcode_i = "001")));
    wait for 0 ns;  -- Read target of blocking assignment (../../duts/bastion_gpio/bastion_gpio.sv:122)
    tl_is_read <= Boolean_To_Logic((tl_req_valid = '1') and (tl_a_opcode_i = "100"));
    tl_addr <= tl_a_address_i(2 + 29 downto 2) & "00";
    tl_wdata <= tl_a_data_i;
    tl_source <= tl_a_source_i;
    wait on tl_a_valid_i, tl_a_ready_o_Reg, tl_a_opcode_i, tl_a_address_i, tl_a_data_i, tl_a_source_i;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:128)
  process (pending_resp, tl_d_ready_i) is
  begin
    tl_a_ready_o_Reg <= (not pending_resp) or tl_d_ready_i;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:132)
  process (tl_addr, gpio_sync_q2, reg_data_out, reg_dir, reg_intr_state, reg_intr_enable, reg_intr_test, reg_intr_ctrl_en_rising, reg_intr_ctrl_en_falling, reg_intr_ctrl_en_lvlhigh, reg_intr_ctrl_en_lvllow) is
  begin
    tl_rdata <= X"00000000";
    tl_error <= '0';
    case tl_addr is
      when X"00000000" =>
        tl_rdata <= gpio_sync_q2;
      when X"00000004" =>
        tl_rdata <= reg_data_out;
      when X"00000008" =>
        tl_rdata <= reg_dir;
      when X"0000000c" =>
        tl_rdata <= reg_intr_state;
      when X"00000010" =>
        tl_rdata <= reg_intr_enable;
      when X"00000014" =>
        tl_rdata <= reg_intr_test;
      when X"00000018" =>
        tl_rdata <= reg_intr_ctrl_en_rising;
      when X"0000001c" =>
        tl_rdata <= reg_intr_ctrl_en_falling;
      when X"00000020" =>
        tl_rdata <= reg_intr_ctrl_en_lvlhigh;
      when X"00000024" =>
        tl_rdata <= reg_intr_ctrl_en_lvllow;
      when X"00000028" =>
        tl_rdata <= X"0000" & reg_data_out(0 + 15 downto 0);
      when X"0000002c" =>
        tl_rdata <= X"0000" & reg_data_out(16 + 15 downto 16);
      when others =>
        tl_rdata <= X"00000000";
    end case;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:179)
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
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:200)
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
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:208)
  process (clk_i, rst_ni) is
    variable i : signed(31 downto 0);
  begin
    if (not rst_ni) = '1' then
      reg_data_out <= X"00000000";
    elsif rising_edge(clk_i) then
      if tl_is_write = '1' then
        case tl_addr is
          when X"00000004" =>
            reg_data_out <= tl_wdata;
          when X"00000028" =>
            i := X"00000000";
            while i < X"00000010" loop
              if tl_wdata(To_Integer((i + X"00000010"))) = '1' then
                reg_data_out(To_Integer(i)) <= tl_wdata(To_Integer(i));
              end if;
              i := i + X"00000001";
            end loop;
          when X"0000002c" =>
            i := X"00000000";
            while i < X"00000010" loop
              if tl_wdata(To_Integer((i + X"00000010"))) = '1' then
                reg_data_out(To_Integer(i + X"00000010")) <= tl_wdata(To_Integer(i));
              end if;
              i := i + X"00000001";
            end loop;
          when others =>
            null;
        end case;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:237)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_dir <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000008") then
        reg_dir <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:245)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_enable <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000010") then
        reg_intr_enable <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:253)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_test <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000014") then
        reg_intr_test <= tl_wdata;
      else
        reg_intr_test <= X"00000000";
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:265)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_ctrl_en_rising <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000018") then
        reg_intr_ctrl_en_rising <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:273)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_ctrl_en_falling <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"0000001c") then
        reg_intr_ctrl_en_falling <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:281)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_ctrl_en_lvlhigh <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000020") then
        reg_intr_ctrl_en_lvlhigh <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:289)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_ctrl_en_lvllow <= X"00000000";
    elsif rising_edge(clk_i) then
      if (tl_is_write = '1') and (tl_addr = X"00000024") then
        reg_intr_ctrl_en_lvllow <= tl_wdata;
      end if;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:297)
  process (clk_i, rst_ni) is
  begin
    if (not rst_ni) = '1' then
      reg_intr_state <= X"00000000";
    elsif rising_edge(clk_i) then
      reg_intr_state <= (reg_intr_state or intr_state_set) and (not intr_state_clr);
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:305)
  process (tl_is_write, tl_addr, tl_wdata) is
  begin
    intr_state_clr <= X"00000000";
    if (tl_is_write = '1') and (tl_addr = X"0000000c") then
      intr_state_clr <= tl_wdata;
    end if;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:312)
  process (reg_intr_state, reg_intr_enable) is
  begin
    intr_o_Reg <= reg_intr_state and reg_intr_enable;
  end process;
  
  -- Generated from always process in bastion_gpio (../../duts/bastion_gpio/bastion_gpio.sv:316)
  process (reg_data_out, reg_dir) is
  begin
    gpio_o_Reg <= reg_data_out;
    gpio_oe_o_Reg <= reg_dir;
  end process;
end architecture;

