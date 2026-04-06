-- Coverage testbench for bastion_gpio
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

entity tb_cov is end entity;
architecture test of tb_cov is
  signal clk : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal tl_a_valid, tl_a_ready, tl_d_valid, tl_d_ready, tl_d_error : std_logic := '0';
  signal tl_a_opcode, tl_d_opcode : unsigned(2 downto 0) := "000";
  signal tl_a_address, tl_a_data, tl_d_data : unsigned(31 downto 0) := (others => '0');
  signal tl_a_mask : unsigned(3 downto 0) := "1111";
  signal tl_a_source, tl_d_source : unsigned(7 downto 0) := (others => '0');
  signal tl_a_size : unsigned(1 downto 0) := "10";
  signal gpio_i_sig : unsigned(31 downto 0) := (others => '0');
begin
  clk <= not clk after 5 ns;

  dut: entity work.bastion_gpio port map (
    clk_i=>clk, rst_ni=>rst_n, tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address, tl_a_data_i=>tl_a_data,
    tl_a_mask_i=>tl_a_mask, tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready, tl_d_opcode_o=>tl_d_opcode,
    tl_d_data_o=>tl_d_data, tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error,
    gpio_i=>gpio_i_sig);

  process
    procedure tl_write(addr : unsigned(31 downto 0); data : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1'; tl_a_valid <= '1'; tl_a_opcode <= "000";
      tl_a_address <= addr; tl_a_data <= data;
      wait until rising_edge(clk);  -- DUT sees request
      wait until rising_edge(clk);  -- DUT responds (d_valid)
      tl_a_valid <= '0';
      wait until rising_edge(clk);
      tl_d_ready <= '0';
    end procedure;

    procedure tl_read(addr : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1'; tl_a_valid <= '1'; tl_a_opcode <= "100";
      tl_a_address <= addr; tl_a_data <= x"00000000";
      wait until rising_edge(clk);
      wait until rising_edge(clk);
      tl_a_valid <= '0';
      wait until rising_edge(clk);
      tl_d_ready <= '0';
    end procedure;

  begin
    rst_n <= '0';
    wait for 50 ns;
    rst_n <= '1';
    wait for 20 ns;

    -- CSR reads
    tl_read(x"00000000");  tl_read(x"00000004");  tl_read(x"00000008");
    tl_read(x"0000000C");  tl_read(x"00000010");

    -- Output mode
    tl_write(x"00000008", x"FFFFFFFF");  -- DIR = all output
    tl_write(x"00000004", x"AAAA5555");  -- DATA_OUT
    tl_read(x"00000004");
    tl_write(x"00000004", x"5555AAAA");
    tl_write(x"00000004", x"FFFFFFFF");
    tl_write(x"00000004", x"00000000");

    -- Input mode + sync
    tl_write(x"00000008", x"00000000");  -- DIR = input
    gpio_i_sig <= x"DEADBEEF";
    wait for 30 ns;
    tl_read(x"00000000");
    gpio_i_sig <= x"12345678";
    wait for 30 ns;
    tl_read(x"00000000");

    -- Rising edge interrupts
    tl_write(x"00000018", x"FFFFFFFF");  -- EN_RISING
    gpio_i_sig <= x"00000000";
    wait for 30 ns;
    gpio_i_sig <= x"FFFFFFFF";  -- rising edges
    wait for 30 ns;
    tl_read(x"0000000C");  -- INTR_STATE
    tl_write(x"0000000C", x"FFFFFFFF");  -- W1C clear
    tl_write(x"00000018", x"00000000");  -- disable rising

    -- Falling edge interrupts
    tl_write(x"0000001C", x"FFFFFFFF");  -- EN_FALLING
    gpio_i_sig <= x"00000000";  -- falling edges
    wait for 30 ns;
    tl_read(x"0000000C");
    tl_write(x"0000000C", x"FFFFFFFF");
    tl_write(x"0000001C", x"00000000");

    -- Level high
    tl_write(x"00000020", x"000000FF");  -- EN_LVLHIGH
    gpio_i_sig <= x"000000FF";
    wait for 30 ns;
    tl_read(x"0000000C");
    tl_write(x"00000020", x"00000000");
    tl_write(x"0000000C", x"FFFFFFFF");

    -- Level low
    tl_write(x"00000024", x"000000FF");  -- EN_LVLLOW
    gpio_i_sig <= x"00000000";
    wait for 30 ns;
    tl_read(x"0000000C");
    tl_write(x"00000024", x"00000000");
    tl_write(x"0000000C", x"FFFFFFFF");

    -- Interrupt enable + intr_o
    tl_write(x"00000010", x"FFFFFFFF");  -- INTR_ENABLE
    tl_write(x"00000014", x"FFFFFFFF");  -- INTR_TEST
    tl_read(x"0000000C");
    tl_write(x"0000000C", x"FFFFFFFF");

    -- Masked writes
    tl_write(x"00000008", x"FFFFFFFF");  -- output
    tl_write(x"00000028", x"FF00AA55");  -- MASKED_OUT_LOWER
    tl_write(x"0000002C", x"00FF5500");  -- MASKED_OUT_UPPER
    tl_read(x"00000004");

    -- Walking patterns
    for i in 0 to 31 loop
      tl_write(x"00000004", to_unsigned(2**i, 32));
    end loop;

    wait for 50 ns;
    report "Coverage test complete" severity note;
    std.env.finish;
  end process;
end architecture;
