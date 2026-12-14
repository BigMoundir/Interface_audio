
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

ENTITY Archi_pmod IS
PORT(
    CLOCK : IN std_logic;
    RESET : IN std_logic;

    SW : IN std_logic_vector(7 downto 0);
                                        
    ADC_SDOUT : IN std_logic;
    DAC_SDIN : OUT std_logic;

    ADDA_MCLK : OUT std_logic; 
    ADDA_LRCK : OUT std_logic;
    ADDA_SCLK : OUT std_logic;

    ADIN_MCLK : OUT std_logic;
    ADIN_LRCK : OUT std_logic;
    ADIN_SCLK : OUT std_logic;

    DAC_OE : OUT std_logic;

    CLK_1Hz : OUT std_logic; 
    CLK_10Hz : OUT std_logic
);
END Archi_pmod;


ARCHITECTURE structural OF Archi_pmod IS

-- =====================================================
-- ADC DRIVER
-- =====================================================

COMPONENT ADC_Driver
PORT(
    ADC_SDOUT : IN std_logic;
    ADC_LRCK, ADC_SCLK : IN std_logic;
    RESET : IN std_logic;
    SDATAL_ADC, SDATAR_ADC : OUT std_logic_vector(23 downto 0);
    OE : OUT std_logic
);
END COMPONENT;


-- =====================================================
-- DAC DRIVER
-- =====================================================

COMPONENT DAC_driver 
PORT(
    DAC_SDIN : OUT std_logic;
    OE : OUT std_logic;
    DAC_LRCK, DAC_SCLK: IN std_logic;
    RESET:IN std_logic;
    SDATAL_DAC, SDATAR_DAC: IN std_logic_vector(23 downto 0);
    LOAD : IN std_logic
);
END COMPONENT;


-- =====================================================
-- UNITE DE TRAITEMENT
-- =====================================================

COMPONENT Unite_traitement
PORT(
    SDATAL_ADC, SDATAR_ADC: IN std_logic_vector(23 downto 0);
    SDATAL_DAC, SDATAR_DAC: OUT std_logic_vector(23 downto 0);
    OE : OUT std_logic;
    LOAD : IN std_logic;
    CLK,RESET : IN std_logic;
    SW :IN std_logic_vector(7 downto 0)
);
END COMPONENT;


-- =====================================================
-- UNITE DE CONTROLE
-- =====================================================

COMPONENT Unite_control
PORT(
    ADC_OE, PU_OE : IN std_logic;
    PU_LOAD, DAC_LOAD : OUT std_logic;
    SCLK,RESET : IN std_logic
);
END COMPONENT;



-- =====================================================
-- CLOCK GENERATOR
-- =====================================================

COMPONENT Clock_generator
	Port (  
		reset : in std_logic;
		clk_1Hz : out std_logic;
		clk_10Hz : out std_logic;
		clk_100MHz : in std_logic;           
		ADDA_LRCK : out std_logic;
		ADDA_MCLK : out std_logic;
		ADDA_SCLK : out std_logic
	);
END COMPONENT;


-- =====================================================
-- SIGNAUX INTERNES
-- =====================================================

SIGNAL SDATAL_ADC : std_logic_vector(23 downto 0);
SIGNAL SDATAR_ADC : std_logic_vector(23 downto 0);

SIGNAL SDATAL_DAC : std_logic_vector(23 downto 0);
SIGNAL SDATAR_DAC : std_logic_vector(23 downto 0);

SIGNAL ADC_OE : std_logic;
SIGNAL PU_OE : std_logic;

SIGNAL PU_LOAD : std_logic;
SIGNAL DAC_LOAD : std_logic;

SIGNAL s_ADDA_MCLK : std_logic;
SIGNAL s_ADDA_SCLK : std_logic;
SIGNAL s_ADDA_LRCK : std_logic;

SIGNAL s_CLK_1Hz : std_logic;
SIGNAL s_CLK_10Hz : std_logic;

BEGIN


-- =====================================================
-- ADC DRIVER
-- =====================================================

ADC : ADC_Driver
PORT MAP(
    ADC_SDOUT => ADC_SDOUT,
    ADC_LRCK => s_ADDA_LRCK,
    ADC_SCLK => s_ADDA_SCLK,
    RESET => RESET,
    SDATAL_ADC => SDATAL_ADC,
    SDATAR_ADC => SDATAR_ADC,
    OE => ADC_OE
);


-- =====================================================
-- DAC DRIVER
-- =====================================================

DAC : DAC_Driver
PORT MAP(
    DAC_SDIN => DAC_SDIN,
    OE => DAC_OE,
    DAC_LRCK => s_ADDA_LRCK,
    DAC_SCLK => s_ADDA_SCLK,
    RESET => RESET,
    SDATAL_DAC => SDATAL_DAC,
    SDATAR_DAC => SDATAR_DAC,
    LOAD => DAC_LOAD

);


-- =====================================================
-- UNITE DE TRAITEMENT
-- =====================================================

UT : Unite_traitement
PORT MAP(
    SDATAL_ADC => SDATAL_ADC,
    SDATAR_ADC => SDATAR_ADC,

    SDATAL_DAC => SDATAL_DAC,
    SDATAR_DAC => SDATAR_DAC,

    OE => PU_OE,
    LOAD => PU_LOAD,

    CLK => s_ADDA_SCLK,
    RESET => RESET,

    SW => SW
);


-- =====================================================
-- UNITE DE CONTROLE
-- =====================================================

UC : Unite_control
PORT MAP(
    ADC_OE => ADC_OE,
    PU_OE => PU_OE,
    PU_LOAD => PU_LOAD,
    DAC_LOAD => DAC_LOAD,
    SCLK => s_ADDA_SCLK,
    RESET => RESET
);




-- =====================================================
-- CLOCK GENERATOR
-- =====================================================

CLK_G : Clock_generator
PORT MAP(
    CLK_100MHz => CLOCK,
    RESET => RESET,
	clk_1Hz => s_CLK_1Hz,
	clk_10Hz => s_CLK_10Hz,
    ADDA_MCLK => s_ADDA_MCLK,
    ADDA_SCLK => s_ADDA_SCLK,
    ADDA_LRCK => s_ADDA_LRCK
);


-- =====================================================
-- AFFECTATION DES SORTIES
-- =====================================================

ADDA_MCLK <= s_ADDA_MCLK;
ADDA_SCLK <= s_ADDA_SCLK;
ADDA_LRCK <= s_ADDA_LRCK;

ADIN_MCLK <= s_ADDA_MCLK;
ADIN_SCLK <= s_ADDA_SCLK;
ADIN_LRCK <= s_ADDA_LRCK;

CLK_1Hz <= s_CLK_1Hz;
CLK_10Hz <= s_CLK_10Hz;


END ARCHITECTURE;
