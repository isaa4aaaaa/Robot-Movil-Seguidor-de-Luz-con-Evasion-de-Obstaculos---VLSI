library ieee;
use ieee.std_logic_1164.all;
entity prueba_explora_larga_control is
    port (clk,inicio,detener : in std_logic;
        luz : in std_logic_vector(3 downto 0);
        frente_cm,derecha_cm,atras_cm,izquierda_cm : in std_logic_vector(8 downto 0);
        validos,nuevos : in std_logic_vector(3 downto 0);
        orden : out std_logic_vector(2 downto 0);
        permiso,en_espera : out std_logic;
        duty_marcha : out std_logic_vector(7 downto 0);
        leds : out std_logic_vector(6 downto 0));
end entity;
architecture rtl of prueba_explora_larga_control is
begin
    control: entity work.navegacion_explora
        generic map (RETRO_MS=>1200,GIRO_MS=>550)
        port map (clk=>clk,inicio=>inicio,detener=>detener,luz=>luz,
            frente_cm=>frente_cm,derecha_cm=>derecha_cm,atras_cm=>atras_cm,izquierda_cm=>izquierda_cm,
            validos=>validos,nuevos=>nuevos,orden=>orden,permiso=>permiso,en_espera=>en_espera,
            duty_marcha=>duty_marcha,leds=>leds);
end architecture;
