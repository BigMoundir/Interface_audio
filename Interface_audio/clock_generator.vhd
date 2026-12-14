---------------------------------------------------
--- project Interface audio
--- Yassine gaspard mathéo
----------------------------------------------------
-- MASTER 1
-- UNIVERSITE DE RENNES 1
-- S. CRAND
----------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;
 
entity clock_generator is
	Port (  
		reset : in std_logic;
		clk_1Hz : out std_logic;
		clk_10Hz : out std_logic;
		clk_100MHz : in std_logic;           
		ADDA_LRCK : out std_logic;
		ADDA_MCLK : out std_logic;
		ADDA_SCLK : out std_logic
	);
end clock_generator;
 
architecture Behavioral of clock_generator is
signal count_2048 : integer :=0;    signal clk_2048_int : std_logic;
signal count_32 : integer :=0;      signal clk_32_int : std_logic;
signal count_8 : integer range 0 to 10 :=0;    signal clk_8_int : std_logic;

signal count_1MHz : integer :=0;    signal clk_1MHz_int : std_logic;
signal count_100kHz : integer :=0;  signal clk_100kHz_int : std_logic;
signal count_10kHz : integer :=0;   signal clk_10kHz_int : std_logic;
signal count_1kHz : integer :=0;    signal clk_1kHz_int : std_logic;
signal count_100Hz : integer :=0;   signal clk_100Hz_int : std_logic;
signal count_10Hz : integer :=0;    signal clk_10Hz_int : std_logic;
signal count_1Hz : integer :=0;     signal clk_1Hz_int : std_logic;
begin
 
ADDA_LRCK <= clk_2048_int;
ADDA_SCLK <= clk_32_int;
ADDA_MCLK <= clk_8_int;
clk_10Hz  <= clk_10Hz_int;
clk_1Hz   <= clk_1Hz_int;
         
    -- diviseur par 2048
    divise_2048: process(clk_100MHz,reset)
    begin
        if reset = '1' then
            clk_2048_int <= '0';
			count_2048 <= 0;
        elsif rising_edge(clk_100MHz) then
            if (count_2048 < 2047)then  
                count_2048 <= count_2048 +1;
            else
                count_2048 <= 0;
            end if;
            if (count_2048 < 1024) then
                clk_2048_int <= '0';
            else
                clk_2048_int <= '1';
            end if;
        end if;
    end process divise_2048;
 
    -- diviseur par 32
    divise_32: process(clk_100MHz,reset)
    begin
        if reset = '1' then
            clk_32_int <= '0';
            count_32 <= 0;
        elsif rising_edge(clk_100MHz) then
            if (count_32 < 31)then  
                count_32 <= count_32 +1;
            else
                count_32 <= 0;
            end if;
            if (count_32 < 16) then
                clk_32_int <= '0';
            else
                clk_32_int <= '1';
            end if;
        end if;
    end process divise_32;
 
    -- diviseur par 8
    divise_8: process(clk_100MHz,reset)
    begin
        if reset = '1' then
            clk_8_int <= '0';
        elsif rising_edge(clk_100MHz) then
            if (count_8 < 7)then  
                count_8 <= count_8 +1;
            else
                count_8 <= 0;
            end if;
            if (count_8 < 4) then
                clk_8_int <= '0';
            else
                clk_8_int <= '1';
            end if;
        end if;
    end process divise_8;

    -- diviseur par 100 (100 MHz -> 1 MHz)
    divise_100: process(clk_100MHz,reset)
    begin
        if reset = '1' then
            clk_1MHz_int <= '0';
        elsif rising_edge(clk_100MHz) then
            if (count_1MHz < 99)then  
                count_1MHz <= count_1MHz +1;
            else
                count_1MHz <= 0;
            end if;
            if (count_1MHz < 50) then
                clk_1MHz_int <= '0';
            else
                clk_1MHz_int <= '1';
            end if;
        end if;
    end process divise_100;

    -- diviseur par 10 (1 MHz -> 100 kHz)
    process(clk_1MHz_int,reset)
    begin
        if reset = '1' then
            clk_100kHz_int <= '0';
        elsif rising_edge(clk_1MHz_int) then
            if (count_100kHz < 4)then  
                count_100kHz <= count_100kHz +1;
            else
                count_100kHz <= 0;
                clk_100kHz_int <= not clk_100kHz_int;
            end if;
        end if;
    end process;

    -- diviseur par 10 (100 kHz -> 10 kHz)
    process(clk_100kHz_int,reset)
    begin
        if reset = '1' then
            clk_10kHz_int <= '0';
        elsif rising_edge(clk_100kHz_int) then
            if (count_10kHz < 4)then  
                count_10kHz <= count_10kHz +1;
            else
                count_10kHz <= 0;
                clk_10kHz_int <= not clk_10kHz_int;
            end if;
        end if;
    end process;

    -- diviseur par 10 (10 kHz -> 1 kHz)
    process(clk_10kHz_int,reset)
    begin
        if reset = '1' then
            clk_1kHz_int <= '0';
        elsif rising_edge(clk_10kHz_int) then
            if (count_1kHz < 4)then  
                count_1kHz <= count_1kHz +1;
            else
                count_1kHz <= 0;
                clk_1kHz_int <= not clk_1kHz_int;
            end if;
        end if;
    end process;
     
    -- diviseur par 10 (1 kHz -> 100 Hz)
    process(clk_1kHz_int,reset)
    begin
        if reset = '1' then
            clk_100Hz_int <= '0';
        elsif rising_edge(clk_1kHz_int) then
            if (count_100Hz < 4)then  
                count_100Hz <= count_100Hz +1;
            else
                count_100Hz <= 0;
                clk_100Hz_int <= not clk_100Hz_int;
            end if;
        end if;
    end process;

    -- diviseur par 10 (100 Hz -> 10 Hz)
    process(clk_100Hz_int,reset)
    begin
        if reset = '1' then
            clk_10Hz_int <= '0';
        elsif rising_edge(clk_100Hz_int) then
            if (count_10Hz < 4)then  
                count_10Hz <= count_10Hz +1;
            else
                count_10Hz <= 0;
                clk_10Hz_int <= not clk_10Hz_int;
            end if;
        end if;
    end process;

    -- diviseur par 10 (10 Hz -> 1 Hz)
    process(clk_10Hz_int,reset)
    begin
        if reset = '1' then
            clk_1Hz_int <= '0';
        elsif rising_edge(clk_10Hz_int) then
            if (count_1Hz < 4)then  
                count_1Hz <= count_1Hz +1;
            else
                count_1Hz <= 0;
                clk_1Hz_int <= not clk_1Hz_int;
            end if;
        end if;
    end process;
     
end Behavioral;
