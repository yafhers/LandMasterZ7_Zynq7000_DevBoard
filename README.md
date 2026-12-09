<div align="center">

<img src="docs/banner.svg?v=1" alt="LandMaster Z7 - Zynq-7000 SoC development board" width="100%">

<img src="docs/assets/badges.svg?v=1" alt="Zynq-7000, DDR3L, Ethernet, USB host, VHDL, Vitis">

</div>

---

<img src="docs/assets/h-overview.svg?v=1" alt="Overview" width="100%">

**LandMaster Z7** is a development board for the AMD Zynq-7000 SoC, designed from scratch by Yafhers Mendoza and developed with [Cápsula Electrónica](https://capsulaelectronicafpga.com), a company in Lima, Peru. It combines a dual-core ARM Cortex-A9 processor and Artix-7 programmable logic in one chip, with DDR3L memory, Gigabit Ethernet, a USB host port, microSD and 40-pin expansion, for embedded Linux, SoC teaching and prototyping.

<p align="center">
  <img src="docs/photos/board-render.jpg?v=1" alt="3D render of the LandMaster Z7 board with a black solder mask" width="100%">
</p>

> **This is a prototype.** The board shown in the photos is not the final version. The Ethernet interface had problems and is still being validated, so the design can change before release. This README says what is validated and what is not.

> **The hardware design files are private.** This repository publishes the documentation, the photos and the demo projects. The schematic, the layout and the manufacturing files are not included.

<img src="docs/assets/h-arch.svg?v=1" alt="Architecture" width="100%">

<img src="docs/assets/architecture.svg?v=1" alt="LandMaster Z7 architecture, from USB-C, power and clocks to the Zynq-7000 and its memory and I/O" width="100%">

The USB-C PROG port connects an FTDI FT2232HL to the PC for JTAG programming and serial. The USB-C POWER port, or an external supply selected with jumper J2, feeds three buck converters. A 33.333 MHz crystal clocks the processing system (PS) and a 50 MHz oscillator clocks the programmable logic (PL). The PS reaches the DDR3L, the Ethernet PHY, the USB PHY and the microSD slot, and the PL drives the LEDs, the buttons and the expansion headers.

<img src="docs/assets/h-specs.svg?v=1" alt="Specifications" width="100%">

These values come from design v2 of the schematic and the prototype photos. They are the target of the board, not a list of validated features: see [Status](#status-and-next-steps).

| Block | Implementation |
| --- | --- |
| SoC | AMD Zynq-7000 XC7Z010, CLG400 package: dual Cortex-A9 (PS) and Artix-7 logic (PL) |
| DDR3L memory | Micron MT41K256M16TW-107, 512 MB (4 Gb), 16-bit bus |
| Ethernet | Realtek RTL8211E-VL Gigabit PHY with a HanRun HR911130A RJ45 |
| USB | USB 2.0 host: Microchip USB3320C PHY, TPS25221 power switch, USB-A connector |
| Storage | microSD slot (with level translation) and QSPI flash for boot |
| Programming | FTDI FT2232HL on a USB-C PROG connector, with a 93LC56B configuration EEPROM. A 6-pin JTAG header is also available |
| Boot mode | 3-pin jumper to select JTAG, QSPI or SD |
| Clocks | 33.333 MHz for the PS, 50 MHz for the PL (pin M19). Other crystals: 12 MHz (FT2232HL), 25 MHz (Ethernet PHY), 24 MHz (USB PHY) |
| User I/O | 6 LEDs in two groups (LED0, LED1), 2 push buttons (BTN0, BTN1), PROG button |
| Expansion | 40-pin 2x20 header, two 2x6 Pmod-style connectors (J4, J5), a 4-pin I2C header (GND, VCC, SDA, SCL) |
| Power | 5 V over USB-C, from the POWER connector or the PROG connector (jumper J2). Three TPS563201 buck converters |
| Design tool | Altium Designer |

<img src="docs/assets/h-hardware.svg?v=1" alt="Hardware" width="100%">

<p align="center">
  <img src="docs/photos/bringup-1.jpg?v=1" alt="LandMaster Z7 prototype powered up, with LEDs lit" width="49%">
  <img src="docs/photos/bringup-2.jpg?v=1" alt="LandMaster Z7 prototype connected over USB-C, with LEDs lit" width="49%">
</p>

<p align="center">
  <img src="docs/photos/board-bare.jpg?v=1" alt="Bare LandMaster Z7 PCB, green solder mask, before assembly" width="49%">
  <img src="docs/photos/board-poster.jpg?v=1" alt="LandMaster Z7 poster with the board render" width="49%">
</p>

The photos show the prototype in green. The black render is the intended look of the final board.

<img src="docs/assets/h-start.svg?v=1" alt="Getting started" width="100%">

1. Connect a USB-C cable to the **PROG** port. It programs the board and gives a serial port to the PC.
2. Set jumper **J2** to **USB** to power the board from that cable, or to **EXT** to use the POWER connector.
3. Install Vivado with Zynq-7000 support, and Vitis for the Ethernet test.
4. Follow [`demos/landmasterz7_test`](demos/landmasterz7_test/README.md) to build the LED demo and run it.

<img src="docs/assets/h-demos.svg?v=1" alt="Demos" width="100%">

| Demo | What it does | Where |
| --- | --- | --- |
| `demo_gpio` | Counts from 0 to 63 on the 6 LEDs every 500 ms | `demos/landmasterz7_test/src` |
| `demo_uart` | Sends a text line every second at 9600 baud and receives bytes | `demos/landmasterz7_test/src` |
| Ethernet PHY scan | Reads the PHY identifier and link status over MDIO from the Cortex-A9 | `demos/landmasterz7_test/vitis` |

<img src="docs/assets/h-pinout.svg?v=1" alt="Pin assignment" width="100%">

All PL pins used by the demos are LVCMOS33.

| Signal | Pin | Notes |
| --- | --- | --- |
| `clk` | M19 | 50 MHz oscillator |
| `leds[0]` to `leds[5]` | G14, L14, M15, L15, G17, N15 | 6 user LEDs |
| `switches[0]`, `switches[1]` | D19, D20 | Inputs named switches in the VHDL; BTN0 and BTN1 on the board |
| `uart_tx` | G19 | |
| `uart_rx` | H20 | |

<img src="docs/assets/h-status.svg?v=1" alt="Status and next steps" width="100%">

| Area | Status |
| --- | --- |
| Power, PL clock, LEDs and buttons | Demo available (`demo_gpio`) |
| UART | Demo available (`demo_uart`) |
| Ethernet | Problems found on the prototype. Under validation with the PHY scan |
| DDR3L, USB host, microSD, QSPI boot | Pending validation |
| Expansion headers | Pending validation |

**Next steps**

- [ ] Find and fix the Ethernet problem, then document the result.
- [ ] Validate DDR3L, USB host, microSD and QSPI boot.
- [ ] Release the final board revision.
- [ ] Add a PS and PL design that boots Linux.

<img src="docs/assets/h-docs.svg?v=1" alt="Documentation and support" width="100%">

LandMaster Z7 was developed with [Cápsula Electrónica](https://capsulaelectronicafpga.com). For questions about the board, write to capsulaelectronica@gmail.com.

<img src="docs/assets/h-structure.svg?v=1" alt="Repository structure" width="100%">

```text
.
├── README.md
├── docs/
│   ├── banner.svg
│   ├── assets/            SVG headers, badges and architecture diagram
│   └── photos/            Render, prototype photos and poster
└── demos/
    └── landmasterz7_test/
        ├── src/           VHDL: top level, GPIO and UART demos
        ├── constraints/   XDC for the Zynq-7000 XC7Z010 pins
        ├── tcl/           Vivado project scripts
        └── vitis/         Ethernet PHY scan for the Cortex-A9
```

Not published: schematic, layout, Gerber and component files.

---

<div align="center">

Made by **Yafhers Mendoza** · Electronic Engineer · FPGA · PCB Design · Embedded Systems

</div>
