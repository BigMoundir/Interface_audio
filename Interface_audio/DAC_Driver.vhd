library IEEE;
use IEEE.std_logic_1164.all;

Entity DAC_driver is
    PORT(
        DAC_SDIN : OUT std_logic;
        OE : OUT std_logic;
        DAC_LRCK, DAC_SCLK: IN std_logic;
        RESET:IN std_logic;
        SDATAL_DAC, SDATAR_DAC: IN std_logic_vector(23 downto 0);
        LOAD : IN std_logic
    );
END DAC_driver;

ARCHITECTURE behavioral OF DAC_driver IS

TYPE liste_etat IS (E0,E1,E2,E3);
SIGNAL etat : liste_etat;
SIGNAL compteur : INTEGER RANGE 0 TO 23 := 0;
SIGNAL lrck_prev : std_logic := '0';

BEGIN

    P1 : process (DAC_SCLK, RESET)
    BEGIN
        IF RESET ='1' THEN etat <= E0;

        ELSIF rising_edge(DAC_SCLK) THEN
            CASE etat IS
                WHEN E0 => IF LOAD ='1' THEN etat <= E1; END IF;

                WHEN E1 => IF DAC_LRCK = '1' THEN etat <= E2;
                    ELSIF DAC_LRCK = '0' THEN etat <= E3;END IF;

                -- une fois lance on reste en E2/E3 : le DAC a besoin d'un flux continu,
                -- sinon on coupait le debut d'un canal quand LOAD retombait
                WHEN E2 =>
                    IF DAC_LRCK = '0' THEN
                        etat <= E3;
                    END IF;

                WHEN E3 =>
                    IF DAC_LRCK = '1' THEN
                        etat <= E2;
                    END IF;

                WHEN others => etat <= E0;
            END CASE;
        END IF;
    END process P1;

    P2 : PROCESS(DAC_SCLK, RESET)
    BEGIN

        IF RESET ='1' THEN
            OE <= '0';
            DAC_SDIN <= '0';

        -- le CS4344 lit SDIN sur front montant (setup/hold 20 ns dans la doc)
        -- donc on change la donnee sur le front descendant
        ELSIF falling_edge(DAC_SCLK) THEN

            IF etat = E0 THEN
                OE <= '0';
                DAC_SDIN <= '0';

            ELSIF etat = E1 THEN
                OE <= '0';
                DAC_SDIN <= '0';

            ELSIF etat = E2 THEN
                OE <= '1';
                DAC_SDIN <= SDATAL_DAC(23 - compteur);

            ELSIF etat = E3 THEN
                OE <= '1';
                DAC_SDIN <= SDATAR_DAC(23 - compteur);

            ELSE
                OE <= '0';
                DAC_SDIN <= '0';

            END IF;
        END IF;
    END PROCESS P2;



    P3_compteur : PROCESS(DAC_SCLK, RESET)
    BEGIN

        IF RESET ='1' THEN
            compteur  <= 0;
            lrck_prev <= '0';

        ELSIF rising_edge(DAC_SCLK) THEN

            -- remise a 0 a chaque changement de LRCK (gauche ET droite)
            -- avant c'etait que sur le front montant -> decalage de 8 bits avec 32 SCLK par canal
            IF (lrck_prev /= DAC_LRCK) THEN
                compteur <= 0;
            ELSIF compteur = 23 THEN
                compteur <= 0;

            ELSE
                compteur <= compteur + 1;

            END IF;

            lrck_prev <= DAC_LRCK;
        END IF;
    END PROCESS P3_compteur;

END behavioral;
