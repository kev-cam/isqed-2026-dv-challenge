#!/usr/bin/env python3
"""Generate VHDL testbenches for NVC coverage runs.

Each testbench exercises the DUT's TL-UL register space (writes + reads),
plus DUT-specific stimulus to exercise state machines and data paths.
"""

import sys
import os

# DUT-specific port bindings and stimulus
DUT_CONFIG = {
    'nexus_uart': {
        'extra_ports': '    uart_rx_i => uart_rx_sig',
        'extra_signals': '  signal uart_rx_sig : std_logic := \'1\';',
        'extra_stimulus': """
      -- Enable TX+RX, loopback, baud_div=31
      tl_write(x"00000000", x"002C007F");  -- CTRL: tx_en, rx_en, baud=31, loopback
      -- Write bytes to TXDATA
      for i in 0 to 15 loop
        tl_write(x"00000008", std_logic_vector(to_unsigned(i * 17, 32)));
      end loop;
      wait for 50000 ns;  -- let loopback complete
      -- Read RXDATA
      for i in 0 to 15 loop
        tl_read(x"0000000C");
      end loop;
      -- Test interrupts
      tl_write(x"00000018", x"0000007F");  -- INTR_ENABLE all
      tl_write(x"0000001C", x"0000007F");  -- INTR_TEST all
      tl_read(x"00000014");  -- INTR_STATE
      tl_write(x"00000014", x"0000007F");  -- W1C clear
      -- FIFO reset
      tl_write(x"00000010", x"00000C00");  -- tx_rst + rx_rst
      -- Parity modes
      tl_write(x"00000000", x"000C007F");  -- even parity + loopback
      tl_write(x"00000008", x"000000A5");
      wait for 20000 ns;
      tl_write(x"00000000", x"0014007F");  -- odd parity
      tl_write(x"00000008", x"0000005A");
      wait for 20000 ns;
      -- Two stop bits
      tl_write(x"00000000", x"0034007F");  -- 2 stop bits + loopback
      tl_write(x"00000008", x"000000FF");
      wait for 20000 ns;
""",
    },
    'bastion_gpio': {
        'extra_ports': '    gpio_i => gpio_i_sig',
        'extra_signals': '  signal gpio_i_sig : unsigned(31 downto 0) := (others => \'0\');',
        'extra_stimulus': """
      -- Set direction to output
      tl_write(x"00000008", x"FFFFFFFF");  -- DIR all output
      tl_write(x"00000004", x"AAAA5555");  -- DATA_OUT
      tl_read(x"00000004");
      -- Input mode
      tl_write(x"00000008", x"00000000");  -- DIR all input
      gpio_i_sig <= x"12345678";
      wait for 50 ns;
      tl_read(x"00000000");  -- DATA_IN
      -- Edge interrupts
      tl_write(x"00000018", x"0000000F");  -- rising edge on pins 0-3
      tl_write(x"0000001C", x"000000F0");  -- falling edge on pins 4-7
      gpio_i_sig <= x"0000000F";  -- rising edges
      wait for 50 ns;
      tl_read(x"0000000C");  -- INTR_STATE
      tl_write(x"0000000C", x"FFFFFFFF");  -- W1C clear
      gpio_i_sig <= x"00000000";  -- falling edges
      wait for 50 ns;
      tl_read(x"0000000C");
      -- Masked writes
      tl_write(x"00000008", x"FFFFFFFF");  -- output mode
      tl_write(x"00000028", x"00FF00AA");  -- MASKED_OUT_LOWER
      tl_write(x"0000002C", x"FF005500");  -- MASKED_OUT_UPPER
      tl_read(x"00000004");
      -- Level interrupts
      tl_write(x"00000020", x"FFFFFFFF");  -- lvlhigh enable
      gpio_i_sig <= x"FFFFFFFF";
      wait for 50 ns;
      tl_read(x"0000000C");
""",
    },
    'warden_timer': {
        'extra_ports': '',
        'extra_signals': '',
        'extra_stimulus': """
      -- Enable timer with prescale=0, step=1
      tl_write(x"00000000", x"00000101");  -- CTRL: enable + step=1
      -- Set compare value
      tl_write(x"00000010", x"00000064");  -- COMPARE_LOW = 100
      tl_write(x"00000014", x"00000000");  -- COMPARE_HIGH = 0
      wait for 2000 ns;
      tl_read(x"00000008");  -- MTIME_LOW
      tl_read(x"00000024");  -- INTR_STATE
      -- Watchdog
      tl_write(x"00000018", x"00000001");  -- WDOG_CTRL enable
      tl_write(x"0000001C", x"00000032");  -- WDOG_BARK = 50
      tl_write(x"00000020", x"00000064");  -- WDOG_BITE = 100
      wait for 2000 ns;
      tl_read(x"00000024");  -- INTR_STATE
      -- Pet the watchdog
      tl_write(x"00000028", x"00000001");  -- WDOG_PET
      wait for 500 ns;
      -- Interrupt enable/test
      tl_write(x"0000002C", x"00000007");  -- INTR_ENABLE
      tl_write(x"00000030", x"00000007");  -- INTR_TEST
      tl_read(x"00000024");
      tl_write(x"00000024", x"00000007");  -- W1C
""",
    },
    'citadel_spi': {
        'extra_ports': '    spi_miso_i => \'0\'',
        'extra_signals': '',
        'extra_stimulus': """
      -- Configure SPI: enable, CPOL=0, CPHA=0, div=4
      tl_write(x"00000014", x"00000004");  -- CONFIGOPTS: clkdiv=4
      tl_write(x"00000000", x"80000001");  -- CTRL: spien + output
      -- Write TX data
      tl_write(x"00000018", x"000000A5");  -- TXDATA
      tl_write(x"00000018", x"0000005A");
      -- Command: TX 2 bytes
      tl_write(x"0000000C", x"00000102");  -- COMMAND: len=2, TX
      wait for 5000 ns;
      tl_read(x"00000004");  -- STATUS
      tl_read(x"0000001C");  -- RXDATA
      -- CPOL=1 CPHA=1 mode
      tl_write(x"00000014", x"00030004");  -- CONFIGOPTS: cpol+cpha
      tl_write(x"00000018", x"000000FF");
      tl_write(x"0000000C", x"00000101");  -- COMMAND: len=1
      wait for 5000 ns;
      -- Interrupts
      tl_write(x"00000008", x"00000003");  -- INTR_ENABLE
      tl_write(x"00000024", x"00000003");  -- INTR_TEST
      tl_read(x"00000020");  -- INTR_STATE
""",
    },
    'aegis_aes': {
        'extra_ports': '',
        'extra_signals': '',
        'extra_stimulus': """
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
""",
    },
    'rampart_i2c': {
        'extra_ports': """    sda_i => '1',
    scl_i => '1'""",
        'extra_signals': '',
        'extra_stimulus': """
      -- Configure timing
      tl_write(x"00000014", x"00050005");  -- TIMING0
      tl_write(x"00000018", x"00050005");  -- TIMING1
      tl_write(x"0000001C", x"00050005");  -- TIMING2
      tl_write(x"00000020", x"00050005");  -- TIMING3
      tl_write(x"00000024", x"00050005");  -- TIMING4
      -- Enable host mode
      tl_write(x"00000000", x"00000001");  -- CTRL: host enable
      -- Write to FDATA (format FIFO)
      tl_write(x"0000000C", x"000000A5");  -- address byte
      tl_write(x"0000000C", x"0000015A");  -- data byte + stop
      wait for 10000 ns;
      tl_read(x"00000004");  -- STATUS
      -- Target mode
      tl_write(x"00000000", x"00000002");  -- CTRL: target enable
      tl_write(x"00000028", x"00000050");  -- TARGET_ID
      wait for 2000 ns;
      tl_read(x"00000004");
      -- Interrupts
      tl_write(x"0000002C", x"00000FFF");  -- INTR_ENABLE
      tl_write(x"00000034", x"00000FFF");  -- INTR_TEST
      tl_read(x"00000030");  -- INTR_STATE
      tl_write(x"00000030", x"00000FFF");  -- W1C clear
""",
    },
}


