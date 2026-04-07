#!/usr/bin/env python3
"""Generate comprehensive VHDL testbenches for NVC coverage runs.

Each TB exercises:
- Read all valid registers (covers read mux paths)
- Read invalid addresses (tl_d_error_o)
- Walking-1 writes to RW registers
- INTR_TEST/STATE/ENABLE bit cycling
- Source/mask toggling
- DUT-specific stimulus (TX/RX, GPIO patterns, AES key/data, etc.)
"""

import os
import sys

# DUT-specific port maps and stimulus
DUT_CFG = {
    'nexus_uart': {
        'extra_signals': '''
  signal uart_rx_sig : std_logic := '1';''',
        'extra_ports': ', uart_rx_i => uart_rx_sig',
        'reg_addrs': [(0x00, 'CTRL'), (0x04, 'STATUS'), (0x08, 'TXDATA'),
                      (0x0C, 'RXDATA'), (0x10, 'FIFO_CTRL'), (0x14, 'INTR_STATE'),
                      (0x18, 'INTR_ENABLE'), (0x1C, 'INTR_TEST')],
        'extra_stimulus': '''
    -- Enable TX+RX with loopback, baud=31
    wr(x"00000000", x"002C007F");
    -- Load some bytes
    wr(x"00000008", x"00000055");
    wr(x"00000008", x"000000AA");
    wr(x"00000008", x"00000033");
    wait for 5000 ns;
    rd(x"0000000C");  -- RXDATA
    rd(x"0000000C");
    -- Different parity modes
    wr(x"00000000", x"000C007F");  -- even parity
    wr(x"00000008", x"000000FF");
    wait for 2000 ns;
    wr(x"00000000", x"0014007F");  -- odd parity
    wr(x"00000008", x"00000001");
    wait for 2000 ns;
''',
    },
    'bastion_gpio': {
        'extra_signals': '''
  signal gpio_i_sig : unsigned(31 downto 0) := (others => '0');''',
        'extra_ports': ', gpio_i => gpio_i_sig',
        'reg_addrs': [(0x00, 'DATA_IN'), (0x04, 'DATA_OUT'), (0x08, 'DIR'),
                      (0x0C, 'INTR_STATE'), (0x10, 'INTR_ENABLE'),
                      (0x14, 'INTR_TEST'), (0x18, 'EN_RISING'),
                      (0x1C, 'EN_FALLING'), (0x20, 'EN_LVLHIGH'),
                      (0x24, 'EN_LVLLOW'), (0x28, 'MASKED_LOWER'),
                      (0x2C, 'MASKED_UPPER')],
        'extra_stimulus': '''
    -- All output, walking patterns
    wr(x"00000008", x"FFFFFFFF");
    wr(x"00000004", x"AAAAAAAA");
    wr(x"00000004", x"55555555");
    wr(x"00000004", x"FFFFFFFF");
    wr(x"00000004", x"00000000");
    -- Input mode + interrupts
    wr(x"00000008", x"00000000");
    wr(x"00000018", x"FFFFFFFF");  -- rising edge enable
    gpio_i_sig <= x"FFFFFFFF";
    wait for 100 ns;
    rd(x"0000000C");
    wr(x"0000000C", x"FFFFFFFF");
    gpio_i_sig <= x"00000000";
    -- Falling edge
    wr(x"00000018", x"00000000");
    wr(x"0000001C", x"FFFFFFFF");
    gpio_i_sig <= x"FFFFFFFF";
    wait for 100 ns;
    gpio_i_sig <= x"00000000";
    wait for 100 ns;
    rd(x"0000000C");
    wr(x"0000000C", x"FFFFFFFF");
    -- Masked writes
    wr(x"00000028", x"FFFF00AA");
    wr(x"0000002C", x"00FF0055");
    rd(x"00000004");
''',
    },
    'warden_timer': {
        'extra_signals': '',
        'extra_ports': '',
        'reg_addrs': [(0x00, 'CTRL'), (0x04, 'INTR_STATE'), (0x08, 'INTR_ENABLE'),
                      (0x0C, 'INTR_TEST'), (0x10, 'CFG0'), (0x14, 'COMPARE_LOW'),
                      (0x18, 'COMPARE_HIGH'), (0x1C, 'TIMER_VALUE_LOW'),
                      (0x20, 'TIMER_VALUE_HIGH'), (0x24, 'WDOG_CTRL'),
                      (0x28, 'WDOG_BARK'), (0x2C, 'WDOG_BITE'),
                      (0x30, 'WDOG_PET')],
        'extra_stimulus': '''
    -- Configure compare value
    wr(x"00000014", x"00000064");
    wr(x"00000018", x"00000000");
    -- Enable timer
    wr(x"00000000", x"00000001");
    wait for 2000 ns;
    rd(x"0000001C");  -- TIMER_VALUE_LOW
    rd(x"00000004");  -- INTR_STATE
    -- Watchdog
    wr(x"00000028", x"00000064");  -- BARK
    wr(x"0000002C", x"000000C8");  -- BITE
    wr(x"00000024", x"00000001");  -- WDOG enable
    wait for 2000 ns;
    wr(x"00000030", x"00000001");  -- PET
    wait for 500 ns;
    rd(x"00000004");
''',
    },
    'citadel_spi': {
        'extra_signals': '',
        'extra_ports': ", miso_i => '0'",
        'reg_addrs': [(0x00, 'CTRL'), (0x04, 'STATUS'), (0x08, 'INTR_STATE'),
                      (0x0C, 'COMMAND'), (0x10, 'ERROR_ENABLE'),
                      (0x14, 'CONFIGOPTS'), (0x18, 'TXDATA'), (0x1C, 'RXDATA'),
                      (0x20, 'INTR_ENABLE'), (0x24, 'INTR_TEST')],
        'extra_stimulus': '''
    -- Configure SPI
    wr(x"00000014", x"00000004");  -- CONFIGOPTS
    wr(x"00000000", x"80000001");  -- CTRL: spien
    -- Send some data
    wr(x"00000018", x"000000A5");
    wr(x"00000018", x"0000005A");
    wr(x"0000000C", x"00000102");  -- COMMAND len=2 TX
    wait for 5000 ns;
    rd(x"00000004");
    rd(x"0000001C");
    -- Mode change
    wr(x"00000014", x"00030004");  -- CPOL+CPHA
    wr(x"00000018", x"000000FF");
    wr(x"0000000C", x"00000101");
    wait for 5000 ns;
''',
    },
    'aegis_aes': {
        'extra_signals': '',
        'extra_ports': '',
        'reg_addrs': [(0x00, 'CTRL'), (0x04, 'TRIGGER'), (0x08, 'STATUS'),
                      (0x10, 'KEY_0'), (0x14, 'KEY_1'), (0x18, 'KEY_2'), (0x1C, 'KEY_3'),
                      (0x20, 'DATA_IN_0'), (0x24, 'DATA_IN_1'), (0x28, 'DATA_IN_2'), (0x2C, 'DATA_IN_3'),
                      (0x30, 'DATA_OUT_0'), (0x34, 'DATA_OUT_1'), (0x38, 'DATA_OUT_2'), (0x3C, 'DATA_OUT_3'),
                      (0x40, 'IV_0'), (0x44, 'IV_1'), (0x48, 'IV_2'), (0x4C, 'IV_3'),
                      (0x4C, 'INTR_STATE'), (0x50, 'INTR_ENABLE'), (0x54, 'INTR_TEST')],
        'extra_stimulus': '''
    -- ECB encrypt
    wr(x"00000010", x"2B7E1516");
    wr(x"00000014", x"28AED2A6");
    wr(x"00000018", x"ABF71588");
    wr(x"0000001C", x"09CF4F3C");
    wr(x"00000020", x"6BC1BEE2");
    wr(x"00000024", x"2E409F96");
    wr(x"00000028", x"E93D7E11");
    wr(x"0000002C", x"7393172A");
    wr(x"00000000", x"00000001");  -- ECB encrypt
    wr(x"00000004", x"00000001");  -- TRIGGER
    wait for 5000 ns;
    rd(x"00000030");
    rd(x"00000034");
    rd(x"00000038");
    rd(x"0000003C");
    -- ECB decrypt
    wr(x"00000000", x"00000002");
    wr(x"00000020", x"3AD77BB4");
    wr(x"00000024", x"0D7A3660");
    wr(x"00000028", x"A89ECAF3");
    wr(x"0000002C", x"2466EF97");
    wr(x"00000004", x"00000001");
    wait for 5000 ns;
    -- CBC mode with IV
    wr(x"00000040", x"00000000");
    wr(x"00000044", x"00000000");
    wr(x"00000048", x"00000000");
    wr(x"0000004C", x"00000000");
    wr(x"00000000", x"00000003");
    wr(x"00000004", x"00000001");
    wait for 5000 ns;
''',
    },
    'rampart_i2c': {
        'extra_signals': '''
  signal scl_i_sig : std_logic := '1';
  signal sda_i_sig : std_logic := '1';''',
        'extra_ports': ', scl_i => scl_i_sig, sda_i => sda_i_sig',
        'reg_addrs': [(0x00, 'CTRL'), (0x04, 'STATUS'), (0x08, 'RDATA'),
                      (0x0C, 'FDATA'), (0x10, 'FIFO_CTRL'), (0x14, 'FIFO_STATUS'),
                      (0x18, 'OVRD'), (0x1C, 'TIMING0'), (0x20, 'TIMING1'),
                      (0x24, 'TIMING2'), (0x28, 'TIMING3'), (0x2C, 'TIMING4'),
                      (0x30, 'TARGET_ID'), (0x34, 'ACQDATA'), (0x38, 'TXDATA'),
                      (0x3C, 'HOST_TIMEOUT_CTRL'), (0x40, 'INTR_STATE'),
                      (0x44, 'INTR_ENABLE'), (0x48, 'INTR_TEST')],
        'extra_stimulus': '''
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
''',
    },
}


