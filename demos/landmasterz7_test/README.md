# LandMaster Z7 demos

Small designs used for the bring-up of the prototype. They exercise the PL side (LEDs, buttons, UART) and the PS Ethernet PHY.

## VHDL (PL)

`src/landmasterz7.vhd` is the top level. It instantiates one demo; the other is commented out. Uncomment the one you want and comment the rest.

| Demo | What it does |
| --- | --- |
| `demo_gpio` | Counts from 0 to 63 on the 6 LEDs, changing every 500 ms, from the 50 MHz clock. |
| `demo_uart` | Sends a text line over UART every second at 9600 baud and receives bytes. Its reset is `switches(0)`. |

The clock is the 50 MHz oscillator on pin M19. All PL pins are LVCMOS33.

### Build

1. Open the Vivado Tcl console in this folder.
2. Run `source ./tcl/create_project.tcl`. It creates the project in `./vivado/` for part `xc7z010clg400-2` and loads `constraints/landmasterz7.xdc`.
3. Generate the bitstream and program the board over the PROG USB-C port.
4. After editing the sources, `source ./tcl/update_project.tcl` refreshes an existing project.

### Constraints

| File | Use |
| --- | --- |
| `constraints/landmasterz7.xdc` | Ports of the VHDL top level. |
| `constraints/landmasterz7_ps_gpio.xdc` | Ports `gpio_rtl_0` (6 LEDs) and `gpio_rtl_1` (2 inputs) of a Zynq PS block design with AXI GPIO. |

Use one of them, never both: they drive the same pins.

## Vitis: Ethernet PHY scan

`vitis/app_test/src/helloworld.c` is a standalone program for the Cortex-A9. It initialises the PS Gigabit Ethernet controller (GEM0), reads registers 1, 2 and 3 of every MDIO address from 0 to 31, and prints, for each address that answers, the PHY identifier, the status register and the link bit. It was written to debug the Ethernet of the prototype.

It needs a platform with ENET0 enabled and the MDIO interface routed to the PHY. The Zynq block design and the platform are not included in this repository.
