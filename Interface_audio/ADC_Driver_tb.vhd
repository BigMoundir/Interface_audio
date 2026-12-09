library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

Entity ADC_Driver_tb is 
END ADC_Driver_tb;

ARCHITECTURE testbench OF ADC_Driver_tb IS
        
Component ADC_Driver is 
PORT(
    ADC_SDOUT : IN std_logic;
    ADC_LRCK, ADC_SCLK : IN std_logic;
    RESET : IN std_logic;
    SDATAL_ADC, SDATAR_ADC : OUT std_logic_vector(23 downto 0);
    OE : OUT std_logic
);
END Component;

SIGNAL t_SD_OUT : std_logic := '0';
SIGNAL t_LRCK : std_logic := '0';
SIGNAL t_SCLK : std_logic := '0';
SIGNAL t_rst : std_logic := '0';

SIGNAL left_t, right_t : std_logic_vector(23 downto 0);
SIGNAL OE_t : std_logic;


begin
UUT: ADC_Driver PORT MAP(
        ADC_SDOUT => t_SD_OUT, 
        ADC_LRCK => t_LRCK, 
        ADC_SCLK => t_SCLK, 
        RESET => t_rst, 
        SDATAL_ADC => left_t, 
        SDATAR_ADC => right_t,
        OE => OE_t);

generation_LRCK: process 
begin
	t_LRCK <= '0';		wait for 256 ns;
	t_LRCK <= '1';		wait for 256 ns;
        
end process generation_LRCK;


generation_SCLK: process 
begin
	t_SCLK <= '0';		wait for 4 ns;
	t_SCLK <= '1';		wait for 4 ns;
        
end process generation_SCLK;

generation_rst: process 
begin
        t_rst <= '1';
        wait for 20 ns;
        t_rst <= '0';
        wait;
        
end process generation_rst;



generation_bus : PROCESS
    BEGIN

        WAIT FOR 256 ns;


        -- Canal gauche
        FOR k IN 0 TO 31 LOOP
            WAIT UNTIL falling_edge(t_SCLK);

            IF k = 0 THEN
                t_SD_OUT <= '0'; -- Bit de decalage
            ELSIF k <= 25 THEN
                t_SD_OUT <= '1'; -- 24 bits utiles
            ELSE
                t_SD_OUT <= '0'; -- 7 bits ignores
            END IF;
        END LOOP;

     

        -- Canal droit
        FOR k IN 0 TO 31 LOOP
            WAIT UNTIL falling_edge(t_SCLK);

            IF k = 0 THEN
                t_SD_OUT <= '1'; -- Bit de decalage
            ELSIF k <= 25 THEN
                t_SD_OUT <= '0'; -- 24 bits utiles
            ELSE
                t_SD_OUT <= '1'; -- 7 bits ignores
            END IF;
        END LOOP;

        WAIT;

    END PROCESS;

END ARCHITECTURE;







