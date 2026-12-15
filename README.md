# UART Controller in Verilog

A parameterized UART controller with transmitter, receiver, baud-rate generator,
parity generation/checking, and a loopback simulation testbench.

## Features

- 8-bit UART data path (parameterized)
- 1 stop bit
- Configurable parity:
  - `PARITY_MODE = 0`: no parity (8N1)
  - `PARITY_MODE = 1`: even parity (8E1)
  - `PARITY_MODE = 2`: odd parity (8O1)
- Parameterized clock frequency and baud rate
- TX busy and completion indicators
- RX valid, busy, parity-error, and framing-error indicators
- Two-flop synchronizer on asynchronous RX input
- Icarus Verilog and GTKWave support

## Default configuration

| Parameter | Value |
|---|---:|
| Clock | 50 MHz |
| Baud rate | 9600 |
| Data bits | 8 |
| Parity | Even |
| Stop bits | 1 |
| Frame | 8E1 |

The integer divider is `CLK_FREQ / BAUD_RATE`. At 50 MHz and 9600 baud,
the divider is 5208, giving a small baud-rate approximation error.

## Directory structure

```text
UART_Controller/
├── RTL/
│   ├── baud_gen.v
│   ├── uart_parity.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_top.v
├── TB/
│   └── tb_uart_top.v
├── SIM/
├── README.md
└── Makefile
```

## Run simulation

From the repository root:

```bash
make run
```

Or compile and run manually:

```bash
mkdir -p SIM
iverilog -g2012 -s tb_uart_top -o SIM/uart_sim \
  RTL/baud_gen.v RTL/uart_parity.v RTL/uart_tx.v \
  RTL/uart_rx.v RTL/uart_top.v TB/tb_uart_top.v
vvp SIM/uart_sim
```

Open the waveform:

```bash
gtkwave SIM/uart_top.vcd
```

## Top-level interface

- `tx_start`, `tx_data`: request a transmit frame
- `tx`, `tx_busy`, `tx_done`: transmitter interface
- `rx`: asynchronous serial input
- `rx_data`, `rx_valid`, `rx_busy`: receiver interface
- `parity_error`: one-clock-cycle pulse when received parity is incorrect
- `framing_error`: one-clock-cycle pulse when the sampled stop bit is LOW

For a loopback test, connect `tx` to `rx`.

## Important design notes / limitations

- This is an educational RTL implementation, not a production-certified UART IP.
- The receiver uses a two-flop synchronizer and center sampling based on an
  integer clocks-per-bit count. It does not implement 16x oversampling,
  fractional baud generation, configurable stop-bit count, or break detection.
- `rx_valid`, `parity_error`, `framing_error`, and `tx_done` are pulse outputs.
- The transmitter accepts `tx_start` only in IDLE; requests while busy are ignored.
- The receiver reports `rx_valid` only when the stop bit is HIGH and parity is
  correct (or parity is disabled).
- A real system should verify clock tolerance, reset strategy, metastability
  constraints, and timing across the intended operating range.

## Suggested future improvements

1. Add directed tests for parity-error and framing-error detection.
2. Add reset-during-transmission and busy-request tests.
3. Add 16x oversampling and a fractional baud-rate generator.
4. Add SystemVerilog assertions and constrained-random verification.
5. Run synthesis and timing analysis with an open-source RTL-to-GDS flow.
