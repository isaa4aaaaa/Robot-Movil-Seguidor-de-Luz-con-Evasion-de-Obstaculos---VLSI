library ieee;
use ieee.std_logic_1164.all;
entity robot_seguidor_luz_control is
    port (clk,inicio,detener : in std_logic;
        luz : in std_logic_vector(3 downto 0);
        frente_cm,derecha_cm,atras_cm,izquierda_cm : in std_logic_vector(8 downto 0);
        validos,nuevos : in std_logic_vector(3 downto 0);
        orden : out std_logic_vector(2 downto 0);
        permiso,en_espera : out std_logic;
        duty_marcha : out std_logic_vector(7 downto 0);
        leds : out std_logic_vector(6 downto 0));
end entity;
architecture rtl of robot_seguidor_luz_control is
    signal orden_i : std_logic_vector(2 downto 0);
    signal permiso_i, vigilar, atasco : std_logic;
begin
    orden<=orden_i; permiso<=permiso_i;
    vigilar<='1' when orden_i="001" and permiso_i='1' else '0';
    detector: entity work.detector_sin_avance
        port map (clk=>clk,habilitar=>vigilar,
            frente_cm=>frente_cm,derecha_cm=>derecha_cm,atras_cm=>atras_cm,izquierda_cm=>izquierda_cm,
            validos=>validos,nuevos=>nuevos,atasco=>atasco);
    control: entity work.navegacion_entrega
        generic map (RETRO_MS=>600,GIRO_MS=>250)
        port map (clk=>clk,inicio=>inicio,detener=>detener,solicitar_escape=>atasco,luz=>luz,
            frente_cm=>frente_cm,derecha_cm=>derecha_cm,atras_cm=>atras_cm,izquierda_cm=>izquierda_cm,
            validos=>validos,nuevos=>nuevos,orden=>orden_i,permiso=>permiso_i,en_espera=>en_espera,
            duty_marcha=>duty_marcha,leds=>leds);
end architecture;
