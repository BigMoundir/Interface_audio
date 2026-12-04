-- testbench du DAC
library IEEE;
use IEEE.std_logic_1164.all;

ENTITY DAC_Driver_tb IS
END DAC_Driver_tb;

ARCHITECTURE test of DAC_Driver_tb is


    component DAC_driver
    PORT(
        DAC_SDIN : OUT std_logic;
        OE : OUT std_logic;
        DAC_LRCK, DAC_SCLK: IN std_logic;
        RESET:IN std_logic;
        SDATAL_DAC, SDATAR_DAC: IN std_logic_vector(23 downto 0);
        DAC_LOAD : IN std_logic
    );
    end component;

    SIGNAL DAC_SDIN : std_logic;
    SIGNAL OE : std_logic;
    SIGNAL DAC_LRCK: std_logic;
    SIGNAL DAC_SCLK : std_logic;
    SIGNAL RESET : std_logic;
    SIGNAL SDATAL_DAC : std_logic_vector(23 downto 0);
    SIGNAL SDATAR_DAC : std_logic_vector(23 downto 0);
    SIGNAL DAC_LOAD : std_logic;

BEGIN


    -- branchage DAC
    DAC_Driver : DAC_driver
    port map(
            DAC_SDIN => DAC_SDIN,
            OE => OE,
            DAC_LRCK => DAC_LRCK,
            DAC_SCLK => DAC_SCLK,
            RESET => RESET,
            SDATAL_DAC => SDATAL_DAC,
            SDATAR_DAC => SDATAR_DAC,
            DAC_LOAD => DAC_LOAD
    );

    gene_sclk : PROCESS
    BEGIN
        DAC_SCLK <= '1'; wait for 5 ns;
        DAC_SCLK <= '0'; wait for 5 ns;
    END PROCESS gene_clk;  

    gene_rlck : PROCESS
    BEGIN
        DAC_LRCK <= '1'; wait for 120 ns;
        DAC_LRCK <= '0'; wait for 120 ns;
    END PROCESS gene_clk;  
        
    traitement_test : PROCESS
    BEGIN

        SDATAL_DAC <= '1'
        SDATAR_DAC <= '1'
        for i in 1 to 3 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        DAC_LOAD <= '1'
        for i in 1 to 3 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        --
        RESET <= '1'
        DAC_LOAD <= '1'
        for i in 1 to 3 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        --
        RESET <= '0'
        DAC_LOAD <= '0'
        for i in 1 to 3 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        SDATAL_DAC <= '0'
        SDATAR_DAC <= '0'
        for i in 1 to 3 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        --
        DAC_LOAD <= '1'
        SDATAL_DAC <= '1'
        SDATAR_DAC <= '0'
        for i in 1 to 24 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        SDATAL_DAC <= '0'
        SDATAR_DAC <= '1'
        for i in 1 to 24 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

        SDATAL_DAC <= '0'
        SDATAR_DAC <= '0'
        for i in 1 to 24 loop 
            wait until rising_edge(DAC_SCLK);    
        end loop;

    END PROCESS traitement_test;  
END test;
