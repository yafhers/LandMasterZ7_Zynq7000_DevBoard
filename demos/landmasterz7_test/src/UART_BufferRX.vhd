library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity UART_BufferRX is
    port (
        clk           : in  std_logic;
        rst           : in  std_logic;
        rx            : in  std_logic;
        byte_valid    : out std_logic;                    -- pulso de 1 ciclo
        buffer_output : out std_logic_vector(7 downto 0)  -- ahora 8 bits, no 16
    );
end entity UART_BufferRX;

architecture rtl of UART_BufferRX is
    signal rx_data    : std_logic_vector(7 downto 0);
    signal rx_ready   : std_logic;
    signal rx_ready_d : std_logic := '1';
begin

    u_uart_rx : entity work.UART_RX(comp)
    port map(
        clk => clk, rst => rst, rx_in => rx,
        rx_ready => rx_ready, data_out => rx_data
    );

    process(clk, rst)
    begin
        if (rst = '1') then
            rx_ready_d    <= '1';
            buffer_output <= (others => '0');
            byte_valid    <= '0';
        elsif rising_edge(clk) then
            rx_ready_d <= rx_ready;
            byte_valid <= '0';
            if ((rx_ready_d = '0') and (rx_ready = '1')) then
                buffer_output <= rx_data;
                byte_valid    <= '1';
            end if;
        end if;
    end process;

end architecture rtl;