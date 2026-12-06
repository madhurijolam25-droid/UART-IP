# UART IP — Revision Notes

## 1. What is UART?
**UART** stands for **Universal Asynchronous Receiver-Transmitter**. It converts parallel data into serial data for transmission and converts received serial data back into parallel data.

Signals:
- **TX**: Transmit serial data.
- **RX**: Receive serial data.
- **GND**: Common ground.

For two devices: A TX → B RX, A RX → B TX, and connect GND.

## 2. Why is UART asynchronous?
UART does not transmit a separate clock. Both devices agree on a baud rate in advance; the receiver uses its own clock to sample incoming data. Start and stop bits identify frame boundaries and help the receiver synchronize.

## 3. UART frame format: 8N1
A common format is **8N1**:
- 8 data bits
- N = no parity
- 1 stop bit

Frame: `Idle HIGH | Start LOW | 8 data bits | Stop HIGH`

UART convention is **LSB first** (least significant bit first).

Example byte `8'b10110010` is sent in this order:
`0 → 1 → 0 → 0 → 1 → 1 → 0 → 1`

## 4. Baud rate and bit timing
`T_bit = 1 / Baud_Rate`

At 9600 baud:
`T_bit = 1 / 9600 ≈ 104.167 µs`

For a 50 MHz system clock:
`T_clk = 1 / 50 MHz = 20 ns`

Approximate clock cycles per UART bit:
`N = f_clk / Baud_Rate = 50,000,000 / 9600 ≈ 5208.33`

Counters use integer counts. Choosing 5208 cycles gives:
`Baud_actual = 50,000,000 / 5208 ≈ 9600.61 baud`

This is a small baud error. Combined transmitter and receiver clock errors must remain within the receiver's sampling tolerance.

### Baud generator concept
1. Increment a counter each system-clock cycle.
2. At the terminal count, generate a one-cycle baud tick.
3. Reset the counter.
4. UART logic uses the tick to advance bit timing.

The baud tick is an enable pulse; the design does not necessarily need a separate physical clock.

## 5. Why the start bit is needed
RX is normally HIGH while idle. At the beginning of a frame, TX drives it LOW. The receiver detects this falling edge and begins timing samples.

The receiver checks near the middle of the start bit, then samples data bits near their centers. The first data-bit center is approximately **1.5 bit periods after the start edge**:
- 0.5 bit period to the start-bit center
- 1 more bit period to the first data-bit center

At 9600 baud: `1.5 × 104.167 µs ≈ 156.25 µs`

Practical receivers often oversample (commonly 8× or 16×) for better timing robustness and start-bit validation.

## 6. What if bit order is mismatched?
If TX sends MSB first but RX interprets LSB first, the bits are reversed and the byte is wrong.

Original: `10110010`
LSB-first stream: `0 → 1 → 0 → 0 → 1 → 1 → 0 → 1`
Reconstructed in the opposite order: `01001101`

UART framing can still appear valid; start/stop bits do not inherently detect bit-order mismatch.

## 7. UART transmitter IP architecture

| Block | Responsibility |
|---|---|
| Input/data buffer | Holds byte to transmit |
| TX FSM | Controls frame sequence |
| Shift register | Shifts data out LSB first |
| Baud counter/generator | Produces bit-period ticks |
| Bit counter | Counts transmitted bits |
| TX output logic | Drives serial TX |
| Status logic | Generates `busy` and optionally `done` |

Typical FSM: `IDLE → START → DATA → STOP → IDLE`

- **IDLE**: Wait for request; TX HIGH.
- **START**: TX LOW for one bit period.
- **DATA**: Send 8 bits LSB first, one per baud tick.
- **STOP**: TX HIGH for one bit period.
- **Return to IDLE**: Mark transfer complete.

A receiver needs an RX synchronizer, start detector, sample timing, receive shift register, and framing-error detection.

## 8. Initial UART IP specification
These are proposed learning-design choices, not universal UART requirements.

| Parameter | Initial value |
|---|---|
| Data width | 8 bits |
| Baud rate | 9600 |
| System clock | 50 MHz |
| Frame format | 8N1 |
| Parity | None |
| Stop bits | 1 |
| Bit order | LSB first |
| TX/RX | Both in full IP; develop separately |
| FIFO | Initially omitted |
| Reset | Active-low synchronous reset |

Before RTL, define whether baud/data width are fixed or parameterized, plus the behavior of `start`, `busy`, `done`, and data-valid signals.

## 9. Verification checklist
UART TX:
- TX HIGH during idle.
- Start bit LOW for exactly one bit period.
- Data sent LSB first.
- All 8 bits transmitted.
- Stop bit HIGH for configured duration.
- `busy` asserted during transmission.
- `done` behavior matches specification.
- Request while busy handled as specified.
- Reset behavior verified in idle and during transmission.
- Baud-divider timing checked for supported clock/baud combinations.

UART RX:
- Valid start detection and mid-bit sampling.
- Correct byte reconstruction.
- Back-to-back frames.
- False-start detection.
- Framing-error detection.
- RX synchronization.
- Baud mismatch tolerance.

## 10. Next learning steps
1. Design and verify baud-rate tick generator.
2. Draw TX FSM and define transitions.
3. Design TX shift register and bit counter.
4. Integrate TX RTL and testbench.
5. Add RX.
6. Integrate into reusable UART IP.
7. Run lint, simulation, synthesis, timing checks, and ORFS physical design.

**Key takeaway:** UART IP is reusable hardware composed of timing logic, control FSMs, shift registers, counters, interfaces, and verification collateral.

## 11. Verilog implementation

The repository includes Verilog RTL for a 50 MHz / 9600 baud 8N1 UART:

- Parameterized TX/RX baud tick generation
- LSB-first transmitter FSM
- 16× oversampled receiver with start validation and framing-error reporting
- Integrated full-duplex top level
- Loopback testbench for 0x55, 0xA5, and 0x3C

### Run locally

Requirements: Icarus Verilog and optionally Verilator.

```sh
make test
make lint
```

GitHub Actions runs the loopback simulation and Verilator lint on every push and pull request.

### Interface

`tx_start`, `tx_data[7:0]`, `tx`, `tx_busy`, and `tx_done` form the transmit interface. `rx`, `rx_data[7:0]`, `rx_valid`, and `framing_error` form the receive interface.
