-- ========================================================================================
-- Capsula Electrónica / Lima - Peru
-- ========================================================================================
-- demo_gpio.vhd
-- Demostración usando los leds, switches y el clock de la tarjeta LandMaster Z7
-- Recorre las 64 combinaciones (2^6) en los 6 leds, cambiando cada 500 ms
-- ========================================================================================
-- History:
--      Creation by Yafhers Mendoza (yamc1605@gmail.com) : August 2026
-- ========================================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- ========================================================================================
-- entity : demo_gpio
-- ========================================================================================
entity demo_gpio is
    port(
        -- sequential ports
        clk         :   in          std_logic;
        -- io ports
        leds        :   out         std_logic_vector(5 downto 0);
        switches    :   in          std_logic_vector(1 downto 0)
    );
end entity demo_gpio;

-- ========================================================================================
-- architecture : rtl
-- ========================================================================================
architecture rtl of demo_gpio is

    signal contador_500ms   :   unsigned(27 downto 0) := (others => '0');
    signal combinacion      :   unsigned(5 downto 0)  := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then
            -- Reloj de 50 MHz: 25_000_000 ciclos = 500 ms
            -- (si tu reloj es de otra frecuencia, cambia este valor por frecuencia/2 - 1)
            if contador_500ms = 24_999_999 then
                contador_500ms <= (others => '0');
                combinacion    <= combinacion + 1;   -- de 63 vuelve a 0 solo
            else
                contador_500ms <= contador_500ms + 1;
            end if;
        end if;
    end process;

    leds <= std_logic_vector(combinacion);

end architecture rtl;