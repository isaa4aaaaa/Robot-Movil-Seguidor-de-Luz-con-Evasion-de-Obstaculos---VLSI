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
    type medidas_t is array(0 to 3) of std_logic_vector(8 downto 0);
    signal medidas : medidas_t;
    signal v, n : std_logic_vector(3 downto 0);
    signal guardadas : medidas_t := (others=>(others=>'0'));
    signal nuevas_validas : std_logic_vector(3 downto 0) := "0000";
begin
    -- La navegacion sustituye cada lectura invalida por 100 cm.
    medidas(0)<=frente_cm when validos(0)='1' else "001100100";
    medidas(1)<=derecha_cm when validos(1)='1' else "001100100";
    medidas(2)<=atras_cm when validos(2)='1' else "001100100";
    medidas(3)<=izquierda_cm when validos(3)='1' else "001100100";
    -- El detector de atasco conserva solo datos reales validos.
    process(clk)
    begin
        if rising_edge(clk) then
            nuevas_validas<=nuevos and validos;
            if nuevos(0)='1' and validos(0)='1' then guardadas(0)<=frente_cm; end if;
            if nuevos(1)='1' and validos(1)='1' then guardadas(1)<=derecha_cm; end if;
            if nuevos(2)='1' and validos(2)='1' then guardadas(2)<=atras_cm; end if;
            if nuevos(3)='1' and validos(3)='1' then guardadas(3)<=izquierda_cm; end if;
        end if;
    end process;
    v<=validos; n<=nuevas_validas;
    orden<=orden_i; permiso<=permiso_i;
    vigilar<='1' when orden_i="001" and permiso_i='1' else '0';
    -- Invalidos reinician el detector de atasco, pero no detienen la navegacion.
    detector: entity work.detector_sin_avance
        port map (clk=>clk, habilitar=>vigilar,
            frente_cm=>guardadas(0), derecha_cm=>guardadas(1),
            atras_cm=>guardadas(2), izquierda_cm=>guardadas(3),
            validos=>v, nuevos=>n, atasco=>atasco);
    control: entity work.navegacion_evasion_frontal
        port map (clk=>clk, inicio=>inicio, detener=>detener,
            solicitar_escape=>atasco, luz=>luz,
            frente_cm=>medidas(0), derecha_cm=>medidas(1),
            atras_cm=>medidas(2), izquierda_cm=>medidas(3),
            validos=>"1111", nuevos=>nuevos,
            orden=>orden_i, permiso=>permiso_i, en_espera=>en_espera,
            duty_marcha=>duty_marcha, leds=>leds);
end architecture;
