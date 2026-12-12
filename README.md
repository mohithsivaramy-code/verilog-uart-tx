# UART Transmitter (Verilog)

A learning project for simulating an 8N1 UART transmitter. It sends bytes one at a time. There is no receiver, and the design has not been tested on a physical board.

## Files
- `uart_tx.v`: transmitter
- `tb_uart_tx.v`: self-checking simulation
- `uart_tx.vcd`: simulation waveform (generated when the test runs)

## Run the simulation
With Icarus Verilog installed, run these commands in the project folder:

```sh
iverilog -g2012 -s tb_uart_tx -o sim.out uart_tx.v tb_uart_tx.v
vvp sim.out
```

Expected: three "PASS: transmitted" lines and "PASS: all UART checks". Open `uart_tx.vcd` in GTKWave and add `clk`, `start`, `busy`, and `tx` to the waveform view.

## What to look for
- `tx` is high when idle. A low start bit begins the frame.
- Eight data bits follow, least significant bit first, then one high stop bit.
- `busy` stays high for the complete frame. A start pulse during that time is ignored.
- The test checks every cycle of each bit for 0x53, 0x00, and 0xFF. It also checks that changing the input after launch does not change the byte being sent.

The testbench uses 8 clock cycles per bit to keep the waveform small. The default transmitter setting of 5208 cycles per bit is for a 50 MHz clock at approximately 9600 baud.

## Attribution
Starter RTL and testbench generated with AI assistance. This repository is for learning; only claim changes and tests you personally made or ran.
