-- ========================================================================================
-- Capsula Electrónica / Lima - Peru
-- ========================================================================================
-- landmasterz7.vhd
-- Entidad principal
-- ========================================================================================
-- History:
--      Creation by Yafhers Mendoza (yamc1605@gmail.com) : September 2026
-- ========================================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- ========================================================================================
-- entity : landmasterz7
-- ========================================================================================
entity landmasterz7 is
    generic(
        CLK_FREQ_HZ :   positive    := 50_000_000
    );
    port(
        -- sequential ports
        clk         :   in      std_logic;
        -- io ports
        leds        :   out     std_logic_vector(5 downto 0);
        switches    :   in      std_logic_vector(1 downto 0);
        -- uart ports
        uart_tx     :   out     std_logic;
        uart_rx     :   in      std_logic
    );
end entity landmasterz7;

-- ========================================================================================
-- architecture : rtl
-- ========================================================================================
architecture rtl of landmasterz7 is
    
begin

    -- instance of demo_gpio
    gpio: entity work.demo_gpio(rtl)
    port map(
         -- sequential ports
        clk         => clk,
        -- io ports
        leds        => leds,
        switches    => switches
    );

--    -- instance of demo_uart
--    uart : entity work.demo_uart(rtl)
--    generic map(
--        CLK_FREQ_HZ => CLK_FREQ_HZ
--    )
--    port map(
--        -- sequential ports
--        clk         => clk,
--        rst         => switches(0),
--        -- uart ports
--        uart_tx     => uart_tx,
--        uart_rx     => uart_rx
--    );

end rtl;