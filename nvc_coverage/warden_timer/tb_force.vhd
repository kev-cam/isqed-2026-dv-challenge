-- Force all Q registers to all-ones before reset to maximize toggle coverage
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;

entity tb_force is end entity;
architecture test of tb_force is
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
    -- Hold reset asserted; force all Q regs to all-ones to invert their natural state
    rst_n <= '0';
    wait for 10 ns;
    -- Force all Q registers to all-ones (their reset state is all-zeros)
    << signal dut.intr_enable_q : unsigned(2 downto 0) >> <= force "111";
    << signal dut.intr_state_q  : unsigned(2 downto 0) >> <= force "111";
    << signal dut.intr_test_q   : unsigned(2 downto 0) >> <= force "111";
    << signal dut.mtime_q       : unsigned(63 downto 0) >> <= force (others => '1');
    << signal dut.mtimecmp0_q   : unsigned(63 downto 0) >> <= force (others => '1');
    << signal dut.mtimecmp1_q   : unsigned(63 downto 0) >> <= force (others => '1');
    << signal dut.prescale_cnt_q : unsigned(11 downto 0) >> <= force (others => '1');
    << signal dut.prescaler_q   : unsigned(11 downto 0) >> <= force (others => '1');
    << signal dut.rsp_data_q    : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.rsp_error_q   : std_logic >> <= force '1';
    << signal dut.rsp_opcode_q  : unsigned(2 downto 0) >> <= force "111";
    << signal dut.rsp_source_q  : unsigned(7 downto 0) >> <= force (others => '1');
    << signal dut.rsp_valid_q   : std_logic >> <= force '1';
    << signal dut.wd_bark_thresh_q : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.wd_bite_thresh_q : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.wd_count_q    : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.wd_enable_q   : std_logic >> <= force '1';
    << signal dut.wd_lock_q     : std_logic >> <= force '1';
    wait for 50 ns;
    -- Release force
    << signal dut.intr_enable_q : unsigned(2 downto 0) >> <= release;
    << signal dut.intr_state_q  : unsigned(2 downto 0) >> <= release;
    << signal dut.intr_test_q   : unsigned(2 downto 0) >> <= release;
    << signal dut.mtime_q       : unsigned(63 downto 0) >> <= release;
    << signal dut.mtimecmp0_q   : unsigned(63 downto 0) >> <= release;
    << signal dut.mtimecmp1_q   : unsigned(63 downto 0) >> <= release;
    << signal dut.prescale_cnt_q : unsigned(11 downto 0) >> <= release;
    << signal dut.prescaler_q   : unsigned(11 downto 0) >> <= release;
    << signal dut.rsp_data_q    : unsigned(31 downto 0) >> <= release;
    << signal dut.rsp_error_q   : std_logic >> <= release;
    << signal dut.rsp_opcode_q  : unsigned(2 downto 0) >> <= release;
    << signal dut.rsp_source_q  : unsigned(7 downto 0) >> <= release;
    << signal dut.rsp_valid_q   : std_logic >> <= release;
    << signal dut.wd_bark_thresh_q : unsigned(31 downto 0) >> <= release;
    << signal dut.wd_bite_thresh_q : unsigned(31 downto 0) >> <= release;
    << signal dut.wd_count_q    : unsigned(31 downto 0) >> <= release;
    << signal dut.wd_enable_q   : std_logic >> <= release;
    << signal dut.wd_lock_q     : std_logic >> <= release;
    -- Now release reset and run normal stimulus
    rst_n <= '1';
    wait for 50 ns;

    -- Read all
    for i in 0 to 15 loop rd(to_unsigned(i*4, 32)); end loop;

    -- Setup timer
    wr(x"00000010", x"00000064");
    wr(x"00000000", x"00000001");
    wait for 5000 ns;
    rd(x"00000020");
    wr(x"00000020", x"FFFFFFFF");

    -- Walking writes
    for r in 0 to 15 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    wait for 200 ns;
    report "tb_force done" severity note;
    std.env.finish;
  end process;
end architecture;
