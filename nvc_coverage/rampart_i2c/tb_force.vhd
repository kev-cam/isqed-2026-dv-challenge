-- Force-state TB: invert key registers during reset, then run full stimulus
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
    rst_n <= '0';
    wait for 10 ns;
    -- Force registers to all-ones during reset
    << signal dut.host_state         : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.tgt_state          : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.host_shift_reg     : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.host_read_shift    : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.host_read_byte_cnt : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.host_cmd_byte      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.host_bit_idx       : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.tgt_bit_idx        : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.host_timing_cnt    : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.host_timeout_cnt   : unsigned(19 downto 0) >> <= force (others => '1');
    << signal dut.host_timeout_val   : unsigned(19 downto 0) >> <= force (others => '1');
    << signal dut.tgt_addr_shift     : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.tgt_rx_shift       : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tgt_tx_shift       : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.target_address     : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.target_mask        : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.intr_state         : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.intr_enable        : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.intr_hw_set        : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.intr_o_Reg         : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.ctrl_reg           : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_req_addr        : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_req_wdata       : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_rsp_rdata       : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_d_data_o_Reg    : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_req_source      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tl_req_mask        : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.fmt_fifo_wdata     : unsigned(12 downto 0) >> <= force (others => '1');
    << signal dut.fmt_fifo_rdata     : unsigned(12 downto 0) >> <= force (others => '1');
    << signal dut.rx_fifo_wdata      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_rdata      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_wdata      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_rdata      : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.acq_fifo_wdata     : unsigned(9 downto 0) >>  <= force (others => '1');
    << signal dut.acq_fifo_rdata     : unsigned(9 downto 0) >>  <= force (others => '1');
    << signal dut.fmt_wptr           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.fmt_rptr           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.rx_wptr            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.rx_rptr            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.tx_wptr            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.tx_rptr            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.acq_wptr           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.acq_rptr           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.fmt_fifo_level     : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_level      : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_level      : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.acq_fifo_level     : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.timing_tlow        : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_thigh       : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_t_r         : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_t_f         : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_tsu_sta     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_thd_sta     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_tsu_dat     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_thd_dat     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_tsu_sto     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.timing_t_buf       : unsigned(15 downto 0) >> <= force (others => '1');
    wait for 50 ns;
    << signal dut.host_state         : unsigned(3 downto 0) >>  <= release;
    << signal dut.tgt_state          : unsigned(3 downto 0) >>  <= release;
    << signal dut.host_shift_reg     : unsigned(7 downto 0) >>  <= release;
    << signal dut.host_read_shift    : unsigned(7 downto 0) >>  <= release;
    << signal dut.host_read_byte_cnt : unsigned(7 downto 0) >>  <= release;
    << signal dut.host_cmd_byte      : unsigned(7 downto 0) >>  <= release;
    << signal dut.host_bit_idx       : unsigned(3 downto 0) >>  <= release;
    << signal dut.tgt_bit_idx        : unsigned(3 downto 0) >>  <= release;
    << signal dut.host_timing_cnt    : unsigned(15 downto 0) >> <= release;
    << signal dut.host_timeout_cnt   : unsigned(19 downto 0) >> <= release;
    << signal dut.host_timeout_val   : unsigned(19 downto 0) >> <= release;
    << signal dut.tgt_addr_shift     : unsigned(6 downto 0) >>  <= release;
    << signal dut.tgt_rx_shift       : unsigned(7 downto 0) >>  <= release;
    << signal dut.tgt_tx_shift       : unsigned(7 downto 0) >>  <= release;
    << signal dut.target_address     : unsigned(6 downto 0) >>  <= release;
    << signal dut.target_mask        : unsigned(6 downto 0) >>  <= release;
    << signal dut.intr_state         : unsigned(15 downto 0) >> <= release;
    << signal dut.intr_enable        : unsigned(15 downto 0) >> <= release;
    << signal dut.intr_hw_set        : unsigned(15 downto 0) >> <= release;
    << signal dut.intr_o_Reg         : unsigned(15 downto 0) >> <= release;
    << signal dut.ctrl_reg           : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_req_addr        : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_req_wdata       : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_rsp_rdata       : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_d_data_o_Reg    : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_req_source      : unsigned(7 downto 0) >>  <= release;
    << signal dut.tl_req_mask        : unsigned(3 downto 0) >>  <= release;
    << signal dut.fmt_fifo_wdata     : unsigned(12 downto 0) >> <= release;
    << signal dut.fmt_fifo_rdata     : unsigned(12 downto 0) >> <= release;
    << signal dut.rx_fifo_wdata      : unsigned(7 downto 0) >>  <= release;
    << signal dut.rx_fifo_rdata      : unsigned(7 downto 0) >>  <= release;
    << signal dut.tx_fifo_wdata      : unsigned(7 downto 0) >>  <= release;
    << signal dut.tx_fifo_rdata      : unsigned(7 downto 0) >>  <= release;
    << signal dut.acq_fifo_wdata     : unsigned(9 downto 0) >>  <= release;
    << signal dut.acq_fifo_rdata     : unsigned(9 downto 0) >>  <= release;
    << signal dut.fmt_wptr           : unsigned(6 downto 0) >>  <= release;
    << signal dut.fmt_rptr           : unsigned(6 downto 0) >>  <= release;
    << signal dut.rx_wptr            : unsigned(6 downto 0) >>  <= release;
    << signal dut.rx_rptr            : unsigned(6 downto 0) >>  <= release;
    << signal dut.tx_wptr            : unsigned(6 downto 0) >>  <= release;
    << signal dut.tx_rptr            : unsigned(6 downto 0) >>  <= release;
    << signal dut.acq_wptr           : unsigned(6 downto 0) >>  <= release;
    << signal dut.acq_rptr           : unsigned(6 downto 0) >>  <= release;
    << signal dut.fmt_fifo_level     : unsigned(6 downto 0) >>  <= release;
    << signal dut.rx_fifo_level      : unsigned(6 downto 0) >>  <= release;
    << signal dut.tx_fifo_level      : unsigned(6 downto 0) >>  <= release;
    << signal dut.acq_fifo_level     : unsigned(6 downto 0) >>  <= release;
    << signal dut.timing_tlow        : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_thigh       : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_t_r         : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_t_f         : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_tsu_sta     : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_thd_sta     : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_tsu_dat     : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_thd_dat     : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_tsu_sto     : unsigned(15 downto 0) >> <= release;
    << signal dut.timing_t_buf       : unsigned(15 downto 0) >> <= release;
    rst_n <= '1'; wait for 50 ns;

    -- Now run normal stimulus (subset of tb_max)
    for i in 0 to 18 loop rd(to_unsigned(i*4, 32)); end loop;
    wr(x"0000001C", x"00050005");
    wr(x"00000020", x"00050005");
    wr(x"00000024", x"00050005");
    wr(x"00000028", x"00050005");
    wr(x"0000002C", x"00050005");
    wr(x"00000030", x"00FF0050");
    wr(x"00000000", x"00000007");
    wait for 200 ns;
    for i in 0 to 7 loop
      wr(x"0000000C", x"000001A0");
      wr(x"0000000C", to_unsigned(16#100# + i, 32));
      wr(x"0000000C", to_unsigned(16#300# + i*4, 32));
      wait for 8000 ns;
    end loop;
    for i in 0 to 15 loop rd(x"00000034"); end loop;
    wr(x"00000044", x"0000FFFF");
    wr(x"00000048", x"0000FFFF");
    wr(x"00000040", x"0000FFFF");
    for r in 0 to 18 loop
      wr(to_unsigned(r*4, 32), x"FFFFFFFF");
      wr(to_unsigned(r*4, 32), x"00000000");
    end loop;

    wait for 500 ns;
    report "tb_force done" severity note;
    std.env.finish;
  end process;
end architecture;
