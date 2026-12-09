library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

Entity Unite_traitement is
    PORT(
        SDATAL_ADC, SDATAR_ADC: IN std_logic_vector(23 downto 0);
        left_OUT, SDATAR_DAC: OUT std_logic_vector(23 downto 0);
        OE : OUT std_logic;
        LOAD : IN std_logic;
        CLK,RESET : IN std_logic;
        COM :IN std_logic_vector(7 downto 0)
    );
END Unite_traitement ;


architecture Behavioral of Unite_traitement is
        signal reg_L, reg_R : std_logic_vector(23 downto 0);
begin
    left_OUT  <= reg_L;
    SDATAR_DAC <= reg_R;
    process (CLK, RESET)
    begin
        if RESET = '1' then
            OE        <= '0';
            reg_L  <= (others => '0');
            reg_R  <= (others => '0');
        elsif rising_edge(CLK) then
            OE <= '0';
            if LOAD = '1' then
                case COM is
                    when x"00" =>   -- bypass
                        reg_L <= SDATAL_ADC;
                        reg_R <= SDATAR_ADC;
                    when x"01" =>   -- mute
                        reg_L  <= (others => '0');
                        reg_R <= (others => '0');
                    when x"02" =>   -- volume/2  (-6 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(SDATAL_ADC), 1));
                        reg_R <= std_logic_vector(shift_right(signed(SDATAR_ADC), 1));
                    when x"03" =>   -- volume/4  (-12 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(SDATAL_ADC), 2));
                        reg_R <= std_logic_vector(shift_right(signed(SDATAR_ADC), 2));
                    when x"04" =>   -- volume/8  (-18 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(SDATAL_ADC), 3));
                        reg_R <= std_logic_vector(shift_right(signed(SDATAR_ADC), 3));
                    when x"05" =>   -- swap
                        reg_L  <= SDATAR_ADC;
                        reg_R <= SDATAL_ADC;
                    when others =>
                        --à revoir
                        reg_L  <= SDATAL_ADC;
                        reg_R <= SDATAR_ADC;
                        
                end case;
                OE <= '1';
            end if;
        end if;
    end process;
end Behavioral;
