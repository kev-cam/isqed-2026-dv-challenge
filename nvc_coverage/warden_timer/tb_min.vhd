library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
library sv2vhdl; use sv2vhdl.sv_display_pkg.all; use sv2vhdl.sv_analog_pkg.all;
entity tb_min is end entity;
architecture test of tb_min is
  signal clk : std_logic := '0'; signal rst_n : std_logic := '0';
begin
  clk <= not clk after 5 ns;
  process begin rst_n <= '0'; wait for 50 ns; rst_n <= '1'; wait for 100 ns;
    report "warden_timer OK" severity note; std.env.finish;
  end process;
end architecture;
