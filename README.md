# UART Controller in Verilog

A parameterized UART controller implemented in Verilog HDL. The project contains a baud-rate tick generator, UART transmitter, UART receiver, parity generation/checking logic, and simulation testbenches.

The default top-level configuration is **50 MHz clock, 9600 baud, 8 data bits, even parity, and 1 stop bit (8E1)**.

## Project status

- RTL simulation: completed for the test scenarios listed in the verification section.
- Simulator: Icarus Verilog 12.0.
- Waveform viewer: GTKWave 3.3.116.
- Verification: directed simulation testbenches using `make run`.
- This is an educational RTL project, not production-qualified UART IP.

## Features

- Parameterized clock frequency, baud rate, and data width.
- UART TX and RX.
- LSB-first serial data transmission.
- Configurable parity:
  - `PARITY_MODE = 0`: no parity (8N1)
  - `PARITY_MODE = 1`: even parity (8E1)
  - `PARITY_MODE = 2`: odd parity (8O1)
- TX status: `tx_busy`, `tx_done`.
- RX status: `rx_busy`, `rx_valid`.
- RX parity and framing error indicators.
- Two-flop synchronizer on the asynchronous RX input.
- Loopback integration test.

## Default configuration

| Parameter | Default |
|---|---:|
| `CLK_FREQ` | 50,000,000 Hz |
| `BAUD_RATE` | 9,600 baud |
| `DATA_WIDTH` | 8 |
| `PARITY_MODE` | `2'd1` (even) |
| Stop bits | 1 |
| Frame format | 8E1 |

The baud generator uses an integer divider:

```text
DIVISOR = CLK_FREQ / BAUD_RATE
```

For the default values, the integer divisor is 5208. The generated `baud_tick` is a one-system-clock-cycle enable pulse; it is not a separately generated clock.

## Architecture

```mermaid
flowchart LR
    CLK[System clock and reset] --> BG[Baud tick generator]
    BG --> TX[UART transmitter]
    TX --> SERIAL[TX serial output]
    SERIAL -. external loopback / serial link .-> RXIN[RX serial input]
    RXIN --> SYNC[Two-flop synchronizer]
    SYNC --> RX[UART receiver]
    TX --> TXS[TX busy / done]
    RX --> RXS[RX data / valid]
    RX --> ERR[Parity / framing errors]
    PAR[Parity generation and checking] --- TX
    PAR --- RX
```

## Repository structure

```text
UART_Controller/
├── RTL/
│   ├── baud_gen.v
│   ├── uart_parity.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_top.v
├── TB/
│   ├── tb_baud_gen.v
│   ├── tb_uart_parity.v
│   ├── tb_uart_tx.v
│   ├── tb_uart_rx.v
│   ├── tb_uart_error.v
│   └── tb_uart_top.v
├── SIM/
│   ├── waveforms/
│   └── screenshots/
├── .gitignore
├── Makefile
└── README.md
```

## RTL module descriptions

| Module | Responsibility |
|---|---|
| `baud_gen` | Generates a one-cycle baud enable pulse from the system clock. |
| `uart_parity` | Generates even/odd parity and compares received parity. |
| `uart_tx` | Serializes a data word, LSB first, with start, optional parity, and stop bits. |
| `uart_rx` | Synchronizes and samples the serial input, reconstructs the data word, and checks parity/stop bit. |
| `uart_top` | Integrates the baud generator, TX, and RX. |

## Tools

| Tool | Version used |
|---|---|
| Icarus Verilog | 12.0 |
| GTKWave | 3.3.116 |
| Make | Used to run the project Makefile |
| Verilog | RTL and testbench source |

## Run the simulations

Run commands from the repository root.

Run the complete test suite:

```bash
make run
```

Run individual test groups:

```bash
make run-baud
make run-parity
make run-tx-even
make run-tx-odd
make run-tx-none
make run-rx-even
make run-rx-odd
make run-rx-none
make run-errors
make run-top
```

The Makefile compiles the selected testbench with Icarus Verilog and executes it with `vvp`. Simulation executables and VCD files are written under `SIM/waveforms/`.

To open a waveform, for example:

```bash
gtkwave SIM/waveforms/uart_top.vcd
```

The TX and RX mode-specific testbenches currently write to a common VCD filename (`SIM/tb_uart_tx.vcd` and `SIM/tb_uart_rx.vcd`). Save or rename each VCD after running a mode if you want to preserve all mode-specific waveforms.

