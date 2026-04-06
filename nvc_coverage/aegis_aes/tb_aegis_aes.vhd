-- Auto-generated testbench for aegis_aes NVC coverage
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

entity tb_aegis_aes is
end entity;

architecture test of tb_aegis_aes is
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

begin
  clk <= not clk after 5 ns;

  dut: entity work.aegis_aes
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
      tl_d_error_o => tl_d_error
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

      -- Load key
      tl_write(x"00000010", x"2B7E1516");  -- KEY_0
      tl_write(x"00000014", x"28AED2A6");  -- KEY_1
      tl_write(x"00000018", x"ABF71588");  -- KEY_2
      tl_write(x"0000001C", x"09CF4F3C");  -- KEY_3
      -- Load data
      tl_write(x"00000020", x"3243F6A8");  -- DATA_IN_0
      tl_write(x"00000024", x"885A308D");  -- DATA_IN_1
      tl_write(x"00000028", x"313198A2");  -- DATA_IN_2
      tl_write(x"0000002C", x"E0370734");  -- DATA_IN_3
      -- ECB encrypt
      tl_write(x"00000000", x"00000001");  -- CTRL: mode=ECB, encrypt
      tl_write(x"00000004", x"00000001");  -- TRIGGER
      wait for 5000 ns;
      tl_read(x"00000008");  -- STATUS
      tl_read(x"00000030");  -- DATA_OUT_0
      tl_read(x"00000034");  -- DATA_OUT_1
      tl_read(x"00000038");  -- DATA_OUT_2
      tl_read(x"0000003C");  -- DATA_OUT_3
      -- Decrypt
      tl_write(x"00000000", x"00000002");  -- CTRL: decrypt
      tl_write(x"00000020", x"3925841D");  -- ciphertext
      tl_write(x"00000024", x"02DC09FB");
      tl_write(x"00000028", x"DC118597");
      tl_write(x"0000002C", x"196A0B32");
      tl_write(x"00000004", x"00000001");  -- TRIGGER
      wait for 5000 ns;
      tl_read(x"00000030");
      -- CBC mode
      tl_write(x"00000040", x"00000000");  -- IV_0
      tl_write(x"00000044", x"00000000");  -- IV_1
      tl_write(x"00000048", x"00000000");  -- IV_2
      tl_write(x"0000004C", x"00000000");  -- IV_3
      tl_write(x"00000000", x"00000003");  -- CTRL: CBC encrypt
      tl_write(x"00000004", x"00000001");  -- TRIGGER
      wait for 5000 ns;

    -- Final register scan
    for addr in 0 to 15 loop
      tl_read(std_logic_vector(to_unsigned(addr * 4, 32)));
    end loop;

    wait for 100 ns;
    report "Test complete" severity note;
    std.env.finish;
  end process;

end architecture;
