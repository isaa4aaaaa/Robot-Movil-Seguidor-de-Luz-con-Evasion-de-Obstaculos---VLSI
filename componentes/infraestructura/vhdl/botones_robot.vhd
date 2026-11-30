library ieee;
use ieee.std_logic_1164.all;

entity botones_robot is
    generic (RELOJ_HZ : positive := 50000000);
    port (
        clk, key0_n, key1_n, pulsador_n, en_espera : in std_logic;
        inicio, detener : out std_logic
    );
end entity;

architecture rtl of botones_robot is
    constant REBOTE : positive := RELOJ_HZ / 50; -- 20 ms
    signal pulsador_1, pulsador_2, estable : std_logic := '0';
    signal cuenta : natural range 0 to REBOTE-1 := 0;
    signal pulso : std_logic := '0';
    signal inicio_key, detener_key : std_logic;
begin
    teclas : entity work.botones_navegacion
        port map (clk=>clk, key0_n=>key0_n, key1_n=>key1_n,
                  inicio=>inicio_key, detener=>detener_key);
    -- La FSM indica si esta parada: no se conserva una habilitacion antigua
    -- despues de un fallo. Una pulsacion en marcha siempre tiene prioridad.
    detener <= detener_key or (pulso and not en_espera);
    inicio <= (inicio_key or (pulso and en_espera)) and not detener_key;
    process(clk)
    begin
        if rising_edge(clk) then
            pulsador_1<=pulsador_n;
            pulsador_2<=pulsador_1;
            pulso<='0';
            if pulsador_2=estable then
                cuenta<=0;
            elsif cuenta=REBOTE-1 then
                cuenta<=0;
                estable<=pulsador_2;
                if pulsador_2='0' then pulso<='1'; end if;
            else
                cuenta<=cuenta+1;
            end if;
        end if;
    end process;
    -- estable arranca en 0: si se enciende con el boton presionado,
    -- primero hay que soltarlo y volverlo a pulsar.
end architecture;
