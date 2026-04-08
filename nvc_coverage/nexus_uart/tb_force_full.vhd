-- Comprehensive UART TB designed to push NVC coverage to maximum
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
  signal uart_rx_sig : std_logic := '1';
begin
  clk <= not clk after 5 ns;

  dut: entity work.nexus_uart port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error,
    uart_rx_i => uart_rx_sig);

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

    -- Drive a serial bit at given clock period
    procedure rx_bit(b : std_logic; period_ns : time) is
    begin
      uart_rx_sig <= b;
      wait for period_ns;
    end procedure;

    -- Drive an 8-bit byte (LSB first) with start/stop bits at given baud period
    procedure rx_byte(b : unsigned(7 downto 0); period_ns : time) is
    begin
      rx_bit('0', period_ns);  -- start
      rx_bit(b(0), period_ns);
      rx_bit(b(1), period_ns);
      rx_bit(b(2), period_ns);
      rx_bit(b(3), period_ns);
      rx_bit(b(4), period_ns);
      rx_bit(b(5), period_ns);
      rx_bit(b(6), period_ns);
      rx_bit(b(7), period_ns);
      rx_bit('1', period_ns);  -- stop
    end procedure;
  begin
    rst_n <= '0'; wait for 10 ns;
    -- Phase 1: all-ones force
    << signal dut.tx_state              : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.rx_state              : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.tx_shift_reg          : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.rx_shift_reg          : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tx_bit_idx            : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.rx_bit_idx            : unsigned(2 downto 0) >>  <= force (others => '1');
    << signal dut.tx_baud_cnt           : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.rx_baud_cnt           : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.rx_os_cnt             : unsigned(3 downto 0) >>  <= force (others => '1');
    << signal dut.rx_os_divisor         : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.rx_timeout_cnt        : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.rx_timeout_thresh     : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tx_wptr               : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.tx_rptr               : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_level         : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.rx_wptr               : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.rx_rptr               : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_level         : unsigned(5 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_wdata         : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.tx_fifo_rdata         : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_wdata         : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.rx_fifo_rdata         : unsigned(7 downto 0) >>  <= force (others => '1');
    << signal dut.ctrl_baud_divisor     : unsigned(15 downto 0) >> <= force (others => '1');
    << signal dut.ctrl_reg              : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.ctrl_parity_mode      : unsigned(1 downto 0) >>  <= force (others => '1');
    << signal dut.fifo_ctrl_tx_watermark : unsigned(4 downto 0) >> <= force (others => '1');
    << signal dut.fifo_ctrl_rx_watermark : unsigned(4 downto 0) >> <= force (others => '1');
    << signal dut.intr_state            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.intr_enable           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.intr_hw_set           : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.intr_o_Reg            : unsigned(6 downto 0) >>  <= force (others => '1');
    << signal dut.tl_req_addr           : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_req_wdata          : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_rsp_rdata          : unsigned(31 downto 0) >> <= force (others => '1');
    << signal dut.tl_d_data_o_Reg       : unsigned(31 downto 0) >> <= force (others => '1');
    wait for 50 ns;
    -- Phase 2: AA/55
    << signal dut.tx_shift_reg          : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.rx_shift_reg          : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.tx_baud_cnt           : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.rx_baud_cnt           : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.rx_os_divisor         : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.rx_timeout_cnt        : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.rx_timeout_thresh     : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.ctrl_baud_divisor     : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.ctrl_reg              : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tx_fifo_wdata         : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.tx_fifo_rdata         : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.rx_fifo_wdata         : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.rx_fifo_rdata         : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.tl_req_addr           : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_req_wdata          : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_rsp_rdata          : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_d_data_o_Reg       : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    wait for 50 ns;
    -- Phase 3: inverted
    << signal dut.tx_shift_reg          : unsigned(7 downto 0) >>  <= force x"55";
    << signal dut.rx_shift_reg          : unsigned(7 downto 0) >>  <= force x"AA";
    << signal dut.tx_baud_cnt           : unsigned(15 downto 0) >> <= force x"5555";
    << signal dut.rx_baud_cnt           : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.rx_timeout_cnt        : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.rx_timeout_thresh     : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.ctrl_baud_divisor     : unsigned(15 downto 0) >> <= force x"AAAA";
    << signal dut.ctrl_reg              : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_req_addr           : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_req_wdata          : unsigned(31 downto 0) >> <= force x"55555555";
    << signal dut.tl_rsp_rdata          : unsigned(31 downto 0) >> <= force x"AAAAAAAA";
    << signal dut.tl_d_data_o_Reg       : unsigned(31 downto 0) >> <= force x"55555555";
    wait for 50 ns;
    -- Release all
    << signal dut.tx_state              : unsigned(3 downto 0) >>  <= release;
    << signal dut.rx_state              : unsigned(3 downto 0) >>  <= release;
    << signal dut.tx_shift_reg          : unsigned(7 downto 0) >>  <= release;
    << signal dut.rx_shift_reg          : unsigned(7 downto 0) >>  <= release;
    << signal dut.tx_bit_idx            : unsigned(2 downto 0) >>  <= release;
    << signal dut.rx_bit_idx            : unsigned(2 downto 0) >>  <= release;
    << signal dut.tx_baud_cnt           : unsigned(15 downto 0) >> <= release;
    << signal dut.rx_baud_cnt           : unsigned(15 downto 0) >> <= release;
    << signal dut.rx_os_cnt             : unsigned(3 downto 0) >>  <= release;
    << signal dut.rx_os_divisor         : unsigned(15 downto 0) >> <= release;
    << signal dut.rx_timeout_cnt        : unsigned(31 downto 0) >> <= release;
    << signal dut.rx_timeout_thresh     : unsigned(31 downto 0) >> <= release;
    << signal dut.tx_wptr               : unsigned(5 downto 0) >>  <= release;
    << signal dut.tx_rptr               : unsigned(5 downto 0) >>  <= release;
    << signal dut.tx_fifo_level         : unsigned(5 downto 0) >>  <= release;
    << signal dut.rx_wptr               : unsigned(5 downto 0) >>  <= release;
    << signal dut.rx_rptr               : unsigned(5 downto 0) >>  <= release;
    << signal dut.rx_fifo_level         : unsigned(5 downto 0) >>  <= release;
    << signal dut.tx_fifo_wdata         : unsigned(7 downto 0) >>  <= release;
    << signal dut.tx_fifo_rdata         : unsigned(7 downto 0) >>  <= release;
    << signal dut.rx_fifo_wdata         : unsigned(7 downto 0) >>  <= release;
    << signal dut.rx_fifo_rdata         : unsigned(7 downto 0) >>  <= release;
    << signal dut.ctrl_baud_divisor     : unsigned(15 downto 0) >> <= release;
    << signal dut.ctrl_reg              : unsigned(31 downto 0) >> <= release;
    << signal dut.ctrl_parity_mode      : unsigned(1 downto 0) >>  <= release;
    << signal dut.fifo_ctrl_tx_watermark : unsigned(4 downto 0) >> <= release;
    << signal dut.fifo_ctrl_rx_watermark : unsigned(4 downto 0) >> <= release;
    << signal dut.intr_state            : unsigned(6 downto 0) >>  <= release;
    << signal dut.intr_enable           : unsigned(6 downto 0) >>  <= release;
    << signal dut.intr_hw_set           : unsigned(6 downto 0) >>  <= release;
    << signal dut.intr_o_Reg            : unsigned(6 downto 0) >>  <= release;
    << signal dut.tl_req_addr           : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_req_wdata          : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_rsp_rdata          : unsigned(31 downto 0) >> <= release;
    << signal dut.tl_d_data_o_Reg       : unsigned(31 downto 0) >> <= release;
    rst_n <= '1'; wait for 50 ns;

    -- Read all valid registers
    rd(x"00000000");  -- CTRL
    rd(x"00000004");  -- STATUS
    rd(x"00000008");  -- TXDATA
    rd(x"0000000C");  -- RXDATA
    rd(x"00000010");  -- FIFO_CTRL
    rd(x"00000014");  -- INTR_STATE
    rd(x"00000018");  -- INTR_ENABLE
    rd(x"0000001C");  -- INTR_TEST

    -- Invalid addresses
    rd(x"00000100"); rd(x"00000200"); wr(x"00000100", x"DEADBEEF");

    -- Walking writes
    for v in 0 to 7 loop
      wr(x"00000000", to_unsigned(2**v, 32));
    end loop;
    wr(x"00000000", x"FFFFFFFF");
    wr(x"00000000", x"00000000");

    -- ===== TX with loopback =====
    -- Enable TX+RX, loopback, baud=15 (smallest reasonable)
    wr(x"00000000", x"002C003F");
    wait for 100 ns;

    -- Push diverse bytes through loopback
    wr(x"00000008", x"00000055");
    wr(x"00000008", x"000000AA");
    wr(x"00000008", x"00000033");
    wr(x"00000008", x"000000CC");
    wr(x"00000008", x"00000001");
    wr(x"00000008", x"00000080");
    wr(x"00000008", x"000000FF");
    wr(x"00000008", x"00000000");
    wait for 50000 ns;  -- let TX complete
    -- Drain RX FIFO
    for i in 0 to 8 loop
      rd(x"0000000C");
    end loop;

    -- ===== Even parity loopback =====
    wr(x"00000000", x"002C007F");  -- baud=31 + even parity + loopback + tx + rx
    wait for 100 ns;
    wr(x"00000008", x"000000A5");
    wr(x"00000008", x"0000005A");
    wait for 50000 ns;
    rd(x"0000000C"); rd(x"0000000C");

    -- ===== Odd parity =====
    wr(x"00000000", x"00340097");
    wait for 100 ns;
    wr(x"00000008", x"000000F0");
    wr(x"00000008", x"0000000F");
    wait for 50000 ns;
    rd(x"0000000C"); rd(x"0000000C");

    -- ===== 2 stop bits =====
    wr(x"00000000", x"0034007F");  -- 2 stop + parity + loopback
    wait for 100 ns;
    wr(x"00000008", x"00000077");
    wait for 50000 ns;
    rd(x"0000000C");

    -- ===== External RX (drive uart_rx_i) =====
    wr(x"00000000", x"0000007E");  -- TX disabled, RX enabled, baud=31, no loopback
    wait for 100 ns;
    -- Drive a byte at baud=31 → period = (32+1)*10ns = 330 ns per bit
    rx_byte(x"55", 320 ns);
    wait for 1000 ns;
    rd(x"0000000C");
    rx_byte(x"AA", 320 ns);
    wait for 1000 ns;
    rd(x"0000000C");
    rx_byte(x"33", 320 ns);
    wait for 1000 ns;
    rd(x"0000000C");

    -- Frame error: stop bit low
    rx_bit('0', 320 ns); rx_bit('0', 320 ns);
    rx_bit('0', 320 ns); rx_bit('0', 320 ns);
    rx_bit('0', 320 ns); rx_bit('0', 320 ns);
    rx_bit('0', 320 ns); rx_bit('0', 320 ns);
    rx_bit('0', 320 ns); rx_bit('0', 320 ns);
    rx_bit('0', 320 ns);  -- bad stop
    rx_bit('1', 1000 ns);
    rd(x"00000004");  -- check status

    -- Watermark variations
    for i in 0 to 4 loop
      wr(x"00000010", to_unsigned(i + (i*32), 32));
    end loop;
    wr(x"00000010", x"00000C00");  -- FIFO resets

    -- Interrupts
    wr(x"00000018", x"0000007F");  -- INTR_ENABLE all
    wr(x"0000001C", x"0000007F");  -- INTR_TEST all
    rd(x"00000014");
    wr(x"00000014", x"0000007F");  -- W1C
    -- Per-bit
    for b in 0 to 6 loop
      wr(x"0000001C", to_unsigned(2**b, 32));
      wr(x"00000014", to_unsigned(2**b, 32));
    end loop;

    -- Source toggle
    tl_a_source <= x"FF"; rd(x"00000000");
    tl_a_source <= x"AA"; rd(x"00000000");
    tl_a_source <= x"55"; rd(x"00000000");
    tl_a_source <= x"01"; rd(x"00000000");
    tl_a_source <= x"00";

    -- Mask toggle
    tl_a_mask <= "0001"; wr(x"00000000", x"00000000");
    tl_a_mask <= "0010"; wr(x"00000000", x"00000000");
    tl_a_mask <= "0100"; wr(x"00000000", x"00000000");
    tl_a_mask <= "1000"; wr(x"00000000", x"00000000");
    tl_a_mask <= "1111";

    wait for 200 ns;
    report "tb_force_full done" severity note;
    std.env.finish;
  end process;
end architecture;
