# Traffic Light Controller with VGA Display

A Verilog FPGA project that controls a four-way (N/E/S/W) intersection and displays it live over VGA (640x480 @ 60 Hz), including traffic light signals and countdown timers for each direction.

## Features

- FSM-based traffic light sequencing (15 s green, 2 s yellow)
- 1 Hz state clock and 25 MHz pixel clock derived from a 100 MHz board clock
- VGA output with on-screen road, signal lights, and two-digit timers
- `start` and `reset` inputs

## Files

| File | Description |
|------|-------------|
| `tl_controller_with_vga.v` | Top module: FSM, VGA timing and drawing |
| `timer.v` | Countdown timer for each direction |
| `font_style.v` | ASCII font ROM for the on-screen digits |

## Ports

| Port | Dir | Description |
|------|-----|-------------|
| `clk` | in | 100 MHz system clock |
| `reset` | in | Asynchronous reset |
| `start` | in | Starts the light sequence |
| `hsync`, `vsync` | out | VGA sync signals |
| `vga_r`, `vga_g`, `vga_b` | out | 4-bit colour channels |

## Usage

1. Add the Verilog files to a Vivado (or similar) project.
2. Map the ports to your board's pins with a constraints file.
3. Build, program the FPGA, and connect a VGA monitor.
4. Press `reset`, then raise `start`.
<p align="center">
  <img src="images.jpg" width="400" alt="Digilent Nexys 4 DDR FPGA board">
</p>
## Customization

Change `LONG_TIME` and `SHORT_TIME` to adjust the signal timing.