def gen_testbench(dut_name, vhd_file, output_dir):
    cfg = DUT_CONFIG.get(dut_name, {})
    extra_ports = cfg.get('extra_ports', '')
    extra_signals = cfg.get('extra_signals', '')
    extra_stimulus = cfg.get('extra_stimulus', '')

    if extra_ports:
        extra_ports = ',\n' + extra_ports

    tb = f"""-- Auto-generated testbench for {dut_name} NVC coverage
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library sv2vhdl;
use sv2vhdl.sv_display_pkg.all;
use sv2vhdl.sv_analog_pkg.all;

entity tb_{dut_name} is
end entity;

architecture test of tb_{dut_name} is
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
{extra_signals}
begin
  clk <= not clk after 5 ns;

  dut: entity work.{dut_name}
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
      tl_d_error_o => tl_d_error{extra_ports}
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
{extra_stimulus}
    -- Final register scan
    for addr in 0 to 15 loop
      tl_read(std_logic_vector(to_unsigned(addr * 4, 32)));
    end loop;

    wait for 100 ns;
    report "Test complete" severity note;
    std.env.finish;
  end process;

end architecture;
"""
    tb_file = os.path.join(output_dir, f'tb_{dut_name}.vhd')
    with open(tb_file, 'w') as f:
        f.write(tb)
    print(f"Generated {tb_file}")


if __name__ == '__main__':
    for dut in DUT_CONFIG:
        out = os.path.join(os.path.dirname(__file__), dut)
        os.makedirs(out, exist_ok=True)
        gen_testbench(dut, None, out)
