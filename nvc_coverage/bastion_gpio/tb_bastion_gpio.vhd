-- Auto-generated testbench for bastion_gpio NVC coverage
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

entity tb_bastion_gpio is
end entity;

architecture test of tb_bastion_gpio is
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
  signal gpio_i_sig : unsigned(31 downto 0) := (others => '0');
begin
  clk <= not clk after 5 ns;

  dut: entity work.bastion_gpio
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
    gpio_i => gpio_i_sig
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

      -- Set direction to output
      tl_write(x"00000008", x"FFFFFFFF");  -- DIR all output
      tl_write(x"00000004", x"AAAA5555");  -- DATA_OUT
      tl_read(x"00000004");
      -- Input mode
      tl_write(x"00000008", x"00000000");  -- DIR all input
      gpio_i_sig <= x"12345678";
      wait for 50 ns;
      tl_read(x"00000000");  -- DATA_IN
      -- Edge interrupts
      tl_write(x"00000018", x"0000000F");  -- rising edge on pins 0-3
      tl_write(x"0000001C", x"000000F0");  -- falling edge on pins 4-7
      gpio_i_sig <= x"0000000F";  -- rising edges
      wait for 50 ns;
      tl_read(x"0000000C");  -- INTR_STATE
      tl_write(x"0000000C", x"FFFFFFFF");  -- W1C clear
      gpio_i_sig <= x"00000000";  -- falling edges
      wait for 50 ns;
      tl_read(x"0000000C");
      -- Masked writes
      tl_write(x"00000008", x"FFFFFFFF");  -- output mode
      tl_write(x"00000028", x"00FF00AA");  -- MASKED_OUT_LOWER
      tl_write(x"0000002C", x"FF005500");  -- MASKED_OUT_UPPER
      tl_read(x"00000004");
      -- Level interrupts
      tl_write(x"00000020", x"FFFFFFFF");  -- lvlhigh enable
      gpio_i_sig <= x"FFFFFFFF";
      wait for 50 ns;
      tl_read(x"0000000C");

    -- Final register scan
    for addr in 0 to 15 loop
      tl_read(std_logic_vector(to_unsigned(addr * 4, 32)));
    end loop;

    wait for 100 ns;
    report "Test complete" severity note;
    std.env.finish;
  end process;

end architecture;