def gen_tb(dut, cfg):
    # Build register addrs as VHDL hex
    reg_reads = '\n'.join(f'    rd(x"{addr:08X}");  -- {name}'
                         for addr, name in cfg.get('reg_addrs', []))
    reg_writes = '\n'.join(f'    wr(x"{addr:08X}", x"FFFFFFFF");\n    wr(x"{addr:08X}", x"55555555");\n    wr(x"{addr:08X}", x"AAAAAAAA");\n    wr(x"{addr:08X}", x"00000000");'
                          for addr, name in cfg.get('reg_addrs', []))

    tb = f'''-- Auto-generated comprehensive TB for {dut} NVC coverage
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;

entity tb_full is end entity;

architecture test of tb_full is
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
{cfg.get('extra_signals', '')}
begin
  clk <= not clk after 5 ns;

  dut: entity work.{dut} port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error
{cfg.get('extra_ports', '')});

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
    wait for 100 ns;
    rst_n <= '1';
    wait for 50 ns;

    -- Read all valid registers
{reg_reads}

    -- Walking writes to all registers
{reg_writes}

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

{cfg.get('extra_stimulus', '')}

    wait for 200 ns;
    report "tb_full done" severity note;
    std.env.finish;
  end process;
end architecture;
'''
    return tb


if __name__ == '__main__':
    base = os.path.dirname(os.path.abspath(__file__))
    for dut, cfg in DUT_CFG.items():
        out = os.path.join(base, dut, 'tb_full.vhd')
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with open(out, 'w') as f:
            f.write(gen_tb(dut, cfg))
        print(f"Generated {out}")
