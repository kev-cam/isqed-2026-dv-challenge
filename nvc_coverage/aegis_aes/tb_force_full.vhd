-- AES NVC TB with many encryptions to push S-box coverage
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;

entity tb_force_full is end entity;
architecture test of tb_force_full is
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
  dut: entity work.aegis_aes port map (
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

    -- Encrypt one block: assumes key is already loaded
    procedure encrypt_block(d0, d1, d2, d3 : unsigned(31 downto 0)) is
    begin
      wr(x"00000020", d0);
      wr(x"00000024", d1);
      wr(x"00000028", d2);
      wr(x"0000002C", d3);
      wr(x"00000004", x"00000001");  -- TRIGGER
      wait for 3000 ns;
      rd(x"00000030");
      rd(x"00000034");
      rd(x"00000038");
      rd(x"0000003C");
    end procedure;
  begin
    rst_n <= '0'; wait for 10 ns;
    << signal dut.state_q        : unsigned(127 downto 0) >> <= force (others => '1');
    << signal dut.latched_data   : unsigned(127 downto 0) >> <= force (others => '1');
    << signal dut.latched_iv     : unsigned(127 downto 0) >> <= force (others => '1');
    << signal dut.latched_key    : unsigned(127 downto 0) >> <= force (others => '1');
    << signal dut.current_rk     : unsigned(127 downto 0) >> <= force (others => '1');
    << signal dut.fsm_q          : unsigned(2 downto 0) >>   <= force (others => '1');
    << signal dut.round_ctr_q    : unsigned(3 downto 0) >>   <= force (others => '1');
    << signal dut.key_exp_ctr_q  : unsigned(3 downto 0) >>   <= force (others => '1');
    << signal dut.ctrl_mode_q    : std_logic >>              <= force '1';
    << signal dut.ctrl_op_q      : std_logic >>              <= force '1';
    << signal dut.intr_state_q   : std_logic >>              <= force '1';
    << signal dut.intr_enable_q  : std_logic >>              <= force '1';
    << signal dut.input_ready_q  : std_logic >>              <= force '1';
    << signal dut.output_valid_q : std_logic >>              <= force '1';
    << signal dut.key_exp_done_q : std_logic >>              <= force '1';
    << signal dut.rd_pending_q   : std_logic >>              <= force '1';
    << signal dut.tl_source_q    : unsigned(7 downto 0) >>   <= force (others => '1');
    << signal dut.tl_rdata       : unsigned(31 downto 0) >>  <= force (others => '1');
    << signal dut.tl_wdata       : unsigned(31 downto 0) >>  <= force (others => '1');
    << signal dut.tl_addr        : unsigned(7 downto 0) >>   <= force (others => '1');
    wait for 50 ns;
    -- Phase 2: alternating bit pattern
    << signal dut.state_q        : unsigned(127 downto 0) >> <= force x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    << signal dut.latched_data   : unsigned(127 downto 0) >> <= force x"55555555555555555555555555555555";
    << signal dut.latched_iv     : unsigned(127 downto 0) >> <= force x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    << signal dut.latched_key    : unsigned(127 downto 0) >> <= force x"55555555555555555555555555555555";
    << signal dut.current_rk     : unsigned(127 downto 0) >> <= force x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    << signal dut.tl_rdata       : unsigned(31 downto 0) >>  <= force x"AAAAAAAA";
    << signal dut.tl_wdata       : unsigned(31 downto 0) >>  <= force x"55555555";
    wait for 50 ns;
    << signal dut.state_q        : unsigned(127 downto 0) >> <= force x"55555555555555555555555555555555";
    << signal dut.latched_data   : unsigned(127 downto 0) >> <= force x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    << signal dut.latched_iv     : unsigned(127 downto 0) >> <= force x"55555555555555555555555555555555";
    << signal dut.latched_key    : unsigned(127 downto 0) >> <= force x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA";
    << signal dut.current_rk     : unsigned(127 downto 0) >> <= force x"55555555555555555555555555555555";
    << signal dut.tl_rdata       : unsigned(31 downto 0) >>  <= force x"55555555";
    << signal dut.tl_wdata       : unsigned(31 downto 0) >>  <= force x"AAAAAAAA";
    wait for 50 ns;
    << signal dut.state_q        : unsigned(127 downto 0) >> <= release;
    << signal dut.latched_data   : unsigned(127 downto 0) >> <= release;
    << signal dut.latched_iv     : unsigned(127 downto 0) >> <= release;
    << signal dut.latched_key    : unsigned(127 downto 0) >> <= release;
    << signal dut.current_rk     : unsigned(127 downto 0) >> <= release;
    << signal dut.fsm_q          : unsigned(2 downto 0) >>   <= release;
    << signal dut.round_ctr_q    : unsigned(3 downto 0) >>   <= release;
    << signal dut.key_exp_ctr_q  : unsigned(3 downto 0) >>   <= release;
    << signal dut.ctrl_mode_q    : std_logic >>              <= release;
    << signal dut.ctrl_op_q      : std_logic >>              <= release;
    << signal dut.intr_state_q   : std_logic >>              <= release;
    << signal dut.intr_enable_q  : std_logic >>              <= release;
    << signal dut.input_ready_q  : std_logic >>              <= release;
    << signal dut.output_valid_q : std_logic >>              <= release;
    << signal dut.key_exp_done_q : std_logic >>              <= release;
    << signal dut.rd_pending_q   : std_logic >>              <= release;
    << signal dut.tl_source_q    : unsigned(7 downto 0) >>   <= release;
    << signal dut.tl_rdata       : unsigned(31 downto 0) >>  <= release;
    << signal dut.tl_wdata       : unsigned(31 downto 0) >>  <= release;
    << signal dut.tl_addr        : unsigned(7 downto 0) >>   <= release;
    rst_n <= '1'; wait for 50 ns;

    -- Read all
    for i in 0 to 23 loop rd(to_unsigned(i*4, 32)); end loop;
    rd(x"00000100"); wr(x"00000100", x"DEADBEEF");

    -- ECB encrypt mode
    wr(x"00000000", x"00000001");

    -- Load NIST test key
    wr(x"00000010", x"2B7E1516");
    wr(x"00000014", x"28AED2A6");
    wr(x"00000018", x"ABF71588");
    wr(x"0000001C", x"09CF4F3C");

    -- Encrypt many blocks with diverse data to hit S-box entries
    encrypt_block(x"00010203", x"04050607", x"08090A0B", x"0C0D0E0F");
    encrypt_block(x"10111213", x"14151617", x"18191A1B", x"1C1D1E1F");
    encrypt_block(x"20212223", x"24252627", x"28292A2B", x"2C2D2E2F");
    encrypt_block(x"30313233", x"34353637", x"38393A3B", x"3C3D3E3F");
    encrypt_block(x"40414243", x"44454647", x"48494A4B", x"4C4D4E4F");
    encrypt_block(x"50515253", x"54555657", x"58595A5B", x"5C5D5E5F");
    encrypt_block(x"60616263", x"64656667", x"68696A6B", x"6C6D6E6F");
    encrypt_block(x"70717273", x"74757677", x"78797A7B", x"7C7D7E7F");
    encrypt_block(x"80818283", x"84858687", x"88898A8B", x"8C8D8E8F");
    encrypt_block(x"90919293", x"94959697", x"98999A9B", x"9C9D9E9F");
    encrypt_block(x"A0A1A2A3", x"A4A5A6A7", x"A8A9AAAB", x"ACADAEAF");
    encrypt_block(x"B0B1B2B3", x"B4B5B6B7", x"B8B9BABB", x"BCBDBEBF");
    encrypt_block(x"C0C1C2C3", x"C4C5C6C7", x"C8C9CACB", x"CCCDCECF");
    encrypt_block(x"D0D1D2D3", x"D4D5D6D7", x"D8D9DADB", x"DCDDDEDF");
    encrypt_block(x"E0E1E2E3", x"E4E5E6E7", x"E8E9EAEB", x"ECEDEEEF");
    encrypt_block(x"F0F1F2F3", x"F4F5F6F7", x"F8F9FAFB", x"FCFDFEFF");

    -- Different keys to exercise key expansion
    wr(x"00000010", x"00000000"); wr(x"00000014", x"00000000");
    wr(x"00000018", x"00000000"); wr(x"0000001C", x"00000000");
    encrypt_block(x"00000000", x"00000000", x"00000000", x"00000000");

    wr(x"00000010", x"FFFFFFFF"); wr(x"00000014", x"FFFFFFFF");
    wr(x"00000018", x"FFFFFFFF"); wr(x"0000001C", x"FFFFFFFF");
    encrypt_block(x"FFFFFFFF", x"FFFFFFFF", x"FFFFFFFF", x"FFFFFFFF");

    wr(x"00000010", x"55555555"); wr(x"00000014", x"AAAAAAAA");
    wr(x"00000018", x"33333333"); wr(x"0000001C", x"CCCCCCCC");
    encrypt_block(x"AAAAAAAA", x"55555555", x"CCCCCCCC", x"33333333");

    -- Decrypt mode
    wr(x"00000000", x"00000002");
    wr(x"00000010", x"2B7E1516"); wr(x"00000014", x"28AED2A6");
    wr(x"00000018", x"ABF71588"); wr(x"0000001C", x"09CF4F3C");
    encrypt_block(x"3925841D", x"02DC09FB", x"DC118597", x"196A0B32");

    -- CBC encrypt with IV
    wr(x"00000040", x"00000000"); wr(x"00000044", x"00000000");
    wr(x"00000048", x"00000000"); wr(x"0000004C", x"00000000");
    wr(x"00000000", x"00000003");  -- CBC encrypt
    encrypt_block(x"6BC1BEE2", x"2E409F96", x"E93D7E11", x"7393172A");
    encrypt_block(x"AE2D8A57", x"1E03AC9C", x"9EB76FAC", x"45AF8E51");

    -- CBC decrypt
    wr(x"00000040", x"00000000"); wr(x"00000044", x"00000000");
    wr(x"00000048", x"00000000"); wr(x"0000004C", x"00000000");
    wr(x"00000000", x"00000004");  -- CBC decrypt
    encrypt_block(x"7649ABAC", x"8119B246", x"CEE98E9B", x"12E9197D");

    -- Walking writes on remaining regs
    for r in 0 to 21 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"AAAAAAAA");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    -- Interrupts
    wr(x"00000050", x"00000001");  -- INTR_ENABLE
    wr(x"00000054", x"00000001");  -- INTR_TEST
    rd(x"0000004C");
    wr(x"0000004C", x"00000001");

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"00";

    wait for 200 ns;
    report "tb_force_full done" severity note;
    std.env.finish;
  end process;
end architecture;
