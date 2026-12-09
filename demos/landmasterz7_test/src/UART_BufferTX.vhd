library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- entidad
entity UART_BufferTX is
	generic(
        FPGA_BOARD_CLK:     integer     := 50000000;
        BAUD_RATE:          integer     := 9600;
        TIME_BETWEEN_TX:    integer     := 1000;
		data_string:        natural     := 15
	);
    port(
        -- señales principales
        clk :       in      std_logic;
        rst :       in      std_logic;
        -- señales del UART
        tx_out:     out     std_logic;
        -- buffer de transmision
        msg:        in      std_logic_vector((data_string * 8 - 1) downto 0)
    );
end entity;

-- arquitectura
architecture rtl of UART_BufferTX is

    -- creamos algunas señales para unir componentes
    signal data_in_s: std_logic_vector(7 downto 0);
    signal tx_start_s: std_logic;
    signal tx_ready_s: std_logic;
    signal character_counter: integer := 0;

    -- señales de temporizaciones
    signal one_sec_timer: integer := 0;
    signal one_sec_tick: std_logic := '0';
    constant CLK_FREQ: integer := 50000000;
    constant one_sec_divider: integer := ((FPGA_BOARD_CLK / 1000) * TIME_BETWEEN_TX) - 1;

begin

    -- mapear componente UART_TX
    u_uart_tx: entity work.UART_TX(arch)
        generic map(
            FPGA_BOARD_CLK => FPGA_BOARD_CLK,
            BAUD_RATE => BAUD_RATE
        )
        port map(
            clk => clk,
            rst => rst,
            tx_out => tx_out,
            tx_start => tx_start_s,
            tx_ready => tx_ready_s,
            data_in => data_in_s
        );

    -- buscamos los pulsos cada 1 segundo
    process(clk, rst)
    begin

        -- si se pulsa el boton de reset
        if (rst = '1') then
            one_sec_tick <= '0';
            one_sec_timer <= 0;
        
        elsif(rising_edge(clk)) then

            if (one_sec_timer = one_sec_divider) then

                one_sec_tick <= '1';
                one_sec_timer <= 0;

            else

                one_sec_tick <= '0';
                one_sec_timer <= one_sec_timer + 1;   

            end if;

        end if; 

    end process;

    -- cuando el tick de 1 segundo se activa
    process(clk, rst)
    begin

        -- si se pulsa el boton de reset
        if (rst = '1') then

            character_counter <= 0;
            tx_start_s <= '0';

        elsif rising_edge(clk) then

            -- si pasa 1 segundo reiniciar el contador
            if (one_sec_tick = '1') then

                character_counter <= 0;

            end if;

            -- enviamos los caracteres por UART
            if ((tx_start_s = '0') and (tx_ready_s = '1')) then

                if (character_counter < msg'length / 8) then

                    data_in_s <= msg(((character_counter + 1) * 8 - 1) downto (8 * character_counter));
                    tx_start_s <= '1';
                
                end if;

            elsif (tx_start_s = '1') then

                tx_start_s <= '0';
                
                if (character_counter < (msg'length / 8)) then    
                    character_counter <= character_counter + 1;
						  
				end if;
            end if;
        end if;
    end process;
end architecture;