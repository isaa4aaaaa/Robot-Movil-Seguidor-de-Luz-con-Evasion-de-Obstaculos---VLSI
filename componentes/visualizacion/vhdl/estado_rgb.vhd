library ieee;
use ieee.std_logic_1164.all;

-- RGB de anodo comun: cero enciende cada color, uno lo apaga.
entity estado_rgb is
    port (leds : in std_logic_vector(6 downto 0);
          rojo_n, verde_n, azul_n : out std_logic);
end entity;
architecture rtl of estado_rgb is
begin
    process(leds)
        variable rgb : std_logic_vector(2 downto 0); -- R G B activos altos
    begin
        rgb:="000";
        if leds(5)='1' then rgb:="101";    -- datos invalidos: magenta
        elsif leds(6)='1' then rgb:="111"; -- Escape: blanco, incluidas pausas
        elsif leds(0)='1' then rgb:="001"; -- Espera: azul
        elsif leds(1)='1' then rgb:="110"; -- Buscar: amarillo
        elsif leds(2)='1' then rgb:="010"; -- Seguir: verde
        elsif leds(3)='1' then rgb:="100"; -- Evadir: rojo
        elsif leds(4)='1' then rgb:="011"; -- Girar: cian
        end if;
        rojo_n<=not rgb(2); verde_n<=not rgb(1); azul_n<=not rgb(0);
    end process;
end architecture;
