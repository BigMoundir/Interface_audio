library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ut_tb is
end ut_tb;

architecture sim of ut_tb is

    signal left_IN, right_IN :  std_logic_vector(23 downto 0) := (others => '0');
    signal left_OUT, right_OUT : std_logic_vector(23 downto 0);
    signal OE :  std_logic ;
    signal LOAD : std_logic :='0';
    signal clk :  std_logic :='0';
    signal rst :  std_logic :='1';
    signal COM : std_logic_vector(7 downto 0) :=x"00";

begin

    uut: entity work.unite_traitement
        port map (
        left_IN => left_IN,
        right_IN => right_IN,
        left_OUT => left_OUT,
        right_OUT => right_OUT,
        OE => OE,
        LOAD => LOAD,
        clk => clk,
        COM => COM,
        rst => rst

        );

    -- 100 MHz clk
    clk <= not clk after 5 ns;
    -- reset for 100 ns, then released
    process
    begin
        rst <= '1';
        wait for 100 ns;
        rst <= '0';
        wait;
    end process;
    process
    begin
        left_IN <=  x"666666";
        right_IN <= x"777777";
        LOAD <= '0';
        wait for 100 ns;
        wait until rising_edge(clk);
        load <='1';
        wait for 100 ns;
        wait until rising_edge(clk);
        COM <= x"01";
        wait for 100 ns;
        COM <= x"02";
        wait for 100 ns;
        wait until rising_edge(clk);
        COM <= x"03";
        wait for 100 ns;
        COM <= x"04";
        wait for 100 ns;
        wait until rising_edge(clk);
        COM <= x"05";
        wait for 100 ns;
                
    end process;

end sim;



