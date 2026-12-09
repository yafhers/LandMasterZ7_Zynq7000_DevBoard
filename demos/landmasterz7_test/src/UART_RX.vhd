library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- INPUTS
-- @clk: frecuencia de funcionamiento del UART
-- @rst: señal para reiniciar el programa
-- @rx_in: pin de entrada del RX

-- OUTPUTS
-- @data_out: salida de los bits recibidos
-- @rx_ready: bit para indicar si el UART esta ocupado

-- entidad
entity UART_RX is
    port (
        clk :       in      std_logic;
        rst :       in      std_logic;
        rx_in:      in      std_logic;
        rx_ready:   out     std_logic;
        data_out:   out     std_logic_vector(7 downto 0)
    );
end entity;

-- arquitectura
architecture comp of UART_RX is

    -- señales para los estados
    type state_t is (STATE_IDLE, STATE_START, STATE_DATA_BITS, STATE_STOP);
    signal current_state : state_t := STATE_IDLE;

    -- señales para el baudaje
    constant fpga_frequency: integer := 50000000;
    constant baud_rate: integer := 9600;
    constant clk_divide_baud: integer := (fpga_frequency / baud_rate);

    -- señales para los contadores
    signal clk_counter: integer range 0 to clk_divide_baud := 0;
    signal bit_counter : integer range 0 to 7 := 0;

    -- buffer de recepcion de datos
    signal rx_register : std_logic_vector(7 downto 0) := (others => '0');

begin

    -- iniciamos la maquina de estados
    process(clk, rst)

    begin

        -- si se pulsa el boton de reset
        if (rst = '1') then

            -- irnos al estado inactivo
            current_state <= STATE_IDLE;
            rx_ready <= '1'; -- 0 ocupado 1 desocupado

            -- limpiar buffer de transmision
            rx_register <= (others => '0'); 

            -- resetear los contadores
            clk_counter <= 0;
            bit_counter <= 0;

        -- si se detecta un flanco de reloj
        elsif rising_edge(clk) then

            -- evaluar los casos de la maquina
            case current_state is
                
                -- estado inactivo
                when STATE_IDLE =>
                    
                    -- si el pin RX esta en 0 se recibio el bit de start
                    if (rx_in = '0') then

                        -- asegurarnos que la cuenta este en 0
                        clk_counter <= 0;
                        bit_counter <= 0;

                        -- el RX aun no esta ocupado
                        rx_ready <= '1';

                        current_state <= STATE_START;

                    end if;
                
                -- estado de enviar el bit de start
                when STATE_START =>

                     -- el RX esta ocupado
                     rx_ready <= '0';

                    -- cuando se alcance la frecuencia del baudaje
                    -- usaremos puntos medios para evitar errores en la lectura
                    if (clk_counter < (clk_divide_baud / 2)) then
                        
                        -- incrementamos el contador
                        clk_counter <= clk_counter + 1;

                    else

                        -- reiniciar los contadores
                        clk_counter <= 0;
                        bit_counter <= 0;

                        current_state <= STATE_DATA_BITS;
                        
                    end if;
                
                -- estado de enviar los 8 bits 
                when STATE_DATA_BITS =>

                    -- el RX esta ocupado
                    rx_ready <= '0';

                    -- cuando se alcance la frecuencia del baudaje
                    -- ahora si contamos con el baudaje
                    if (clk_counter < (clk_divide_baud)) then
                        
                        -- incrementamos el contador
                        clk_counter <= clk_counter + 1;

                    else

                        -- reiniciar los contadores
                        clk_counter <= 0;

                        -- recepcionamos los datos
                        rx_register(bit_counter) <= rx_in;

                        if (bit_counter = 7) then

                            bit_counter <= 0;
                            current_state <= STATE_STOP;

                        else

                            bit_counter <=  bit_counter + 1;

                        end if;
                        
                    end if;
                
                -- estado de enviar el bit de stop
                when STATE_STOP =>

                    -- cuando se alcance la frecuencia del baudaje (mitad)
                    if (clk_counter < (clk_divide_baud / 2)) then
                        
                        -- el RX esta ocupado
                        rx_ready <= '0';
                        data_out <= rx_register;
                        clk_counter <= clk_counter + 1;

                    -- cuando ahora si llegamos al baudaje
                    elsif (clk_counter < clk_divide_baud) then

                        -- el RX ya esta desocupado
                        rx_ready <= '1';
                        clk_counter <= clk_counter + 1;

                    else

                        rx_ready <= '1';
                        data_out <= rx_register;
                        current_state <= STATE_IDLE;

                    end if;
            
            end case;
            
        end if;

    end process;

end architecture;