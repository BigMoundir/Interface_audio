-- testbench de l'UC
library IEEE;
use IEEE.std_logic_1164.all;

ENTITY Archi_pmod_tb IS
END Archi_pmod_tb;


ARCHITECTURE test of Archi_pmod_tb is

    component Archi_pmod
    PORT(
        CLOCK : IN std_logic;
        RESET : IN std_logic;

        SW : IN std_logic_vector(7 downto 0);

        ADC_SDOUT : IN std_logic;
        DAC_SDIN : OUT std_logic;

        ADDA_MCLK : OUT std_logic; 
        ADDA_LRCK : OUT std_logic;
        ADDA_SCLK : OUT std_logic;

        DAC_OE : OUT std_logic;

        CLK_1Hz : OUT std_logic; 
        CLK_10Hz : OUT std_logic
    );
    end component;

    SIGNAL CLOCK : std_logic := '0';
    SIGNAL RESET : std_logic := '0';
    

    SIGNAL SW : std_logic_vector(7 downto 0) := (others => '0');

    SIGNAL ADC_SDOUT : std_logic := '0';
    SIGNAL DAC_SDIN : std_logic;

    SIGNAL ADDA_MCLK : std_logic; 
    SIGNAL ADDA_LRCK : std_logic;
    SIGNAL ADDA_SCLK : std_logic;

    SIGNAL DAC_OE : std_logic;

    SIGNAL CLK_1Hz : std_logic; 
    SIGNAL CLK_10Hz : std_logic;


BEGIN

    -- branchage archi pmod
    comp_Pmod : Archi_pmod
    port map(
            CLOCK => CLOCK,
            RESET => RESET,
            SW => SW,
            ADC_SDOUT => ADC_SDOUT,
            DAC_SDIN => DAC_SDIN,
            ADDA_MCLK => ADDA_MCLK,
            ADDA_LRCK => ADDA_LRCK,
            ADDA_SCLK => ADDA_SCLK,
            DAC_OE => DAC_OE,
            CLK_1Hz => CLK_1Hz,
            CLK_10Hz => CLK_10Hz
    );

    generation_clk : process
    begin
        CLOCK <= '0';
        wait for 1 ns;
        CLOCK <= '1';
        wait for 1 ns;
    end process generation_clk;

    generation_rst: process 
    begin
        RESET <= '1';
        wait for 20 ns;
        RESET <= '0';
        wait;
    end process generation_rst;

-- =============

    generation_bus : PROCESS
    BEGIN

        WAIT FOR 256 ns;


        -- Canal gauche
        FOR k IN 0 TO 31 LOOP
            WAIT UNTIL falling_edge(ADDA_SCLK);

            IF k = 0 THEN
                ADC_SDOUT <= '0'; -- Bit de decalage
            ELSIF k <= 25 THEN
                ADC_SDOUT <= '1'; -- 24 bits utiles
            ELSE
                ADC_SDOUT <= '0'; -- 7 bits ignores
            END IF;
        END LOOP;

     

        -- Canal droit
        FOR k IN 0 TO 31 LOOP
            WAIT UNTIL falling_edge(ADDA_SCLK);

            IF k = 0 THEN
                ADC_SDOUT <= '1'; -- Bit de decalage
            ELSIF k <= 25 THEN
                ADC_SDOUT <= '0'; -- 24 bits utiles
            ELSE
                ADC_SDOUT <= '1'; -- 7 bits ignores
            END IF;
        END LOOP;


    END PROCESS generation_bus;


END test;
