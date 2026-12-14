library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ut_tb is
end ut_tb;

architecture sim of ut_tb is

    signal SDATAL_ADC, SDATAR_ADC :  std_logic_vector(23 downto 0) := (others => '0');
    signal SDATAL_DAC, SDATAR_DAC : std_logic_vector(23 downto 0);
    signal OE :  std_logic ;
    signal LOAD : std_logic :='0';
    signal clk :  std_logic :='0';
    signal RESET :  std_logic :='1';
    signal SW : std_logic_vector(7 downto 0) :=x"00";

begin

    uut: entity work.unite_traitement
        port map (
        SDATAL_ADC => SDATAL_ADC,
        SDATAR_ADC => SDATAR_ADC,
        SDATAL_DAC => SDATAL_DAC,
        SDATAR_DAC => SDATAR_DAC,
        OE => OE,
        SW => SW,
        clk => clk,
        LOAD => LOAD,
        RESET => RESET

        );

    -- 100 MHz clk
    clk <= not clk after 5 ns;
    -- reset for 100 ns, then released
    process
    begin
        RESET <= '1';
        wait for 100 ns;
        RESET <= '0';
        wait;
    end process;
    process
    begin
        SDATAL_ADC <=  x"666666";
        SDATAR_ADC <= x"777777";
        LOAD <= '0';
        wait for 100 ns;
        wait until rising_edge(clk);
        LOAD <='1';
        wait for 100 ns;
        wait until rising_edge(clk);
        SW <= x"01";
        wait for 100 ns;
        SW <= x"02";
        wait for 100 ns;
        wait until rising_edge(clk);
        SW <= x"03";
        wait for 100 ns;
        SW <= x"04";
        wait for 100 ns;
        wait until rising_edge(clk);
        SW <= x"05";
        wait for 100 ns;
                
    end process;

end sim;
