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
clk_100MHz : in std_logic;          
ADDA_LRCK : out std_logic;
ADDA_MCLK : out std_logic;
ADDA_SCLK : out std_logic);
end clock_generator;

architecture Behavioral of clock_generator is
signal count_2048 : integer :=0;	signal clk_2048_int : std_logic;
signal count_32 : integer :=0;	signal clk_32_int : std_logic;
signal count_8 : integer range 0 to 10 :=0;	signal clk_8_int : std_logic;
begin

-- synchronisation de l'horloge 100 Hz sur l'horloge principale
--	(celle de la carte) de 100 MHz
ADDA_LRCK <= clk_2048_int;
ADDA_SCLK <= clk_32_int;
ADDA_MCLK <= clk_8_int;
		
		
   divise_2048: process(clk_100MHz,reset)
	begin
		if reset = '1' then
			clk_2048_int <= '0';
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

       divise_32: process(clk_100MHz,reset)
	begin
		if reset = '1' then
			clk_32_int <= '0';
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
    
end Behavioral;
