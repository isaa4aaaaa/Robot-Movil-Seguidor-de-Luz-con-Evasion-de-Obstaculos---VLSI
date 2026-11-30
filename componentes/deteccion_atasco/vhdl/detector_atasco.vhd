library ieee;
use ieee.std_logic_1164.all;

-- Heuristica: cuatro resultados nuevos bloqueados, no un sensor de movimiento.
entity detector_atasco is
    port (
        clk, habilitar, nuevo_frente, frente_valido, frente_libre : in std_logic;
        atascado : out std_logic
    );
end entity;
architecture rtl of detector_atasco is
    signal cuenta : natural range 0 to 4 := 0;
begin
    atascado <= '1' when habilitar='1' and frente_valido='1' and
        frente_libre='0' and (cuenta=4 or (cuenta=3 and nuevo_frente='1')) else '0';
    process(clk)
    begin
        if rising_edge(clk) then
            if habilitar='0' or frente_valido='0' then
                cuenta<=0;
            elsif nuevo_frente='1' then
                if frente_libre='1' then cuenta<=0;
                elsif cuenta<4 then cuenta<=cuenta+1;
                end if;
            end if;
        end if;
    end process;
end architecture;
