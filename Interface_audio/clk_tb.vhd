library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clock_generator_tb is
end clock_generator_tb;

architecture sim of clock_generator_tb is
    signal reset      : std_logic := '1';
    signal clk_100MHz : std_logic := '0';
    signal clk_lrck   : std_logic;
    signal clkm_clk   : std_logic;
    signal clks_clk   : std_logic;
begin

    uut: entity work.clock_generator
        port map (
            reset      => reset,
            clk_100MHz => clk_100MHz,
            clk_lrck   => clk_lrck,
            clkm_clk   => clkm_clk,
            clks_clk   => clks_clk
        );

    -- 100 MHz clock: period 10 ns
    clk_100MHz <= not clk_100MHz after 5 ns;

    -- reset for 100 ns, then released
    process
    begin
        reset <= '1';
        wait for 500 ns;
        reset <= '0';
        wait;
        reset <= '1';
        wait for 500 ns;
        reset <= '0';
        wait for 5000 ns;
    end process;

end sim;
