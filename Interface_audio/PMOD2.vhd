
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

ENTITY PMOD IS
PORT(

    CLOCK : IN std_logic;
    RESET : IN std_logic;

    SW : IN std_logic_vector(7 downto 0); --voir avec Yassine a quoi ca sert 
                                        -- pas sure que ça soit ici qu il faut le definir 

    ADC_SDOUT : IN std_logic;

    DAC_SDIN : OUT std_logic;

    ADDA_MCLK : OUT std_logic; -- renommer dans mon adc driver 
    ADDA_LRCK : OUT std_logic;
    ADDA_SCLK : OUT std_logic;

    DAC_OE : OUT std_logic;

    CLK_1Hz : OUT std_logic; -- voir avec Yassine pour qu il explique le fonctionnement des horloges 
    CLK_10Hz : OUT std_logic
);
END PMOD;


ARCHITECTURE structural OF PMOD IS


-- =====================================================
-- ADC DRIVER
-- =====================================================

COMPONENT ADC_Driver
PORT(
    ADC_SDOUT : IN std_logic;
    LRCK, SCLK : IN std_logic;
    rst : IN std_logic;

    left, right : OUT std_logic_vector(23 downto 0);
    OE : OUT std_logic
);
END COMPONENT;


-- =====================================================
-- DAC DRIVER
-- =====================================================

COMPONENT DAC_Driver -- voir avec mateo si il a bien renommer comme ca 
PORT(
    DAC_SDIN : OUT std_logic;
    LRCK, SCLK : IN std_logic;
    rst : IN std_logic;

    left, right : IN std_logic_vector(23 downto 0);
    LOAD : IN std_logic;
    OE : OUT std_logic
);
END COMPONENT;


-- =====================================================
-- UNITE DE TRAITEMENT
-- =====================================================

COMPONENT Unite_traitement
PORT(
    left_IN, right_IN : IN std_logic_vector(23 downto 0);
    left_OUT, right_OUT : OUT std_logic_vector(23 downto 0);

    OE : OUT std_logic;
    LOAD : IN std_logic;

    clk, rst : IN std_logic;
    SW : IN std_logic_vector(7 downto 0)
);
END COMPONENT;


-- =====================================================
-- UNITE DE CONTROLE
-- =====================================================

COMPONENT Unite_control
PORT(
    ADC_OE, PU_OE : IN std_logic;

    PU_LOAD, DAC_LOAD : OUT std_logic;

    clk, rst : IN std_logic
);
END COMPONENT;


-- =====================================================
-- TIMER
-- =====================================================

COMPONENT Timer
PORT(
    CLOCK : IN std_logic;
    RESET : IN std_logic;

    ADDA_MCLK : OUT std_logic;
    ADDA_SCLK : OUT std_logic;
    ADDA_LRCK : OUT std_logic
);
END COMPONENT;


-- =====================================================
-- CLOCK GENERATOR
-- =====================================================

COMPONENT Clock_generator
PORT(
    CLK_100MHz : IN std_logic;
    RESET : IN std_logic;

    CLK_1Hz : OUT std_logic;
    CLK_10Hz : OUT std_logic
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
    SD_OUT => ADC_SDOUT,
    LRCK => s_ADDA_LRCK,
    SCLK => s_ADDA_SCLK,
    rst => RESET,

    left => SDATAL_ADC,
    right => SDATAR_ADC,
    OE => ADC_OE
);


-- =====================================================
-- DAC DRIVER
-- =====================================================

DAC : DAC_Driver
PORT MAP(
    SD_IN => DAC_SDIN,
    LRCK => s_ADDA_LRCK,
    SCLK => s_ADDA_SCLK,
    rst => RESET,

    left => SDATAL_DAC,
    right => SDATAR_DAC,
    LOAD => DAC_LOAD,
    OE => DAC_OE
);


-- =====================================================
-- UNITE DE TRAITEMENT
-- =====================================================

UT : Unite_traitement
PORT MAP(
    left_IN => SDATAL_ADC,
    right_IN => SDATAR_ADC,

    left_OUT => SDATAL_DAC,
    right_OUT => SDATAR_DAC,

    OE => PU_OE,
    LOAD => PU_LOAD,

    clk => s_ADDA_SCLK,
    rst => RESET,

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

    clk => s_ADDA_SCLK,
    rst => RESET
);


-- =====================================================
-- TIMER
-- =====================================================

TIMER_INST : Timer
PORT MAP(
    CLOCK => CLOCK,
    RESET => RESET,

    ADDA_MCLK => s_ADDA_MCLK,
    ADDA_SCLK => s_ADDA_SCLK,
    ADDA_LRCK => s_ADDA_LRCK
);


-- =====================================================
-- CLOCK GENERATOR
-- =====================================================

CLK_G : Clock_generator
PORT MAP(
    CLK_100MHz => CLOCK,
    RESET => RESET,

    CLK_1Hz => s_CLK_1Hz,
    CLK_10Hz => s_CLK_10Hz
);


-- =====================================================
-- AFFECTATION DES SORTIES
-- =====================================================

ADDA_MCLK <= s_ADDA_MCLK;
ADDA_SCLK <= s_ADDA_SCLK;
ADDA_LRCK <= s_ADDA_LRCK;

CLK_1Hz <= s_CLK_1Hz;
CLK_10Hz <= s_CLK_10Hz;


END ARCHITECTURE;
