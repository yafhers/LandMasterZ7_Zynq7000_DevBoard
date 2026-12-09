# ==============================================================================
# LandMaster Z7 - constraints for the VHDL top level (landmasterz7.vhd)
# Zynq-7000 XC7Z010-CLG400, all PL pins at 3.3 V (LVCMOS33)
# Use this file OR landmasterz7_ps_gpio.xdc, never both.
# ==============================================================================

# main clock, 50 MHz, 50 % duty cycle
create_clock -period 20.000 -name clk -waveform {0.000 10.000} [get_ports clk]
set_property PACKAGE_PIN M19 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
# the clock pin is not on a dedicated clock route in this design
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets clk_IBUF]

# user LEDs
set_property PACKAGE_PIN G14 [get_ports {leds[0]}]
set_property PACKAGE_PIN L14 [get_ports {leds[1]}]
set_property PACKAGE_PIN M15 [get_ports {leds[2]}]
set_property PACKAGE_PIN L15 [get_ports {leds[3]}]
set_property PACKAGE_PIN G17 [get_ports {leds[4]}]
set_property PACKAGE_PIN N15 [get_ports {leds[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {leds[*]}]

# user inputs (named "switches" in the VHDL; BTN0 and BTN1 on the board)
set_property PACKAGE_PIN D19 [get_ports {switches[0]}]
set_property PACKAGE_PIN D20 [get_ports {switches[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {switches[*]}]

# UART
set_property PACKAGE_PIN G19 [get_ports uart_tx]
set_property PACKAGE_PIN H20 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports {uart_tx uart_rx}]
