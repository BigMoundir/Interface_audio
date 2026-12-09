
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

ENTITY ADC_Driver IS
PORT(
    ADC_SDOUT : IN std_logic;
    ADC_LRCK, ADC_SCLK : IN std_logic;
    RESET : IN std_logic;
    SDATAL_ADC, SDATAR_ADC : OUT std_logic_vector(23 downto 0);
    OE : OUT std_logic
);
END ADC_Driver;

ARCHITECTURE behavioral OF ADC_Driver IS

    TYPE liste_etat IS (E0, E1, E2, E3);
    SIGNAL etat : liste_etat := E0;

    SIGNAL cnt : integer range 0 to 31 := 0;

    SIGNAL reg_left  : std_logic_vector(23 downto 0) := (others => '0');
    SIGNAL reg_right : std_logic_vector(23 downto 0) := (others => '0');

    SIGNAL left_ready  : std_logic := '0';
    SIGNAL right_ready : std_logic := '0';

BEGIN


    P1 : PROCESS(ADC_SCLK, RESET)
    BEGIN
        IF RESET = '1' THEN
            etat <= E0;

        ELSIF rising_edge(ADC_SCLK) THEN

            case etat is 
                when E0 => IF ADC_LRCK ='1' THEN etat <= E1;END IF;
                when E1 => IF ADC_LRCK ='0' THEN etat <= E2;END IF;
                when E2 => IF ADC_LRCK ='1' THEN etat <= E3;END IF;
                when E3 =>  etat <= E0;
            END CASE;

        END IF;
    END PROCESS;

   
    P2 : PROCESS(ADC_SCLK, RESET)
    BEGIN

        IF RESET = '1' THEN

            cnt <= 0;

            reg_left <= (others => '0');
            reg_right <= (others => '0');

            left_ready <= '0';
            right_ready <= '0';

        ELSIF rising_edge(ADC_SCLK) THEN

            CASE etat IS

                WHEN E0 => cnt <= 0;

                WHEN E1 =>

                    IF cnt >= 1 AND cnt < 25 THEN
                        reg_left(24-cnt) <= ADC_SDOUT;
                    END IF;

                    IF cnt = 31 THEN
                        cnt <= 0;
                        left_ready <= '1';
                    ELSE
                        cnt <= cnt + 1;
                    END IF;

                WHEN E2 =>

                    IF cnt >= 1 AND cnt < 25 THEN
                        reg_right(24-cnt) <= ADC_SDOUT;
                    END IF;

                    IF cnt = 31 THEN
                        cnt <= 0;
                        right_ready <= '1';
                    ELSE
                        cnt <= cnt + 1;
                    END IF;

                WHEN E3 =>
                    cnt <= 0;
                    left_ready <= '0';
                    right_ready <= '0';

            END CASE;

        END IF;

    END PROCESS;

    -- Sorties
    SDATAL_ADC <= reg_left;
    SDATAR_ADC <= reg_right;

    OE <= '1' WHEN left_ready = '1' AND right_ready = '1'
          ELSE '0';

END ARCHITECTURE;
