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
        LOAD : IN std_logic
    );
    end component;

    SIGNAL DAC_SDIN : std_logic;
    SIGNAL OE : std_logic;
    SIGNAL DAC_LRCK: std_logic;
    SIGNAL DAC_SCLK : std_logic;
    SIGNAL RESET : std_logic;
    SIGNAL SDATAL_DAC : std_logic_vector(23 downto 0);
    SIGNAL SDATAR_DAC : std_logic_vector(23 downto 0);
    SIGNAL LOAD : std_logic;

BEGIN


    -- branchage DAC
    uut : DAC_driver
    port map(
            DAC_SDIN => DAC_SDIN,
            OE => OE,
            DAC_LRCK => DAC_LRCK,
            DAC_SCLK => DAC_SCLK,
            RESET => RESET,
            SDATAL_DAC => SDATAL_DAC,
            SDATAR_DAC => SDATAR_DAC,
            LOAD => LOAD
    );

    gene_sclk : PROCESS
    BEGIN
        DAC_SCLK <= '1'; wait for 5 ns;
        DAC_SCLK <= '0'; wait for 5 ns;
    END PROCESS gene_sclk;

    gene_rlck : PROCESS
    BEGIN
        DAC_LRCK <= '1'; wait for 320 ns; -- 320ns = 32 SCLK par phase comme le clock_generator
        DAC_LRCK <= '0'; wait for 320 ns;
    END PROCESS gene_rlck;

    traitement_test : PROCESS
    BEGIN

        -- on reset tout, rien a envoyer
        RESET <= '1';
        LOAD <= '0';
        SDATAL_DAC <= (others => '0');
        SDATAR_DAC <= (others => '0');
        for i in 1 to 3 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- on relache le reset le driver doit repartir propre
        RESET <= '0';
        for i in 1 to 3 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- test 1 - tout a 1 a gauche / tout a 0 a droite pour voir si les 2 canaux sont bien separes
        LOAD <= '1';
        SDATAL_DAC <= (others => '1');
        SDATAR_DAC <= (others => '0');
        for i in 1 to 64 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- test 2 : juste le MSB a gauche, juste le LSB a droite -> verifie l'ordre MSB LSB
        SDATAL_DAC <= "100000000000000000000000";
        SDATAR_DAC <= "000000000000000000000001";
        for i in 1 to 64 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- test 3 motif alterne (1010...) pour voir si des bits se collent ou s'inversent
        SDATAL_DAC <= "101010101010101010101010";
        SDATAR_DAC <= "010101010101010101010101"; 
        for i in 1 to 64 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- test 4 deux valeurs differentes L et R
        SDATAL_DAC <= "000011110000111100001111";
        SDATAR_DAC <= "111100001111000011110000";
        for i in 1 to 64 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- test 5 LOAD a 0 -> le driver continue d'envoyer la derniere valeur
        LOAD <= '0';
        for i in 1 to 32 loop
            wait until rising_edge(DAC_SCLK);
        end loop;

        -- Test 6 : reset en plein milieu pour voir si ca se resynchronise bien apres
        LOAD <= '1';
        SDATAL_DAC <= "000100100011010001010110";
        SDATAR_DAC <= "101010111100110111101111";
        for i in 1 to 15 loop
            wait until rising_edge(DAC_SCLK);
        end loop;
        RESET <= '1';--reset au milieu
        for i in 1 to 5 loop
            wait until rising_edge(DAC_SCLK);
        end loop;
        RESET <= '0';--ca doit repartir propre
        for i in 1 to 64 loop
            wait until rising_edge(DAC_SCLK);
        end loop;
        
        wait;

    END PROCESS traitement_test;
END test;
