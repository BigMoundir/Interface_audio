library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity clock_generator_tb is
end clock_generator_tb;

architecture sim of clock_generator_tb is
    signal reset      : std_logic := '1';
    signal CLK_100MHz : std_logic := '0';
    signal ADDA_LRCK   : std_logic;
    signal ADDA_MCLK   : std_logic;
    signal ADDA_SCLK   : std_logic;
begin

    uut: entity work.clock_generator
        port map (
            reset      => reset,
            CLK_100MHz => CLK_100MHz,
            ADDA_LRCK   => ADDA_LRCK,
            ADDA_MCLK   => ADDA_MCLK,
            ADDA_SCLK   => ADDA_SCLK
        );

    -- 100 MHz clock: period 10 ns
    CLK_100MHz <= not CLK_100MHz after 5 ns;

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
