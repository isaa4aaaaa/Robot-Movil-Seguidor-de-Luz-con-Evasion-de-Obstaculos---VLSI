library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Evasion por exploracion con solicitud externa de escape por falta de avance.
-- Los giros son temporizados, no angulos medidos.
entity navegacion_entrega is
    generic (RELOJ_HZ : positive := 50000000;
             RETRO_MS : positive := 600; GIRO_MS : positive := 250);
    port (clk,inicio,detener,solicitar_escape : in std_logic;
          luz : in std_logic_vector(3 downto 0);
          frente_cm,derecha_cm,atras_cm,izquierda_cm : in std_logic_vector(8 downto 0);
          validos,nuevos : in std_logic_vector(3 downto 0);
          orden : out std_logic_vector(2 downto 0);
          permiso,en_espera : out std_logic;
          duty_marcha : out std_logic_vector(7 downto 0);
          leds : out std_logic_vector(6 downto 0));
end entity;
architecture rtl of navegacion_entrega is
    type estado_t is (espera, buscar_giro, buscar_pausa, avanzar, parar_obstaculo,
        retroceder, parar_atras, explorar_izq, medir_izq, explorar_der,
        medir_der, elegir, volver_izq, medir_salida, salir, parar_salida);
    signal estado : estado_t := espera;
    signal tick : natural range 0 to RELOJ_HZ/1000-1 := 0;
    signal tiempo : natural range 0 to 4000 := 0;
    type edades_t is array(0 to 3) of natural range 0 to 800;
    signal edad : edades_t := (others=>800);
    signal vistos : std_logic_vector(3 downto 0) := "0000";
    type medidas_t is array(0 to 3) of unsigned(8 downto 0);
    signal medidas, izquierda, derecha : medidas_t := (others=>(others=>'0'));
    signal datos_ok,frente_libre,atras_libre,lados_libres : std_logic;
    signal buscar_izq : std_logic := '1';
    signal primer_giro : std_logic := '1';
    signal busca_luz : std_logic := '0';
    -- Cuenta los dos giros pendientes hacia la luz trasera.
    signal giros_traseros : natural range 0 to 2 := 0;
    function libre(m:medidas_t) return boolean is
    begin
        return m(0)>10 and m(1)>10 and m(2)>10 and m(3)>10;
    end function;
