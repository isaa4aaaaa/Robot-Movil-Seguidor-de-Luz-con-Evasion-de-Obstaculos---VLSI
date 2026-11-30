library ieee;
use ieee.std_logic_1164.all;

-- Una maniobra de 1 s al 50 %. El selector se captura al iniciar.
entity calibrar_movimiento is
    generic (RELOJ_HZ : positive := 50000000);
    port (clk, inicio, detener : in std_logic;
          selector : in std_logic_vector(2 downto 0);
          en_espera, permiso : out std_logic;
          orden : out std_logic_vector(2 downto 0);
          duty_marcha : out std_logic_vector(7 downto 0);
          leds : out std_logic_vector(6 downto 0));
end entity;
architecture rtl of calibrar_movimiento is
    type estado_t is (espera, pausa, marcha);
    signal estado : estado_t := espera;
    signal cuenta : natural range 0 to RELOJ_HZ-1 := 0;
    signal sel1, sel2, elegida : std_logic_vector(2 downto 0) := "000";
begin
    en_espera<='1' when estado=espera else '0';
    duty_marcha<=x"80";
    permiso<='1' when estado=marcha and detener='0' else '0';
    orden<=elegida when estado=marcha and detener='0' else "000";
    leds<="0000001" when estado=espera else "0001000" when estado=pausa else "0000100";
    process(clk)
    begin
        if rising_edge(clk) then
            sel1<=selector; sel2<=sel1;
            if detener='1' then estado<=espera; cuenta<=0;
            else
                case estado is
                    when espera =>
                        cuenta<=0;
                        if inicio='1' and (sel2="001" or sel2="010" or sel2="011" or sel2="100") then
                            elegida<=sel2; estado<=pausa;
                        end if;
                    when pausa =>
                        if cuenta=RELOJ_HZ/5-1 then cuenta<=0; estado<=marcha;
                        else cuenta<=cuenta+1; end if;
                    when marcha =>
                        if cuenta=RELOJ_HZ-1 then cuenta<=0; estado<=espera;
                        else cuenta<=cuenta+1; end if;
                end case;
            end if;
        end if;
    end process;
end architecture;
