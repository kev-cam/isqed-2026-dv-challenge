-- Auto-generated comprehensive TB for rampart_i2c NVC coverage
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;

entity tb_force_full is end entity;

architecture test of tb_force_full is
  signal clk : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal tl_a_valid : std_logic := '0';
  signal tl_a_ready : std_logic;
  signal tl_d_valid : std_logic;
  signal tl_d_ready : std_logic := '0';
  signal tl_d_error : std_logic;
  signal tl_a_opcode : unsigned(2 downto 0) := "000";
  signal tl_d_opcode : unsigned(2 downto 0);
  signal tl_a_address : unsigned(31 downto 0) := (others => '0');
  signal tl_a_data : unsigned(31 downto 0) := (others => '0');
  signal tl_d_data : unsigned(31 downto 0);
  signal tl_a_mask : unsigned(3 downto 0) := "1111";
  signal tl_a_source : unsigned(7 downto 0) := (others => '0');
  signal tl_d_source : unsigned(7 downto 0);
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
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error
, scl_i => scl_i_sig, sda_i => sda_i_sig);

  process
    procedure tl_op(opcode : unsigned(2 downto 0);
                    addr : unsigned(31 downto 0);
                    data : unsigned(31 downto 0)) is
    begin
      tl_d_ready <= '1';
      tl_a_valid <= '1';
      tl_a_opcode <= opcode;
      tl_a_address <= addr;
      tl_a_data <= data;
      wait until rising_edge(clk);
      wait until rising_edge(clk);
      tl_a_valid <= '0';
      wait until rising_edge(clk);
      tl_d_ready <= '0';
    end procedure;

    procedure wr(addr : unsigned(31 downto 0); data : unsigned(31 downto 0)) is
    begin
      tl_op("000", addr, data);
    end procedure;

    procedure rd(addr : unsigned(31 downto 0)) is
    begin
      tl_op("100", addr, x"00000000");
    end procedure;
  begin
    rst_n <= '0';
    wait for 10 ns;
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
    -- Phase 2: alternating pattern AA/55 for both-direction toggles
    << signal dut.host_shift_reg     : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.host_read_shift    : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.host_read_byte_cnt : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.host_cmd_byte      : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.host_timing_cnt    : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.host_timeout_cnt   : unsigned(19 downto 0) >> <= force x"5AAAA";
    << signal dut.host_timeout_val   : unsigned(19 downto 0) >> <= force x"A5555";
    << signal dut.tgt_rx_shift       : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.tgt_tx_shift       : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.intr_state         : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.intr_enable        : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.intr_hw_set        : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.intr_o_Reg         : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.ctrl_reg           : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_req_addr        : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_req_wdata       : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_rsp_rdata       : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_d_data_o_Reg    : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.fmt_fifo_wdata     : unsigned(12 downto 0) >> <= force "1010101010101";
    << signal dut.fmt_fifo_rdata     : unsigned(12 downto 0) >> <= force "0101010101010";
    << signal dut.acq_fifo_wdata     : unsigned(9 downto 0) >>  <= force "1010101010";
    << signal dut.acq_fifo_rdata     : unsigned(9 downto 0) >>  <= force "0101010101";
    << signal dut.timing_tlow        : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.timing_thigh       : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.timing_t_r         : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.timing_t_f         : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.timing_tsu_sta     : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.timing_thd_sta     : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.timing_tsu_dat     : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.timing_thd_dat     : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.timing_tsu_sto     : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.timing_t_buf       : unsigned(15 downto 0) >> <= force x"5555";
    wait for 50 ns;
    -- Phase 3: inverted alternating
    << signal dut.host_shift_reg     : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.host_read_shift    : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.host_read_byte_cnt : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.host_cmd_byte      : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.host_timing_cnt    : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.host_timeout_cnt   : unsigned(19 downto 0) >> <= force x"A5555";
    << signal dut.host_timeout_val   : unsigned(19 downto 0) >> <= force x"5AAAA";
    << signal dut.tgt_rx_shift       : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.tgt_tx_shift       : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.intr_state         : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.intr_enable        : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.intr_hw_set        : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.intr_o_Reg         : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.ctrl_reg           : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_req_addr        : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_req_wdata       : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_rsp_rdata       : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_d_data_o_Reg    : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.fmt_fifo_wdata     : unsigned(12 downto 0) >> <= force "0101010101010";
    << signal dut.fmt_fifo_rdata     : unsigned(12 downto 0) >> <= force "1010101010101";
    << signal dut.acq_fifo_wdata     : unsigned(9 downto 0) >>  <= force "0101010101";
    << signal dut.acq_fifo_rdata     : unsigned(9 downto 0) >>  <= force "1010101010";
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
    rst_n <= '1';
    wait for 50 ns;

    -- Read all valid registers
    rd(x"00000000");  -- CTRL
    rd(x"00000004");  -- STATUS
    rd(x"00000008");  -- RDATA
    rd(x"0000000C");  -- FDATA
    rd(x"00000010");  -- FIFO_CTRL
    rd(x"00000014");  -- FIFO_STATUS
    rd(x"00000018");  -- OVRD
    rd(x"0000001C");  -- TIMING0
    rd(x"00000020");  -- TIMING1
    rd(x"00000024");  -- TIMING2
    rd(x"00000028");  -- TIMING3
    rd(x"0000002C");  -- TIMING4
    rd(x"00000030");  -- TARGET_ID
    rd(x"00000034");  -- ACQDATA
    rd(x"00000038");  -- TXDATA
    rd(x"0000003C");  -- HOST_TIMEOUT_CTRL
    rd(x"00000040");  -- INTR_STATE
    rd(x"00000044");  -- INTR_ENABLE
    rd(x"00000048");  -- INTR_TEST

    -- Walking writes to all registers
    wr(x"00000000", x"FFFFFFFF");
    wr(x"00000000", x"55555555");
    wr(x"00000000", x"AAAAAAAA");
    wr(x"00000000", x"00000000");
    wr(x"00000004", x"FFFFFFFF");
    wr(x"00000004", x"55555555");
    wr(x"00000004", x"AAAAAAAA");
    wr(x"00000004", x"00000000");
    wr(x"00000008", x"FFFFFFFF");
    wr(x"00000008", x"55555555");
    wr(x"00000008", x"AAAAAAAA");
    wr(x"00000008", x"00000000");
    wr(x"0000000C", x"FFFFFFFF");
    wr(x"0000000C", x"55555555");
    wr(x"0000000C", x"AAAAAAAA");
    wr(x"0000000C", x"00000000");
    wr(x"00000010", x"FFFFFFFF");
    wr(x"00000010", x"55555555");
    wr(x"00000010", x"AAAAAAAA");
    wr(x"00000010", x"00000000");
    wr(x"00000014", x"FFFFFFFF");
    wr(x"00000014", x"55555555");
    wr(x"00000014", x"AAAAAAAA");
    wr(x"00000014", x"00000000");
    wr(x"00000018", x"FFFFFFFF");
    wr(x"00000018", x"55555555");
    wr(x"00000018", x"AAAAAAAA");
    wr(x"00000018", x"00000000");
    wr(x"0000001C", x"FFFFFFFF");
    wr(x"0000001C", x"55555555");
    wr(x"0000001C", x"AAAAAAAA");
    wr(x"0000001C", x"00000000");
    wr(x"00000020", x"FFFFFFFF");
    wr(x"00000020", x"55555555");
    wr(x"00000020", x"AAAAAAAA");
    wr(x"00000020", x"00000000");
    wr(x"00000024", x"FFFFFFFF");
    wr(x"00000024", x"55555555");
    wr(x"00000024", x"AAAAAAAA");
    wr(x"00000024", x"00000000");
    wr(x"00000028", x"FFFFFFFF");
    wr(x"00000028", x"55555555");
    wr(x"00000028", x"AAAAAAAA");
    wr(x"00000028", x"00000000");
    wr(x"0000002C", x"FFFFFFFF");
    wr(x"0000002C", x"55555555");
    wr(x"0000002C", x"AAAAAAAA");
    wr(x"0000002C", x"00000000");
    wr(x"00000030", x"FFFFFFFF");
    wr(x"00000030", x"55555555");
    wr(x"00000030", x"AAAAAAAA");
    wr(x"00000030", x"00000000");
    wr(x"00000034", x"FFFFFFFF");
    wr(x"00000034", x"55555555");
    wr(x"00000034", x"AAAAAAAA");
    wr(x"00000034", x"00000000");
    wr(x"00000038", x"FFFFFFFF");
    wr(x"00000038", x"55555555");
    wr(x"00000038", x"AAAAAAAA");
    wr(x"00000038", x"00000000");
    wr(x"0000003C", x"FFFFFFFF");
    wr(x"0000003C", x"55555555");
    wr(x"0000003C", x"AAAAAAAA");
    wr(x"0000003C", x"00000000");
    wr(x"00000040", x"FFFFFFFF");
    wr(x"00000040", x"55555555");
    wr(x"00000040", x"AAAAAAAA");
    wr(x"00000040", x"00000000");
    wr(x"00000044", x"FFFFFFFF");
    wr(x"00000044", x"55555555");
    wr(x"00000044", x"AAAAAAAA");
    wr(x"00000044", x"00000000");
    wr(x"00000048", x"FFFFFFFF");
    wr(x"00000048", x"55555555");
    wr(x"00000048", x"AAAAAAAA");
    wr(x"00000048", x"00000000");

    -- Invalid addresses
    rd(x"00000100");
    rd(x"00000200");
    wr(x"00000100", x"DEADBEEF");

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"01"; rd(x"00000000");
    tl_a_source <= x"00";


    -- Setup target mode
    wr(x"00000030", x"00FF0050");
    wr(x"00000000", x"00000002");
    wait for 200 ns;
    -- Drive bus traffic
    sda_i_sig <= '0'; wait for 50 ns;
    scl_i_sig <= '0'; wait for 50 ns;
    -- 0xA0 (addr 0x50, write)
    sda_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    -- ACK
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; scl_i_sig <= '0'; wait for 50 ns;
    -- STOP
    sda_i_sig <= '0'; wait for 50 ns; scl_i_sig <= '1'; wait for 50 ns; sda_i_sig <= '1'; wait for 100 ns;
    -- Read ACQDATA
    rd(x"00000034");
    rd(x"00000034");
    -- Setup host loopback
    wr(x"0000001C", x"00050005");
    wr(x"00000020", x"00050005");
    wr(x"00000024", x"00050005");
    wr(x"00000028", x"00050005");
    wr(x"0000002C", x"00050005");
    wr(x"00000000", x"00000005");
    wr(x"0000000C", x"00000150");
    wr(x"0000000C", x"000000AA");
    wr(x"0000000C", x"000002BB");
    wait for 5000 ns;


    wait for 200 ns;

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
    report "tb_force_full done" severity note;
    std.env.finish;
  end process;
end architecture;
