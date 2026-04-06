library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;
entity tb_cov2 is end entity;
architecture test of tb_cov2 is
  signal clk : std_logic := '0'; signal rst_n : std_logic := '0';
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
    procedure wr(a : unsigned(31 downto 0); d : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1'; tl_a_valid <= '1'; tl_a_opcode <= "000";
      tl_a_address <= a; tl_a_data <= d;
      wait until rising_edge(clk); wait until rising_edge(clk);
      tl_a_valid <= '0'; wait until rising_edge(clk); tl_d_ready <= '0';
    end procedure;
    procedure rd(a : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1'; tl_a_valid <= '1'; tl_a_opcode <= "100";
      tl_a_address <= a; tl_a_data <= x"00000000";
      wait until rising_edge(clk); wait until rising_edge(clk);
      tl_a_valid <= '0'; wait until rising_edge(clk); tl_d_ready <= '0';
    end procedure;
  begin
    rst_n <= '0'; wait for 50 ns; rst_n <= '1'; wait for 20 ns;
    -- Output mode, walking patterns
    wr(x"00000008", x"FFFFFFFF");  -- DIR
    wr(x"00000004", x"AAAA5555");  wr(x"00000004", x"5555AAAA");
    wr(x"00000004", x"FFFFFFFF");  wr(x"00000004", x"00000000");
    rd(x"00000004");
    -- Input mode
    wr(x"00000008", x"00000000");
    gpio_i_sig <= x"DEADBEEF"; wait for 30 ns; rd(x"00000000");
    gpio_i_sig <= x"12345678"; wait for 30 ns; rd(x"00000000");
    -- Rising edge interrupt
    wr(x"00000018", x"FFFFFFFF");
    gpio_i_sig <= x"00000000"; wait for 30 ns;
    gpio_i_sig <= x"FFFFFFFF"; wait for 30 ns;
    rd(x"0000000C"); wr(x"0000000C", x"FFFFFFFF");
    -- Falling edge
    wr(x"00000018", x"00000000"); wr(x"0000001C", x"FFFFFFFF");
    gpio_i_sig <= x"00000000"; wait for 30 ns;
    rd(x"0000000C"); wr(x"0000000C", x"FFFFFFFF"); wr(x"0000001C", x"00000000");
    -- Level high/low
    wr(x"00000020", x"000000FF"); gpio_i_sig <= x"000000FF"; wait for 30 ns;
    rd(x"0000000C"); wr(x"00000020", x"00000000"); wr(x"0000000C", x"FFFFFFFF");
    wr(x"00000024", x"000000FF"); gpio_i_sig <= x"00000000"; wait for 30 ns;
    rd(x"0000000C"); wr(x"00000024", x"00000000"); wr(x"0000000C", x"FFFFFFFF");
    -- INTR_ENABLE + INTR_TEST
    wr(x"00000010", x"FFFFFFFF"); wr(x"00000014", x"FFFFFFFF"); rd(x"0000000C");
    wr(x"0000000C", x"FFFFFFFF"); wr(x"00000010", x"00000000");
    -- Masked writes
    wr(x"00000008", x"FFFFFFFF");
    wr(x"00000028", x"FF00AA55"); wr(x"0000002C", x"00FF5500"); rd(x"00000004");
    report "Coverage test complete" severity note;
    std.env.finish;
  end process;
end architecture;
