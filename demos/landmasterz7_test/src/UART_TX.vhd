library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- entidad
entity UART_TX is
    generic(
        FPGA_BOARD_CLK:     integer     := 50000000;
        BAUD_RATE:          integer     := 9600
    );
    port (
        -- señales principales
        clk :       in      std_logic;
        rst :       in      std_logic;
        -- señales indicadoras UART
        tx_out:     out     std_logic;
        tx_start:   in      std_logic;
        tx_ready:   out     std_logic;
        -- byte a transmitir
        data_in:    in      std_logic_vector(7 downto 0)
    );
end entity;

-- arquitectura
architecture arch of UART_TX is

    -- señales para los estados
    type state_t is (STATE_IDLE, STATE_START, STATE_DATA_BITS, STATE_STOP, STATE_CLEAN);
    signal current_state, next_state : state_t := STATE_IDLE;

    -- señales para el baudaje
    constant clk_divide_baud: integer := (FPGA_BOARD_CLK / BAUD_RATE);

    -- señales para los contadores
    signal clk_counter: integer := 0;
    signal bit_counter : integer := 0;

    -- buffer de transmision de datos
    signal tx_shift_reg : std_logic_vector(8 downto 0); -- data + 0

    -- para simular un flanco de subida
    signal tx_start_prev: std_logic := '0';

begin

    -- iniciamos la maquina de estados
    process(clk, rst)
    begin

        -- si se pulsa el boton de reset
        if (rst = '1') then

            -- irnos al estado inactivo
            current_state <= STATE_IDLE;
            tx_out <= '1';
            tx_ready <= '1'; -- 0 ocupado 1 desocupado
            tx_start_prev <= '0';

            -- limpiar buffer de transmision
            tx_shift_reg <= (others => '0'); 

            -- resetear los contadores
            clk_counter <= 0;
            bit_counter <= 0;

        -- si se detecta un flanco de reloj
        elsif rising_edge(clk) then

            current_state <= next_state;    
            tx_start_prev <= tx_start;

            -- evaluar los casos de la maquina
            case current_state is
                
                -- estado inactivo
                when STATE_IDLE =>
                    
                    tx_out <= '1';

                    -- cuando hay un flanco de subida en tx_start
                    if ((tx_start = '1') and (tx_start_prev = '0')) then

                        next_state <= STATE_START;
        
                        -- asegurarnos que la cuenta este en 0
                        clk_counter <= 0;
                        bit_counter <= 0;

                        -- ahora si el TX esta ocupado
                        tx_ready <= '0';
                        tx_shift_reg(0) <= '0';
                        tx_shift_reg(8 downto 1) <= data_in;

                    end if;
                
                -- estado de enviar el bit de start
                when STATE_START =>

                    -- cuando se alcance la frecuencia del baudaje
                    if (clk_counter = clk_divide_baud) then
                        
                        -- envio el primer bit del buffer TX y desplazo
                        tx_out <= tx_shift_reg(0);
                        tx_shift_reg <= '1' & tx_shift_reg(8 downto 1);

                        -- reiniciar los contadores
                        clk_counter <= 0;
                        bit_counter <= 0;

                        next_state <= STATE_DATA_BITS;

                    else

                        clk_counter <= clk_counter + 1;

                    end if;
                
                -- estado de enviar los 8 bits 
                when STATE_DATA_BITS =>

                    -- cuando se alcance la frecuencia del baudaje
                    if (clk_counter = clk_divide_baud) then
                        
                        -- irme al estado stop al enviar los bits
                        if (bit_counter = 7) then
                            
                            next_state <= STATE_STOP;

                        end if;

                        -- envio el primer bit del buffer TX y desplazo
                        tx_out <= tx_shift_reg(0);
                        tx_shift_reg <= '1' & tx_shift_reg(8 downto 1);

                        -- incrementar el contador de bits
                        clk_counter <= 0;
                        bit_counter <= bit_counter + 1;

                    else

                        clk_counter <= clk_counter + 1;

                    end if;
                
                -- estado de enviar el bit de stop
                when STATE_STOP =>

                    -- cuando se alcance la frecuencia del baudaje
                    if (clk_counter = clk_divide_baud) then
                        
                        tx_out <= '1';
                        clk_counter <= 0;
                        next_state <= STATE_CLEAN;

                    else

                        clk_counter <= clk_counter + 1;

                    end if;
                
                -- estado de limpieza final
                when STATE_CLEAN =>

                    tx_ready <= '1';
                    next_state <= STATE_IDLE;
                    
            end case;

        end if;

    end process;

end architecture;