-- Push warden_timer NVC coverage to maximum
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;

entity tb_max is end entity;
architecture test of tb_max is
  signal clk : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal tl_a_valid, tl_a_ready, tl_d_valid, tl_d_ready, tl_d_error : std_logic := '0';
  signal tl_a_opcode, tl_d_opcode : unsigned(2 downto 0) := "000";
  signal tl_a_address, tl_a_data, tl_d_data : unsigned(31 downto 0) := (others => '0');
  signal tl_a_mask : unsigned(3 downto 0) := "1111";
  signal tl_a_source, tl_d_source : unsigned(7 downto 0) := (others => '0');
  signal tl_a_size : unsigned(1 downto 0) := "10";
begin
  clk <= not clk after 5 ns;
  dut: entity work.warden_timer port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error);

  process
    procedure tl_op(opcode : unsigned(2 downto 0); addr : unsigned(31 downto 0); data : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1'; tl_a_valid <= '1'; tl_a_opcode <= opcode;
      tl_a_address <= addr; tl_a_data <= data;
      wait until rising_edge(clk); wait until rising_edge(clk);
      tl_a_valid <= '0'; wait until rising_edge(clk); tl_d_ready <= '0';
    end procedure;
    procedure wr(a : unsigned(31 downto 0); d : unsigned(31 downto 0)) is begin tl_op("000", a, d); end procedure;
    procedure rd(a : unsigned(31 downto 0)) is begin tl_op("100", a, x"00000000"); end procedure;
  begin
    rst_n <= '0'; wait for 100 ns; rst_n <= '1'; wait for 50 ns;

    -- Read all regs
    for i in 0 to 15 loop
      rd(to_unsigned(i*4, 32));
    end loop;

    -- Invalid addresses
    rd(x"00000100"); rd(x"00000200"); wr(x"00000100", x"DEADBEEF");

    -- Configure compare value low
    wr(x"00000010", x"00000064");  -- compare = 100
    wr(x"00000014", x"00000000");
    -- Enable timer
    wr(x"00000000", x"00000001");
    -- Wait for timer to expire
    wait for 5000 ns;
    rd(x"00000020");  -- intr_state
    wr(x"00000020", x"FFFFFFFF");  -- W1C
    rd(x"00000008"); rd(x"0000000C");  -- mtime low/high

    -- Larger compare with prescaler
    wr(x"00000000", x"00000003");  -- enable + step
    wr(x"00000010", x"000000FF");
    wait for 10000 ns;
    rd(x"00000020");
    wr(x"00000020", x"FFFFFFFF");

    -- Disable
    wr(x"00000000", x"00000000");

    -- Watchdog setup
    wr(x"00000018", x"00000064");  -- BARK = 100
    wr(x"0000001C", x"000000C8");  -- BITE = 200
    wr(x"00000018", x"00000001");  -- WDOG enable
    wait for 2000 ns;
    rd(x"00000020");
    wr(x"00000020", x"FFFFFFFF");
    -- Pet
    wr(x"00000028", x"00000001");
    wait for 1000 ns;
    -- Let it bark and bite
    wait for 10000 ns;
    rd(x"00000020");

    -- Walking writes on all regs
    for r in 0 to 15 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"AAAAAAAA");
      wr(to_unsigned(r*4, 32), x"55555555");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    -- INTR_TEST per-bit
    for b in 0 to 7 loop
      wr(x"00000028", to_unsigned(2**b, 32));  -- INTR_TEST offset varies
    end loop;

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"01"; rd(x"00000000");
    tl_a_source <= x"00";

    wait for 500 ns;
    report "tb_max done" severity note;
    std.env.finish;
  end process;
end architecture;
