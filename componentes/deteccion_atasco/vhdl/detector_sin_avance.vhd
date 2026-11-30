library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Estima falta de avance a partir de distancias; no mide las ruedas.
-- Solo observa muestras nuevas y compara contra una referencia fija.
entity detector_sin_avance is
    generic (RELOJ_HZ : positive := 50000000;
             ESPERA_MS : positive := 10000;
             CAMBIO_CM : natural := 3);
    port (clk, habilitar : in std_logic;
          frente_cm, derecha_cm, atras_cm, izquierda_cm : in std_logic_vector(8 downto 0);
          validos, nuevos : in std_logic_vector(3 downto 0);
          atasco : out std_logic);
end entity;
architecture rtl of detector_sin_avance is
    type medidas_t is array (0 to 3) of integer range 0 to 511;
    signal medidas, referencia : medidas_t := (others => 0);
    signal activo, detectado : std_logic := '0';
    signal ciclos : natural range 0 to RELOJ_HZ/1000-1 := 0;
    signal milisegundos : natural range 0 to ESPERA_MS := 0;
begin
    medidas(0) <= to_integer(unsigned(frente_cm));
    medidas(1) <= to_integer(unsigned(derecha_cm));
    medidas(2) <= to_integer(unsigned(atras_cm));
    medidas(3) <= to_integer(unsigned(izquierda_cm));
    atasco <= detectado when habilitar='1' and validos="1111" else '0';
    process(clk)
        variable cambio : boolean;
    begin
        if rising_edge(clk) then
            cambio := false;
            for k in 0 to 3 loop
                if nuevos(k)='1' and abs(medidas(k)-referencia(k))>CAMBIO_CM then
                    cambio := true;
                end if;
            end loop;
            if habilitar='0' or validos/="1111" then
                activo<='0'; detectado<='0'; ciclos<=0; milisegundos<=0;
            elsif activo='0' or cambio then
                referencia<=medidas;
                activo<='1'; detectado<='0'; ciclos<=0; milisegundos<=0;
            elsif detectado='0' then
                if ciclos=RELOJ_HZ/1000-1 then
                    ciclos<=0;
                    if milisegundos=ESPERA_MS-1 then
                        milisegundos<=ESPERA_MS; detectado<='1';
                    else
                        milisegundos<=milisegundos+1;
                    end if;
                else
                    ciclos<=ciclos+1;
                end if;
            end if;
        end if;
    end process;
end architecture;