begin
    assert RETRO_MS<=1200 and GIRO_MS<=550 report "Perfil fuera del rango de prueba" severity failure;
    medidas(0)<=unsigned(frente_cm); medidas(1)<=unsigned(derecha_cm);
    medidas(2)<=unsigned(atras_cm); medidas(3)<=unsigned(izquierda_cm);
    frente_libre<='1' when medidas(0)>10 else '0';
    atras_libre<='1' when medidas(2)>10 else '0';
    lados_libres<='1' when medidas(1)>10 and medidas(3)>10 else '0';
    datos_ok<='1' when validos="1111" and edad(0)<800 and edad(1)<800
        and edad(2)<800 and edad(3)<800 else '0';
    en_espera<='1' when estado=espera else '0';
    duty_marcha<=x"80";
    process(clk)
        variable siguiente : estado_t;
        variable completas : boolean;
        variable duracion : natural range 0 to 1100;
    begin
        if rising_edge(clk) then
            siguiente:=estado;
            if tick=RELOJ_HZ/1000-1 then
                tick<=0;
                if tiempo<4000 then tiempo<=tiempo+1; end if;
            else tick<=tick+1; end if;
            for k in 0 to 3 loop
                if nuevos(k)='1' then edad(k)<=0;
                elsif tick=RELOJ_HZ/1000-1 and edad(k)<800 then edad(k)<=edad(k)+1;
                end if;
            end loop;
            -- Tick global continuo: la edad de los datos no depende de transiciones.
            -- 201 ticks garantizan al menos 200 ms de reposo con fase arbitraria.
            if tiempo<201 then vistos<="0000";
            else vistos<=vistos or nuevos; end if;
            completas:=tiempo>=201 and (vistos or nuevos)="1111";
            duracion:=2*GIRO_MS;
            if primer_giro='1' or giros_traseros>0 then duracion:=GIRO_MS; end if;
            if detener='1' or datos_ok='0' then
                siguiente:=espera;
            else
                case estado is
                    when espera =>
                        if inicio='1' then
                            primer_giro<='1'; busca_luz<='0'; buscar_izq<='1';
                            if luz(1)='1' and luz(3)='0' then buscar_izq<='0'; end if;
                            -- La pausa inicial exige muestras nuevas antes de arrancar.
                            siguiente:=parar_salida;
                        end if;
                    when buscar_giro =>
                        if frente_libre='0' then siguiente:=parar_obstaculo;
                        elsif lados_libres='0' or atras_libre='0' then siguiente:=espera;
                        elsif luz(0)='1' then busca_luz<='1'; siguiente:=buscar_pausa;
                        elsif tiempo>=duracion then
                            busca_luz<='0'; siguiente:=buscar_pausa;
                            if giros_traseros>0 then giros_traseros<=giros_traseros-1; end if;
                        end if;
                    when buscar_pausa =>
                        if completas then
                            if frente_libre='0' then siguiente:=parar_obstaculo;
                            elsif luz(0)='1' then siguiente:=avanzar;
                            elsif lados_libres='0' or atras_libre='0' then siguiente:=espera;
                            else
                                -- Barrido inicial T; despues 2T alternadamente, sin vuelta continua.
                                if busca_luz='0' and giros_traseros=0 and luz(2)='0' then
                                    buscar_izq<=not buscar_izq; primer_giro<='0';
                                end if;
                                siguiente:=buscar_giro;
                            end if;
                        end if;
                    when avanzar =>
                        if frente_libre='0' or solicitar_escape='1' then siguiente:=parar_obstaculo;
                        elsif lados_libres='0' then siguiente:=espera;
                        elsif luz(0)='0' then
                            primer_giro<='1'; busca_luz<='1'; siguiente:=buscar_pausa;
                            buscar_izq<='1';
                            if luz(1)='1' and luz(3)='0' then buscar_izq<='0'; end if;
                        end if;
                    when parar_obstaculo =>
                        if completas then
                            if atras_libre='1' and lados_libres='1' then siguiente:=retroceder;
                            else siguiente:=espera; end if;
                        end if;
                    when retroceder =>
                        if atras_libre='0' or lados_libres='0' then siguiente:=espera;
                        elsif tiempo>=RETRO_MS then siguiente:=parar_atras; end if;
                    when parar_atras =>
                        if completas then
                            if atras_libre='1' and lados_libres='1' then siguiente:=explorar_izq;
                            else siguiente:=espera; end if;
                        end if;
                    when explorar_izq =>
                        if lados_libres='0' or atras_libre='0' then siguiente:=espera;
                        elsif tiempo>=GIRO_MS then siguiente:=medir_izq; end if;
                    when medir_izq =>
                        if completas then
                            izquierda<=medidas;
                            if lados_libres='1' and atras_libre='1' then siguiente:=explorar_der;
                            else siguiente:=espera; end if;
                        end if;
                    when explorar_der =>
                        if lados_libres='0' or atras_libre='0' then siguiente:=espera;
                        elsif tiempo>=2*GIRO_MS then siguiente:=medir_der; end if;
                    when medir_der =>
                        if completas then derecha<=medidas; siguiente:=elegir; end if;
                    when elegir =>
                        if libre(izquierda) and (not libre(derecha) or izquierda(0)>derecha(0)) then
                            if lados_libres='1' and atras_libre='1' then siguiente:=volver_izq;
                            else siguiente:=espera; end if;
                        elsif libre(derecha) then siguiente:=medir_salida;
                        else siguiente:=espera; end if;
                    when volver_izq =>
                        if lados_libres='0' or atras_libre='0' then siguiente:=espera;
                        elsif tiempo>=2*GIRO_MS then siguiente:=medir_salida; end if;
                    when medir_salida =>
                        if completas then
                            -- Volver a medir en la posicion elegida: no confiar en la foto antigua.
                            if frente_libre='1' and lados_libres='1' then siguiente:=salir;
                            else siguiente:=espera; end if;
                        end if;
                    when salir =>
                        if frente_libre='0' or solicitar_escape='1' then siguiente:=parar_obstaculo;
                        elsif lados_libres='0' then siguiente:=espera;
                        elsif tiempo>=500 then siguiente:=parar_salida; end if;
                    when parar_salida =>
                        if completas then
                            if frente_libre='0' then siguiente:=parar_obstaculo;
                            elsif luz(0)='1' then siguiente:=avanzar;
                            elsif lados_libres='1' and atras_libre='1' then
                                primer_giro<='1'; buscar_izq<='1'; busca_luz<='0';
                                if luz(1)='1' and luz(3)='0' then buscar_izq<='0'; end if;
                                siguiente:=buscar_giro;
                            else siguiente:=espera; end if;
                        end if;
                end case;
            end if;
            -- La luz frontal y los paros cancelan la secuencia trasera.
            if luz(0)='1' or (siguiente/=buscar_giro and siguiente/=buscar_pausa) then
                giros_traseros<=0;
            elsif siguiente=buscar_giro and estado/=buscar_giro then
                if giros_traseros>0 then
                    -- Segundo giro: conservar el sentido aunque cambie el LDR trasero.
                    primer_giro<='1';
                elsif luz(2)='1' then
                    giros_traseros<=2;
                    primer_giro<='1';
                    buscar_izq<='0'; -- Empate: derecha, sin memoria adicional.
                    if medidas(3)>medidas(1) then buscar_izq<='1'; end if;
                end if;
            end if;
            if siguiente/=estado then tiempo<=0; vistos<="0000"; end if;
            estado<=siguiente;
        end if;
    end process;
    process(estado,detener,datos_ok,frente_libre,atras_libre,lados_libres,luz,buscar_izq)
    begin
        orden<="000";permiso<='0';leds<=(others=>'0');leds(5)<=not datos_ok;
        case estado is
            when espera => leds(0)<='1';
            when buscar_giro | buscar_pausa => leds(1)<='1';
            when avanzar | salir => leds(2)<='1';
            when retroceder | parar_atras => leds(6)<='1';
            when explorar_izq | explorar_der | volver_izq | medir_izq | medir_der | elegir | medir_salida => leds(4)<='1';
            when others => leds(3)<='1';
        end case;
        if detener='0' and datos_ok='1' then
            case estado is
                when avanzar | salir =>
                    if frente_libre='1' and lados_libres='1' and (estado=salir or luz(0)='1') then orden<="001";permiso<='1';end if;
                when retroceder =>
                    if atras_libre='1' and lados_libres='1' then orden<="010";permiso<='1';end if;
                when buscar_giro | explorar_izq | explorar_der | volver_izq =>
                    if lados_libres='1' and atras_libre='1' and
                        (estado/=buscar_giro or (frente_libre='1' and luz(0)='0')) then
                        permiso<='1';
                        if estado=explorar_der or (estado=buscar_giro and buscar_izq='0') then orden<="100";
                        else orden<="011";end if;
                    end if;
                when others=>null;
            end case;
        end if;
    end process;
end architecture;