## Verification results

The following results are from the submitted `make run` terminal output.

| Testbench / invocation | Scenario checked | Result |
|---|---|---|
| `tb_baud_gen` | Tick pulse width and interval using a reduced 16-clock divider | PASS |
| `tb_uart_parity` | Even and odd parity generation/comparison for all 256 8-bit values | PASS |
| `tb_uart_parity` | No-parity mode disables parity error | PASS |
| `tb_uart_tx` | Even parity frame | PASS |
| `tb_uart_tx` | Odd parity frame | PASS |
| `tb_uart_tx` | No-parity frame | PASS |
| `tb_uart_rx` | Receives `0xB2` in even parity mode | PASS |
| `tb_uart_rx` | Receives `0xB2` in odd parity mode | PASS |
| `tb_uart_rx` | Receives `0xB2` in no-parity mode | PASS |
| `tb_uart_error` | Incorrect parity is detected/rejected | PASS |
| `tb_uart_error` | LOW stop bit produces framing error | PASS |
| `tb_uart_top` | Default 50 MHz / 9600 baud even-parity loopback receives `0xB2` | PASS |

The submitted run completed all Makefile targets without a reported compile or simulation failure. The terminal output contained 11 `PASS` messages across the testbench runs.

### Verification scope and limitations

These are directed RTL simulations, not formal verification or exhaustive protocol qualification. The testbenches cover the scenarios listed above. They do not currently demonstrate all corner cases, including reset during an active frame, start requests while TX is busy, back-to-back traffic, false-start glitches, clock mismatch tolerance, or all possible timing offsets.

## Waveform evidence

Screenshots are stored in `SIM/screenshots/`.

### Top-level loopback

![UART top-level loopback waveform](SIM/screenshots/UART_Top.png)

### Baud tick generation

![Baud generator waveform](SIM/screenshots/BAUD_Genrator.png)

### Transmitter

![UART TX even parity waveform](SIM/screenshots/UART_TX_Even.png)

![UART TX no parity waveform](SIM/screenshots/UART_TX_None.png)

### Receiver

![UART RX even parity waveform](SIM/screenshots/UART_RX_Even.png)

![UART RX odd parity waveform](SIM/screenshots/UART_RX_Odd.png)

### Parity generation and checking

![Parity checker waveform](SIM/screenshots/Parity_Checker.png)

### Error detection

![UART parity and framing error waveform](SIM/screenshots/UART_Error.png)

Note: the current screenshot set includes TX even/no-parity and RX even/odd examples. The terminal test results also show TX odd and RX no-parity tests passing; their separate screenshots are not included in this set.

## Interface summary

### Transmitter

- `tx_start`: requests a transmission; sampled when the transmitter is idle.
- `tx_data`: parallel data word to transmit.
- `tx`: serial output; idle and stop level is HIGH.
- `tx_busy`: indicates that the transmitter is not idle.
- `tx_done`: one-clock-cycle completion pulse.

### Receiver

- `rx`: asynchronous serial input.
- `rx_data`: most recently accepted parallel data word.
- `rx_valid`: one-clock-cycle pulse when a frame is accepted.
- `rx_busy`: indicates that the receiver is processing a frame.
- `parity_error`: one-clock-cycle pulse when received parity is incorrect.
- `framing_error`: one-clock-cycle pulse when the sampled stop bit is LOW.

## Design limitations

- The receiver uses a two-flop synchronizer and integer-count center sampling; it does not implement 16x oversampling.
- Baud generation uses integer division, not a fractional divider.
- The design supports one stop bit; configurable stop-bit counts are not implemented.
- Break detection and advanced noise/glitch filtering are not implemented.
- The TX accepts `tx_start` while in IDLE; requests while busy are not queued.
- The design has not been synthesized or timing-closed for a target FPGA/ASIC in this project.

## Possible future improvements

1. Add reset-during-frame, busy-start, back-to-back, and false-start tests.
2. Add oversampling and improved baud-rate error handling.
3. Add configurable stop-bit count and break detection.
4. Add SystemVerilog assertions and constrained-random verification.
5. Run synthesis and timing analysis for a selected FPGA or open-source ASIC flow.

## Author

**Kishan**

## License

No license has been specified. Add a license file if you intend to define reuse and distribution permissions.
