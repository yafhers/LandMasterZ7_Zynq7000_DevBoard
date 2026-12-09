# ==============================================================================
# LandMaster Z7 - constraints for a Zynq PS block design with two AXI GPIO
# blocks exported as gpio_rtl_0 (6 outputs, LEDs) and gpio_rtl_1 (2 inputs).
# Use this file OR landmasterz7.xdc, never both: they drive the same pins.
# ==============================================================================

# gpio_rtl_0: 6 LEDs
set_property PACKAGE_PIN G14 [get_ports {gpio_rtl_0_tri_o[0]}]
set_property PACKAGE_PIN L14 [get_ports {gpio_rtl_0_tri_o[1]}]
set_property PACKAGE_PIN M15 [get_ports {gpio_rtl_0_tri_o[2]}]
set_property PACKAGE_PIN L15 [get_ports {gpio_rtl_0_tri_o[3]}]
set_property PACKAGE_PIN G17 [get_ports {gpio_rtl_0_tri_o[4]}]
set_property PACKAGE_PIN N15 [get_ports {gpio_rtl_0_tri_o[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {gpio_rtl_0_tri_o[*]}]

# gpio_rtl_1: 2 inputs (BTN0, BTN1)
set_property PACKAGE_PIN D19 [get_ports {gpio_rtl_1_tri_i[0]}]
set_property PACKAGE_PIN D20 [get_ports {gpio_rtl_1_tri_i[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {gpio_rtl_1_tri_i[*]}]
