-- Auto-generated comprehensive TB for bastion_gpio NVC coverage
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

  signal gpio_i_sig : unsigned(31 downto 0) := (others => '0');
begin
  clk <= not clk after 5 ns;

  dut: entity work.bastion_gpio port map (
    clk_i=>clk, rst_ni=>rst_n,
    tl_a_valid_i=>tl_a_valid, tl_a_ready_o=>tl_a_ready,
    tl_a_opcode_i=>tl_a_opcode, tl_a_address_i=>tl_a_address,
    tl_a_data_i=>tl_a_data, tl_a_mask_i=>tl_a_mask,
    tl_a_source_i=>tl_a_source, tl_a_size_i=>tl_a_size,
    tl_d_valid_o=>tl_d_valid, tl_d_ready_i=>tl_d_ready,
    tl_d_opcode_o=>tl_d_opcode, tl_d_data_o=>tl_d_data,
    tl_d_source_o=>tl_d_source, tl_d_error_o=>tl_d_error
, gpio_i => gpio_i_sig);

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
    rd(x"00000000");  -- DATA_IN
    rd(x"00000004");  -- DATA_OUT
    rd(x"00000008");  -- DIR
    rd(x"0000000C");  -- INTR_STATE
    rd(x"00000010");  -- INTR_ENABLE
    rd(x"00000014");  -- INTR_TEST
    rd(x"00000018");  -- EN_RISING
    rd(x"0000001C");  -- EN_FALLING
    rd(x"00000020");  -- EN_LVLHIGH
    rd(x"00000024");  -- EN_LVLLOW
    rd(x"00000028");  -- MASKED_LOWER
    rd(x"0000002C");  -- MASKED_UPPER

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


    wait for 200 ns;
    report "tb_full done" severity note;
    std.env.finish;
  end process;
end architecture;
