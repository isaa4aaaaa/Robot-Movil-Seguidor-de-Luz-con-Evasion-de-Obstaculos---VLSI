library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Prueba a ciegas: las distancias invalidas se adaptan en el contenedor.
-- Avance solo con luz frontal confirmada, giros vigilados por su lateral.
entity navegacion_evasion_frontal is
    generic (RELOJ_HZ : positive := 50000000);
    port (clk,inicio,detener,solicitar_escape : in std_logic;
          luz : in std_logic_vector(3 downto 0);
          frente_cm,derecha_cm,atras_cm,izquierda_cm : in std_logic_vector(8 downto 0);
          validos,nuevos : in std_logic_vector(3 downto 0);
          orden : out std_logic_vector(2 downto 0);
          permiso,en_espera : out std_logic;
          duty_marcha : out std_logic_vector(7 downto 0);
          leds : out std_logic_vector(6 downto 0));
end entity;
architecture rtl of navegacion_evasion_frontal is
    type estado_t is (apagado, evaluar, orientar, confirmar, avanzar,
        parar_obstaculo, retroceder, pausa_retroceso, explorar_primero,
        medir_primero, explorar_segundo, medir_segundo, bloqueado);
    signal estado : estado_t := apagado;
    signal retorno_confirmar : estado_t := evaluar;
    signal tick : natural range 0 to RELOJ_HZ/1000-1 := 0;
    signal tiempo : natural range 0 to 4000 := 0;
    signal luz_ms : natural range 0 to 201 := 0;
    signal vistos : std_logic_vector(3 downto 0) := "0000";
    signal frente_libre, atras_libre, izquierda_libre, derecha_libre : std_logic;
    signal giro_izq, primero_izq : std_logic := '1';
    signal mantener_rumbo : std_logic := '0';
    signal duracion_giro : natural range 1 to 2000 := 1000;
    signal lado_giro_libre : std_logic;
    signal frontal_clara : std_logic;
    signal giro_obligatorio : std_logic := '0';
    signal giro_luz_corto : std_logic := '0';
