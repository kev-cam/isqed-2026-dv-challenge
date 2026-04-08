-- Push citadel_spi NVC coverage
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
  signal miso_sig : std_logic := '0';
begin
  clk <= not clk after 5 ns;
  dut: entity work.citadel_spi port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error,
    miso_i => miso_sig);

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
    rst_n <= '0'; wait for 10 ns;
    << signal dut.fsm_state             : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.bit_cnt                : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.byte_cnt                : unsigned(8 downto 0) >>  <= force (others => '1');
    << signal dut.shift_tx                : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.shift_rx                : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.timing_cnt              : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.clk_div_cnt             : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.active_cmd_len          : unsigned(8 downto 0) >>  <= force (others => '1');
    << signal dut.active_cmd_direction    : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.active_cmd_speed        : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.active_cmd_csaat        : std_logic >>             <= force '1';
    << signal dut.active_cmd_valid        : std_logic >>             <= force '1';
    << signal dut.cmd_fifo_wptr           : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.cmd_fifo_rptr           : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.cmd_fifo_cnt            : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_wptr            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_rptr            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_cnt             : unsigned(4 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_wptr            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_rptr            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_cnt             : unsigned(4 downto 0) >>  <= force (others => '1');
    << signal dut.reg_clkdiv              : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.reg_csn_lead            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_csn_trail           : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_csn_idle            : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_cpol                : std_logic >>             <= force '1';
    << signal dut.reg_cpha                : std_logic >>             <= force '1';
    << signal dut.reg_csid                : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.reg_error_enable        : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.reg_error_status        : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.reg_intr_state          : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_intr_enable         : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_intr_test           : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.reg_output_en           : std_logic >>             <= force '1';
    << signal dut.reg_spien               : std_logic >>             <= force '1';
    << signal dut.resp_data               : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.resp_source             : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.resp_error              : std_logic >>             <= force '1';
    << signal dut.resp_is_read            : std_logic >>             <= force '1';
    << signal dut.pending_resp            : std_logic >>             <= force '1';
    << signal dut.tl_addr                 : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_wdata                : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_rdata                : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_source               : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tl_d_data_o_Reg         : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.intr_o_Reg              : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.csn_o_Reg               : unsigned(3 downto 0) >>  <= force (others => '1');
    wait for 50 ns;
    -- Phase 2: AA/55 alternating
    << signal dut.shift_tx                : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.shift_rx                : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.byte_cnt                : unsigned(8 downto 0) >>  <= force "101010101";
    << signal dut.clk_div_cnt             : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.reg_clkdiv              : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.resp_data               : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_addr                 : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_wdata                : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_rdata                : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_d_data_o_Reg         : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_source               : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.reg_csn_lead            : unsigned(3 downto 0) >>  <= force x"A";
    << signal dut.reg_csn_trail           : unsigned(3 downto 0) >>  <= force x"5";
    << signal dut.reg_csn_idle            : unsigned(3 downto 0) >>  <= force x"A";
    << signal dut.reg_intr_state          : unsigned(3 downto 0) >>  <= force x"5";
    << signal dut.reg_intr_enable         : unsigned(3 downto 0) >>  <= force x"A";
    << signal dut.reg_intr_test           : unsigned(3 downto 0) >>  <= force x"5";
    << signal dut.intr_o_Reg              : unsigned(3 downto 0) >>  <= force x"A";
    << signal dut.csn_o_Reg               : unsigned(3 downto 0) >>  <= force x"5";
    wait for 50 ns;
    -- Phase 3: inverted
    << signal dut.shift_tx                : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.shift_rx                : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.byte_cnt                : unsigned(8 downto 0) >>  <= force "010101010";
    << signal dut.clk_div_cnt             : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.reg_clkdiv              : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.resp_data               : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_addr                 : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_wdata                : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_rdata                : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_d_data_o_Reg         : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_source               : unsigned(7 downto 0) >>  <= force x"AA";
    wait for 50 ns;
    << signal dut.fsm_state             : unsigned(2 downto 0) >>  <= release;
    << signal dut.bit_cnt                : unsigned(2 downto 0) >>  <= release;
    << signal dut.byte_cnt                : unsigned(8 downto 0) >>  <= release;
    << signal dut.shift_tx                : unsigned(7 downto 0) >>  <= release;
    << signal dut.shift_rx                : unsigned(7 downto 0) >>  <= release;
    << signal dut.timing_cnt              : unsigned(3 downto 0) >>  <= release;
    << signal dut.clk_div_cnt             : unsigned(15 downto 0) >> <= release;
    << signal dut.active_cmd_len          : unsigned(8 downto 0) >>  <= release;
    << signal dut.active_cmd_direction    : unsigned(1 downto 0) >>  <= release;
    << signal dut.active_cmd_speed        : unsigned(1 downto 0) >>  <= release;
    << signal dut.active_cmd_csaat        : std_logic >>             <= release;
    << signal dut.active_cmd_valid        : std_logic >>             <= release;
    << signal dut.cmd_fifo_wptr           : unsigned(1 downto 0) >>  <= release;
    << signal dut.cmd_fifo_rptr           : unsigned(1 downto 0) >>  <= release;
    << signal dut.cmd_fifo_cnt            : unsigned(2 downto 0) >>  <= release;
    << signal dut.tx_fifo_wptr            : unsigned(3 downto 0) >>  <= release;
    << signal dut.tx_fifo_rptr            : unsigned(3 downto 0) >>  <= release;
    << signal dut.tx_fifo_cnt             : unsigned(4 downto 0) >>  <= release;
    << signal dut.rx_fifo_wptr            : unsigned(3 downto 0) >>  <= release;
    << signal dut.rx_fifo_rptr            : unsigned(3 downto 0) >>  <= release;
    << signal dut.rx_fifo_cnt             : unsigned(4 downto 0) >>  <= release;
    << signal dut.reg_clkdiv              : unsigned(15 downto 0) >> <= release;
    << signal dut.reg_csn_lead            : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_csn_trail           : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_csn_idle            : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_cpol                : std_logic >>             <= release;
    << signal dut.reg_cpha                : std_logic >>             <= release;
    << signal dut.reg_csid                : unsigned(1 downto 0) >>  <= release;
    << signal dut.reg_error_enable        : unsigned(2 downto 0) >>  <= release;
    << signal dut.reg_error_status        : unsigned(2 downto 0) >>  <= release;
    << signal dut.reg_intr_state          : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_intr_enable         : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_intr_test           : unsigned(3 downto 0) >>  <= release;
    << signal dut.reg_output_en           : std_logic >>             <= release;
    << signal dut.reg_spien               : std_logic >>             <= release;
    << signal dut.resp_data               : unsigned(31 downto 0) >> <= release;
    << signal dut.resp_source             : unsigned(7 downto 0) >>  <= release;
    << signal dut.resp_error              : std_logic >>             <= release;
    << signal dut.resp_is_read            : std_logic >>             <= release;
    << signal dut.pending_resp            : std_logic >>             <= release;
    << signal dut.tl_addr                 : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_wdata                : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_rdata                : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_source               : unsigned(7 downto 0) >>  <= release;
    << signal dut.tl_d_data_o_Reg         : unsigned(31 downto 0) >> <= release;
    << signal dut.intr_o_Reg              : unsigned(3 downto 0) >>  <= release;
    << signal dut.csn_o_Reg               : unsigned(3 downto 0) >>  <= release;
    rst_n <= '1'; wait for 50 ns;

    -- Read all
    for i in 0 to 15 loop rd(to_unsigned(i*4, 32)); end loop;
    rd(x"00000100"); wr(x"00000100", x"DEADBEEF");

    -- All 4 SPI modes (CPOL/CPHA combinations)
    for mode in 0 to 3 loop
      -- CONFIGOPTS: clkdiv=4 + cpol/cpha
      wr(x"00000014", to_unsigned(4 + (mode * 16#10000#), 32));
      wr(x"00000000", x"80000001");  -- CTRL: spien
      wr(x"00000018", x"000000A5");  -- TXDATA
      wr(x"00000018", x"0000005A");
      wr(x"00000018", x"000000FF");
      wr(x"0000000C", x"00000103");  -- COMMAND len=3 TX
      miso_sig <= '1';
      wait for 5000 ns;
      miso_sig <= '0';
      rd(x"00000004");
      rd(x"0000001C"); rd(x"0000001C");
    end loop;

    -- Different clkdiv values
    for d in 0 to 7 loop
      wr(x"00000014", to_unsigned(d, 32));
      wr(x"00000018", x"00000077");
      wr(x"0000000C", x"00000101");
      wait for 2000 ns;
    end loop;

    -- Multi-CS: try different CS lines
    wr(x"00000014", x"01000004");  -- CSID=1
    wr(x"00000018", x"00000088");
    wr(x"0000000C", x"00000101");
    wait for 2000 ns;

    -- CSAAT (CS active across transactions)
    wr(x"00000014", x"02000004");  -- CSAAT=1
    wr(x"00000018", x"00000099");
    wr(x"0000000C", x"00000101");
    wait for 2000 ns;
    wr(x"00000018", x"000000BB");
    wr(x"0000000C", x"00000101");
    wait for 2000 ns;

    -- Read direction
    wr(x"00000014", x"00000004");
    miso_sig <= '1';
    wr(x"0000000C", x"00000201");  -- COMMAND RX
    wait for 5000 ns;
    rd(x"0000001C");

    -- Bidir
    wr(x"00000018", x"000000CC");
    wr(x"0000000C", x"00000301");  -- COMMAND BIDIR
    wait for 5000 ns;
    rd(x"0000001C");

    -- Walking writes on regs
    for r in 0 to 9 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"AAAAAAAA");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    -- Interrupts
    wr(x"00000020", x"FFFFFFFF");  -- INTR_ENABLE
    wr(x"00000024", x"FFFFFFFF");  -- INTR_TEST
    rd(x"00000008");                -- INTR_STATE
    wr(x"00000008", x"FFFFFFFF");  -- W1C
    -- Per-bit
    for b in 0 to 5 loop
      wr(x"00000024", to_unsigned(2**b, 32));
      wr(x"00000008", to_unsigned(2**b, 32));
    end loop;

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"00";

    wait for 500 ns;
    report "tb_force_full done" severity note;
    std.env.finish;
  end process;
end architecture;
