library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;
entity tb_spi_cov is end entity;
architecture test of tb_spi_cov is
  signal clk : std_logic := '0'; signal rst_n : std_logic := '0';
  signal tl_a_valid, tl_a_ready, tl_d_valid, tl_d_ready, tl_d_error : std_logic := '0';
  signal tl_a_opcode, tl_d_opcode : unsigned(2 downto 0) := "000";
  signal tl_a_address, tl_a_data, tl_d_data : unsigned(31 downto 0) := (others => '0');
  signal tl_a_mask : unsigned(3 downto 0) := "1111";
  signal tl_a_source, tl_d_source : unsigned(7 downto 0) := (others => '0');
  signal tl_a_size : unsigned(1 downto 0) := "10";
begin
  clk <= not clk after 5 ns;
  dut: entity work.citadel_spi port map (
    clk_i=>clk, rst_ni=>rst_n, tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address, tl_a_data_i=>tl_a_data,
    tl_a_mask_i=>tl_a_mask, tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready, tl_d_opcode_o=>tl_d_opcode,
    tl_d_data_o=>tl_d_data, tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error,
    miso_i=>'0');
  process begin
    rst_n <= '0'; wait for 50 ns; rst_n <= '1'; wait for 20 ns;
    -- CONFIGOPTS: clkdiv=4, CPOL=0, CPHA=0
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000014"; tl_a_data<=x"00000004";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- CTRL: spien=1
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000000"; tl_a_data<=x"80000001";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- TXDATA: write bytes
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000018"; tl_a_data<=x"000000A5";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000018"; tl_a_data<=x"0000005A";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- COMMAND: TX 2 bytes
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000102";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    wait for 2000 ns;
    -- Read STATUS
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000004"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- Read RXDATA
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"0000001C"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- CPOL=1 CPHA=1
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000014"; tl_a_data<=x"00030004";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000018"; tl_a_data<=x"000000FF";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"0000000C"; tl_a_data<=x"00000101";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    wait for 2000 ns;
    -- Interrupts
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000008"; tl_a_data<=x"00000003";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="000"; tl_a_address<=x"00000024"; tl_a_data<=x"00000003";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000020"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- Error registers
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000010"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    -- Invalid address
    tl_d_ready<='1'; tl_a_valid<='1'; tl_a_opcode<="100"; tl_a_address<=x"00000100"; tl_a_data<=x"00000000";
    wait until rising_edge(clk); wait until rising_edge(clk); tl_a_valid<='0'; wait until rising_edge(clk); tl_d_ready<='0';
    report "SPI coverage done" severity note; std.env.finish;
  end process;
end architecture;
