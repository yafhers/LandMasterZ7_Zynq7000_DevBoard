-- ========================================================================================
-- Capsula Electrónica / Lima - Peru
-- ========================================================================================
-- demo_uart.vhd
-- Demostración del funcionamiento de UART en modo transmisión y recepción
-- ========================================================================================
-- History:
--      Creation by Yafhers Mendoza (yamc1605@gmail.com) : August 2026
-- ========================================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- ========================================================================================
-- entity : demo_uart
-- ========================================================================================
entity demo_uart is
    generic(
        CLK_FREQ_HZ :   positive    := 50_000_000
    );
    port(
        -- sequential ports
        clk         :   in          std_logic;
        rst         :   in          std_logic;
        -- uart ports
        uart_tx     :   out         std_logic;
        uart_rx     :   in          std_logic
    );
end entity demo_uart;

-- ========================================================================================
-- architecture : rtl
-- ========================================================================================
architecture rtl of demo_uart is

    -- number of bytes to transmit
    constant msg_text   :   string  := "LandMaster Z7 Test - Capsula Electronica :D" & LF;
    constant msg_bytes  :   natural := msg_text'length;

    -- ASCII characters
    constant coma       :   std_logic_vector(7 downto 0) := std_logic_vector(to_unsigned(character'pos(character'val(44)), 8)) ;
    constant salto      :   std_logic_vector(7 downto 0) := std_logic_vector(to_unsigned(character'pos(character'val(10)), 8)) ;

    -- message
    signal uart_message :   std_logic_vector((msg_bytes * 8 - 1) downto 0);
    
    -- uart rx signals
    signal rx_byte      : std_logic_vector(7 downto 0);

    -- convertion between string and a std_logic_vector ASCII
    function str_to_slv(s : string) return std_logic_vector is
        variable r : std_logic_vector(s'length*8-1 downto 0);
        variable k : natural := 0;
    begin
        for i in s'range loop
            r(k*8+7 downto k*8) := std_logic_vector(to_unsigned(character'pos(s(i)), 8));
            k := k + 1;
        end loop;
        return r;
    end function;

begin

    -- instance of UART_BufferTX
    UART_BufferTX: entity work.UART_BufferTX(rtl)
    generic map(
        FPGA_BOARD_CLK      =>  CLK_FREQ_HZ,
        BAUD_RATE           =>  9600,
        TIME_BETWEEN_TX     =>  1000,
        data_string         =>  msg_bytes
    )
    port map(
         -- sequential ports
        clk         => clk,
        rst         => rst,
        -- io ports
        tx_out      => uart_tx,
        msg         => uart_message
    );

    -- instance of UART_BufferRX
    UART_BufferRX: entity work.UART_BufferRX(rtl)
    port map(
        clk           => clk,
        rst           => rst,
        rx            => uart_rx,
        byte_valid    => open,
        buffer_output => rx_byte
    );

    -- building of uart message
    uart_message <= str_to_slv(msg_text);

end architecture rtl;