-- Full coverage testbench for bastion_gpio — inline TL-UL operations
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;
entity tb_full is end entity;
architecture test of tb_full is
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

  -- Macro-style: each TL-UL op is 3 clock edges inline
  process
  begin
    rst_n <= '0'; wait for 50 ns; rst_n <= '1'; wait for 20 ns;

    -- Output mode: DIR=all output
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000008"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- DATA_OUT patterns
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000004"; tl_a_data<=x"AAAA5555";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000004"; tl_a_data<=x"5555AAAA";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000004"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000004"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Read DATA_OUT
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000004"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Input mode
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000008"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"DEADBEEF"; wait for 40 ns;
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000000"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"00000000"; wait for 40 ns;
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000000"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Rising edge interrupts: enable, trigger, read, clear
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000018"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"FFFFFFFF"; wait for 40 ns;

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Disable rising, enable falling
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000018"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000001C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"00000000"; wait for 40 ns;

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000001C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Level high
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000020"; tl_a_data<=x"000000FF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"000000FF"; wait for 40 ns;

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000020"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Level low
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000024"; tl_a_data<=x"000000FF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    gpio_i_sig <= x"00000000"; wait for 40 ns;

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000024"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- INTR_ENABLE + INTR_TEST
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000010"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000014"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    -- Masked writes (output mode)
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000008"; tl_a_data<=x"FFFFFFFF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000028"; tl_a_data<=x"FF00AA55";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000002C"; tl_a_data<=x"00FF5500";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000004"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';

    report "Coverage test complete" severity note;
    std.env.finish;
  end process;
end architecture;
