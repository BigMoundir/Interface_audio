library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

Entity Unite_traitement is
    PORT(
        left_IN, right_IN: IN std_logic_vector(23 downto 0);
        left_OUT, right_OUT: OUT std_logic_vector(23 downto 0);
        OE : OUT std_logic;
        LOAD : IN std_logic;
        clk,rst : IN std_logic;
        COM :IN std_logic_vector(7 downto 0)
    );
END Unite_traitement ;


architecture Behavioral of Unite_traitement is
        signal reg_L, reg_R : std_logic_vector(23 downto 0);
begin
    left_OUT  <= reg_L;
    right_OUT <= reg_R;
    process (clk, rst)
    begin
        if rst = '1' then
            OE        <= '0';
            reg_L  <= (others => '0');
            reg_R  <= (others => '0');
        elsif rising_edge(clk) then
            OE <= '0';
            if LOAD = '1' then
                case COM is
                    when x"00" =>   -- bypass
                        reg_L <= left_IN;
                        reg_R <= right_IN;
                    when x"01" =>   -- mute
                        reg_L  <= (others => '0');
                        reg_R <= (others => '0');
                    when x"02" =>   -- volume/2  (-6 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(left_IN), 1));
                        reg_R <= std_logic_vector(shift_right(signed(right_IN), 1));
                    when x"03" =>   -- volume/4  (-12 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(left_IN), 2));
                        reg_R <= std_logic_vector(shift_right(signed(right_IN), 2));
                    when x"04" =>   -- volume/8  (-18 dB)
                        reg_L  <= std_logic_vector(shift_right(signed(left_IN), 3));
                        reg_R <= std_logic_vector(shift_right(signed(right_IN), 3));
                    when x"05" =>   -- swap
                        reg_L  <= right_IN;
                        reg_R <= left_IN;
                    when others =>
                        --à revoir
                        reg_L  <= left_IN;
                        reg_R <= right_IN;
                        
                end case;
                OE <= '1';
            end if;
        end if;
    end process;
end Behavioral;