begin
    -- Frontal aceptada solo sin luz lateral. El trasero conserva su regla previa.
    frontal_clara<=luz(0) and not luz(1) and not luz(3);
    frente_libre<='1' when unsigned(frente_cm)>10 else '0';
    atras_libre<='1' when unsigned(atras_cm)>10 else '0';
    izquierda_libre<='1' when unsigned(izquierda_cm)>10 else '0';
    derecha_libre<='1' when unsigned(derecha_cm)>10 else '0';
    lado_giro_libre<=izquierda_libre when giro_izq='1' else derecha_libre;
    en_espera<='1' when estado=apagado else '0';
    duty_marcha<=x"80";

    process(clk)
        variable siguiente : estado_t;
        variable completas : boolean;
        variable elegir_izq : std_logic;
    begin
        if rising_edge(clk) then
            siguiente:=estado;
            if tick=RELOJ_HZ/1000-1 then
                tick<=0;
                if tiempo<4000 then tiempo<=tiempo+1; end if;
            else tick<=tick+1; end if;
            if estado/=confirmar or frontal_clara='0' or frente_libre='0' then
                luz_ms<=0;
            elsif tick=RELOJ_HZ/1000-1 and luz_ms<201 then
                luz_ms<=luz_ms+1;
            end if;
            if tiempo<201 then vistos<="0000";
            else vistos<=vistos or nuevos; end if;
            completas:=tiempo>=201 and (vistos or nuevos)="1111";

            if detener='1' then
                siguiente:=apagado; mantener_rumbo<='0';
            else
                case estado is
                    when apagado =>
                        if inicio='1' then
                            siguiente:=evaluar; mantener_rumbo<='0'; giro_izq<='1';
                        end if;
                    when evaluar =>
                        if completas then
                            if frente_libre='1' and frontal_clara='1' then
                                retorno_confirmar<=evaluar; siguiente:=confirmar;
                            elsif frente_libre='0' and mantener_rumbo='0' then
                                siguiente:=parar_obstaculo;
                            elsif izquierda_libre='0' and derecha_libre='0' then
                                siguiente:=bloqueado;
                            else
                                elegir_izq:=giro_izq;
                                -- Conservar rumbo si el sensor deja de ver luz durante el giro.
                                if luz(0)='1' and luz(1)/=luz(3) then
                                    -- Frontal y un lateral: orientar al lateral, no avanzar.
                                    elegir_izq:=luz(3); mantener_rumbo<='1'; duracion_giro<=1000;
                                elsif luz(2)='1' then
                                    if mantener_rumbo='0' then
                                        elegir_izq:='0';
                                        if unsigned(izquierda_cm)>unsigned(derecha_cm) then elegir_izq:='1'; end if;
                                    end if;
                                    mantener_rumbo<='1'; duracion_giro<=2000;
                                elsif luz(1)/=luz(3) then
                                    elegir_izq:=luz(3); mantener_rumbo<='1'; duracion_giro<=1000;
                                elsif mantener_rumbo='0' then
                                    elegir_izq:=not giro_izq; duracion_giro<=1000;
                                end if;
                                if elegir_izq='1' and izquierda_libre='0' then elegir_izq:='0'; end if;
                                if elegir_izq='0' and derecha_libre='0' then elegir_izq:='1'; end if;
                                giro_izq<=elegir_izq; siguiente:=orientar;
                            end if;
                        end if;
                    when orientar =>
                        if lado_giro_libre='0' then siguiente:=bloqueado;
                        elsif giro_luz_corto='1' then
                            if tiempo>=150 then
                                mantener_rumbo<='0'; siguiente:=evaluar;
                            end if;
                        elsif frontal_clara='1' and frente_libre='1' then
                            retorno_confirmar<=evaluar; siguiente:=confirmar;
                        elsif tiempo>=duracion_giro then siguiente:=evaluar;
                        end if;
                    when confirmar =>
                        if frente_libre='0' then siguiente:=parar_obstaculo;
                        elsif frontal_clara='0' then siguiente:=retorno_confirmar;
                        elsif luz_ms=201 then
                            siguiente:=avanzar; mantener_rumbo<='0';
                        end if;
                    when avanzar =>
                        if frente_libre='0' or solicitar_escape='1' then
                            siguiente:=parar_obstaculo; mantener_rumbo<='0';
                        elsif frontal_clara='0' then siguiente:=evaluar; end if;
                    when parar_obstaculo =>
                        mantener_rumbo<='0';
                        if completas then
                            if atras_libre='1' then siguiente:=retroceder;
                            elsif izquierda_libre='1' or derecha_libre='1' then
                                primero_izq<=izquierda_libre; giro_izq<=izquierda_libre;
                                siguiente:=explorar_primero;
                            else siguiente:=bloqueado; end if;
                        end if;
                    when retroceder =>
                        -- Si se cierra atras, parar y decidir un giro, sin insistir en retroceder.
                        if atras_libre='0' or tiempo>=600 then siguiente:=pausa_retroceso; end if;
                    when pausa_retroceso =>
                        if completas then
                            if izquierda_libre='1' or derecha_libre='1' then
                                primero_izq<=izquierda_libre; giro_izq<=izquierda_libre;
                                siguiente:=explorar_primero;
                            else siguiente:=bloqueado; end if;
                        end if;
                    when explorar_primero =>
                        -- El toque frontal termina en una lectura normal de luz.
                        -- No encadenar la exploracion del otro lado tras esos 200 ms.
                        if giro_obligatorio='1' and
                           (lado_giro_libre='0' or tiempo>=200) then
                            mantener_rumbo<='0'; siguiente:=evaluar;
                        elsif lado_giro_libre='0' then siguiente:=medir_primero;
                        elsif giro_obligatorio='0' and frontal_clara='1' and frente_libre='1' then
                            retorno_confirmar<=medir_primero; siguiente:=confirmar;
                        elsif tiempo>=400 then siguiente:=medir_primero; end if;
                    when medir_primero =>
                        if completas then
                            if frontal_clara='1' and frente_libre='1' then
                                retorno_confirmar<=medir_primero; siguiente:=confirmar;
                            elsif (primero_izq='1' and derecha_libre='1') or
                                  (primero_izq='0' and izquierda_libre='1') then
                                giro_izq<=not primero_izq; siguiente:=explorar_segundo;
                            else siguiente:=bloqueado; end if;
                        end if;
                    when explorar_segundo =>
                        if lado_giro_libre='0' then siguiente:=medir_segundo;
                        elsif frontal_clara='1' and frente_libre='1' then
                            retorno_confirmar<=medir_segundo; siguiente:=confirmar;
                        elsif tiempo>=800 then siguiente:=medir_segundo; end if;
                    when medir_segundo =>
                        if completas then
                            if frontal_clara='1' and frente_libre='1' then
                                retorno_confirmar<=medir_segundo; siguiente:=confirmar;
                            elsif izquierda_libre='1' or derecha_libre='1' then
                                mantener_rumbo<='1'; duracion_giro<=1000; siguiente:=evaluar;
                            else siguiente:=bloqueado; end if;
                        end if;
                    when bloqueado =>
                        if completas then
                            if frente_libre='1' and frontal_clara='1' then
                                retorno_confirmar<=evaluar; siguiente:=confirmar;
                            elsif izquierda_libre='1' or derecha_libre='1' then
                                siguiente:=evaluar;
                            elsif frente_libre='0' and atras_libre='1' then
                                siguiente:=parar_obstaculo;
                            end if;
                            tiempo<=0; vistos<="0000";
                        end if;
                end case;
            end if;
            -- Recordar el caso luz frontal + obstaculo antes de retroceder.
            -- La luz no cancela el toque de 200 ms, pero el paro y el lateral si.
            if siguiente=apagado or siguiente=bloqueado or siguiente=medir_primero or
               siguiente=evaluar then
                giro_obligatorio<='0';
            elsif siguiente=parar_obstaculo and estado/=parar_obstaculo then
                giro_obligatorio<=luz(0) and not frente_libre;
            end if;
            -- Capturar frontal + un lateral al iniciar el giro, no durante este.
            -- Mantener 150 ms aunque cambie la luz y luego reevaluar parado.
            if siguiente=orientar and estado/=orientar then
                giro_luz_corto<=luz(0) and (luz(1) xor luz(3));
            elsif siguiente/=orientar then
                giro_luz_corto<='0';
            end if;
            if siguiente/=estado then tiempo<=0; vistos<="0000"; luz_ms<=0; end if;
            estado<=siguiente;
        end if;
    end process;

    process(estado,detener,frontal_clara,frente_libre,atras_libre,lado_giro_libre,giro_izq,giro_obligatorio,giro_luz_corto)
    begin
        orden<="000"; permiso<='0'; leds<=(others=>'0');
        case estado is
            when apagado => leds(0)<='1';
            when evaluar | orientar | confirmar => leds(1)<='1';
            when avanzar => leds(2)<='1';
            when parar_obstaculo => leds(3)<='1';
            when retroceder | pausa_retroceso => leds(6)<='1';
            when others => leds(4)<='1';
        end case;
        if detener='0' then
            case estado is
                when avanzar =>
                    if frente_libre='1' and frontal_clara='1' then orden<="001"; permiso<='1'; end if;
                when retroceder =>
                    if atras_libre='1' then orden<="010"; permiso<='1'; end if;
                when orientar | explorar_primero | explorar_segundo =>
                    if lado_giro_libre='1' and
                       ((estado=explorar_primero and giro_obligatorio='1') or
                        (estado=orientar and giro_luz_corto='1') or
                        not (frontal_clara='1' and frente_libre='1')) then
                        permiso<='1';
                        if giro_izq='1' then orden<="011"; else orden<="100"; end if;
                    end if;
                when others => null;
            end case;
        end if;
    end process;
end architecture;
