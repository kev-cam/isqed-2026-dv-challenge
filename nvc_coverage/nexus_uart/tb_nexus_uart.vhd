-- Auto-generated testbench for nexus_uart NVC coverage
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

entity tb_nexus_uart is
end entity;

architecture test of tb_nexus_uart is
  signal clk : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal tl_a_valid : std_logic := '0';
  signal tl_a_ready : std_logic;
  signal tl_a_opcode : unsigned(2 downto 0) := "000";
  signal tl_a_address : unsigned(31 downto 0) := (others => '0');
  signal tl_a_data : unsigned(31 downto 0) := (others => '0');
  signal tl_a_mask : unsigned(3 downto 0) := "1111";
  signal tl_a_source : unsigned(7 downto 0) := (others => '0');
  signal tl_a_size : unsigned(1 downto 0) := "10";
  signal tl_d_valid : std_logic;
  signal tl_d_ready : std_logic := '0';
  signal tl_d_opcode : unsigned(2 downto 0);
  signal tl_d_data : unsigned(31 downto 0);
  signal tl_d_source : unsigned(7 downto 0);
  signal tl_d_error : std_logic;
  signal uart_rx_sig : std_logic := '1';
begin
  clk <= not clk after 5 ns;

  dut: entity work.nexus_uart
    port map (
      clk_i => clk,
      rst_ni => rst_n,
      tl_a_valid_i => tl_a_valid,
      tl_a_ready_o => tl_a_ready,
      tl_a_opcode_i => tl_a_opcode,
      tl_a_address_i => tl_a_address,
      tl_a_data_i => tl_a_data,
      tl_a_mask_i => tl_a_mask,
      tl_a_source_i => tl_a_source,
      tl_a_size_i => tl_a_size,
      tl_d_valid_o => tl_d_valid,
      tl_d_ready_i => tl_d_ready,
      tl_d_opcode_o => tl_d_opcode,
      tl_d_data_o => tl_d_data,
      tl_d_source_o => tl_d_source,
      tl_d_error_o => tl_d_error,
    uart_rx_i => uart_rx_sig
    );

  stim: process
    procedure tl_write(addr : std_logic_vector(31 downto 0);
                       data : std_logic_vector(31 downto 0)) is
    begin
      wait until rising_edge(clk);
      tl_a_valid <= '1';
      tl_a_opcode <= "000";  -- PutFullData
      tl_a_address <= unsigned(addr);
      tl_a_data <= unsigned(data);
      tl_d_ready <= '1';
      wait until rising_edge(clk) and tl_a_ready = '1';
      tl_a_valid <= '0';
      if tl_d_valid /= '1' then
        wait until rising_edge(clk) and tl_d_valid = '1' for 1 us;
      end if;
      wait until rising_edge(clk);
      tl_d_ready <= '0';
    end procedure;

    procedure tl_read(addr : std_logic_vector(31 downto 0)) is
    begin
      wait until rising_edge(clk);
      tl_a_valid <= '1';
      tl_a_opcode <= "100";  -- Get
      tl_a_address <= unsigned(addr);
      tl_d_ready <= '1';
      wait until rising_edge(clk) and tl_a_ready = '1';
      tl_a_valid <= '0';
      if tl_d_valid /= '1' then
        wait until rising_edge(clk) and tl_d_valid = '1' for 1 us;
      end if;
      wait until rising_edge(clk);
      tl_d_ready <= '0';
    end procedure;

  begin
    -- Reset
    rst_n <= '0';
    wait for 50 ns;
    rst_n <= '1';
    wait for 20 ns;

    -- Read all registers (CSR scan)
    for addr in 0 to 63 loop
      tl_read(std_logic_vector(to_unsigned(addr * 4, 32)));
    end loop;

      -- Enable TX+RX, loopback, baud_div=31
      tl_write(x"00000000", x"002C007F");  -- CTRL: tx_en, rx_en, baud=31, loopback
      -- Write bytes to TXDATA
      for i in 0 to 15 loop
        tl_write(x"00000008", std_logic_vector(to_unsigned(i * 17, 32)));
      end loop;
      wait for 50000 ns;  -- let loopback complete
      -- Read RXDATA
      for i in 0 to 15 loop
        tl_read(x"0000000C");
      end loop;
      -- Test interrupts
      tl_write(x"00000018", x"0000007F");  -- INTR_ENABLE all
      tl_write(x"0000001C", x"0000007F");  -- INTR_TEST all
      tl_read(x"00000014");  -- INTR_STATE
      tl_write(x"00000014", x"0000007F");  -- W1C clear
      -- FIFO reset
      tl_write(x"00000010", x"00000C00");  -- tx_rst + rx_rst
      -- Parity modes
      tl_write(x"00000000", x"000C007F");  -- even parity + loopback
      tl_write(x"00000008", x"000000A5");
      wait for 20000 ns;
      tl_write(x"00000000", x"0014007F");  -- odd parity
      tl_write(x"00000008", x"0000005A");
      wait for 20000 ns;
      -- Two stop bits
      tl_write(x"00000000", x"0034007F");  -- 2 stop bits + loopback
      tl_write(x"00000008", x"000000FF");
      wait for 20000 ns;

    -- Final register scan
    for addr in 0 to 15 loop
      tl_read(std_logic_vector(to_unsigned(addr * 4, 32)));
    end loop;

    wait for 100 ns;
    report "Test complete" severity note;
    std.env.finish;
  end process;

end architecture;
