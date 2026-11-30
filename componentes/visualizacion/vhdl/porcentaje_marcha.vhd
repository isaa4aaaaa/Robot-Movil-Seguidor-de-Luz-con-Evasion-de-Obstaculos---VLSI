library ieee;
use ieee.std_logic_1164.all;

-- Para la marcha fija al 50 %. HEX1: decenas; HEX0: unidades.
-- No representa velocidad medida. Segmentos y punto activos en bajo.
entity porcentaje_marcha is
    port (habilitar : in std_logic;
          hex0, hex1 : out std_logic_vector(7 downto 0));
end entity;
architecture rtl of porcentaje_marcha is
begin
    hex0 <= "11000000";
    hex1 <= "10010010" when habilitar='1' else "11000000";
end architecture;
