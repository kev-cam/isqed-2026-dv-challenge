-- Aggressive I2C NVC TB with host loopback transactions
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
  signal scl_i_sig : std_logic := '1';
  signal sda_i_sig : std_logic := '1';
begin
  clk <= not clk after 5 ns;
  dut: entity work.rampart_i2c port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error,
    scl_i => scl_i_sig, sda_i => sda_i_sig);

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

    -- Read all
    for i in 0 to 18 loop rd(to_unsigned(i*4, 32)); end loop;
    rd(x"00000100"); wr(x"00000100", x"DEADBEEF");

    -- Configure timing for host transactions
    wr(x"0000001C", x"00050005");
    wr(x"00000020", x"00050005");
    wr(x"00000024", x"00050005");
    wr(x"00000028", x"00050005");
    wr(x"0000002C", x"00050005");

    -- Configure target with matching address
    wr(x"00000030", x"00FF0050");

    -- Enable host + target + loopback simultaneously
    wr(x"00000000", x"00000007");
    wait for 200 ns;

    -- Multiple FMT transactions through loopback
    for i in 0 to 15 loop
      -- START + addr 0x50 (write)
      wr(x"0000000C", x"000001A0");
      -- 3 data bytes
      wr(x"0000000C", to_unsigned(16#100# + i, 32));
      wr(x"0000000C", to_unsigned(16#200# + i*2, 32));
      -- last byte with STOP
      wr(x"0000000C", to_unsigned(16#300# + i*4, 32));
      wait for 8000 ns;
    end loop;

    -- Drain ACQDATA
    for i in 0 to 32 loop rd(x"00000034"); end loop;

    -- Now read transactions
    for i in 0 to 7 loop
      wr(x"0000000C", x"000001A1");  -- addr 0x50 read with START
      wr(x"0000000C", x"00000401");  -- READ 1 byte with STOP
      wait for 8000 ns;
      rd(x"00000008");  -- RDATA
    end loop;

    -- Push different FDATA flag combinations
    for f in 0 to 31 loop
      wr(x"0000000C", to_unsigned(f * 16#100# + 16#A5#, 32));
    end loop;

    -- Walking writes on regs
    for r in 0 to 18 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"AAAAAAAA");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    -- OVRD all combinations
    for v in 0 to 7 loop
      wr(x"00000018", to_unsigned(v, 32));
    end loop;

    -- Interrupts: each bit
    wr(x"00000044", x"0000FFFF");
    wr(x"00000048", x"0000FFFF");
    rd(x"00000040");
    wr(x"00000040", x"0000FFFF");
    for b in 0 to 15 loop
      wr(x"00000048", to_unsigned(2**b, 32));
      wr(x"00000040", to_unsigned(2**b, 32));
    end loop;

    -- FIFO_CTRL reset combinations
    for v in 0 to 15 loop
      wr(x"00000010", to_unsigned(v, 32));
    end loop;

    -- Host timeout
    wr(x"0000003C", x"00100020");
    wait for 5000 ns;
    rd(x"00000040");
    wr(x"0000003C", x"00000000");

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"00";

    -- Direct bus stimulus (target mode)
    wr(x"00000000", x"00000002");  -- target only
    -- Drive START
    sda_i_sig <= '1'; scl_i_sig <= '1'; wait for 100 ns;
    sda_i_sig <= '0'; wait for 100 ns;
    scl_i_sig <= '0'; wait for 100 ns;
    -- Address byte 0xA0 (0x50<<1 | 0=write)
    for b in 7 downto 0 loop
      if b = 7 then sda_i_sig <= '1';
      elsif b = 5 then sda_i_sig <= '1';
      else sda_i_sig <= '0'; end if;
      wait for 100 ns;
      scl_i_sig <= '1'; wait for 100 ns;
      scl_i_sig <= '0'; wait for 100 ns;
    end loop;
    -- ACK slot
    sda_i_sig <= '0'; wait for 100 ns;
    scl_i_sig <= '1'; wait for 100 ns;
    scl_i_sig <= '0'; wait for 100 ns;
    -- Data byte 0xC3
    for b in 7 downto 0 loop
      if b = 7 or b = 6 or b = 1 or b = 0 then sda_i_sig <= '1';
      else sda_i_sig <= '0'; end if;
      wait for 100 ns;
      scl_i_sig <= '1'; wait for 100 ns;
      scl_i_sig <= '0'; wait for 100 ns;
    end loop;
    sda_i_sig <= '0'; wait for 100 ns;
    scl_i_sig <= '1'; wait for 100 ns;
    scl_i_sig <= '0'; wait for 100 ns;
    -- STOP
    sda_i_sig <= '0'; wait for 100 ns;
    scl_i_sig <= '1'; wait for 100 ns;
    sda_i_sig <= '1'; wait for 200 ns;
    rd(x"00000034");
    rd(x"00000034");

    wait for 500 ns;
    report "tb_max done" severity note;
    std.env.finish;
  end process;
end architecture;
