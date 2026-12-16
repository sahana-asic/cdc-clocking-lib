# CDC & Clocking Library

Synthesizable SystemVerilog building blocks for **clock domain crossing (CDC)** and **clock generation**. Each block comes with a self-checking testbench.

> 🚧 Work in progress. Modules are being implemented one by one (see status below).

## Modules

| Module | What it does | Status |
|---|---|---|
| `sync_2ff` | N-stage flip-flop synchronizer for single-bit level signals | ⬜ TODO |
| `pulse_sync` | Transfers a 1-cycle pulse across clocks (toggle → sync → edge detect) | ⬜ TODO |
| `handshake_sync` | Multi-bit transfer with a 4-phase req/ack handshake | ⬜ TODO |
| `fifo_mem` | Dual-port, dual-clock memory | ⬜ TODO |
| `async_fifo` | Asynchronous FIFO with Gray-coded pointers, almost-full/empty flags | ⬜ TODO |
| `glitch_free_clk_mux` | Glitch-free switch between two asynchronous clocks | ⬜ TODO |
| `clk_div_odd` | Odd clock divider (÷N) with 50% duty cycle | ⬜ TODO |

## Async FIFO architecture

<!-- TODO: add docs/images/async_fifo_block.png (draw.io) -->

- Pointers are `ADDR_WIDTH+1` bits; the extra MSB distinguishes full from empty.
- Pointers cross domains in **Gray code**, so only one bit changes per increment.
- Full and empty are **pessimistic**: they may assert early, never late.

## Verification

| Check | Result |
|---|---|
| Random traffic, multiple clock ratios, scoreboard | ⬜ |
| Corner cases: full, empty, write-when-full, read-when-empty | ⬜ |
| SVA assertions | ⬜ |
| Verilator lint (`-Wall`) | ⬜ |
| Vivado `report_cdc` | ⬜ |

<!-- TODO: add a waveform screenshot: docs/images/async_fifo_wave.png -->

## Synthesis results (Zynq-7020)

| Module | LUTs | FFs | Fmax |
|---|---|---|---|
| `async_fifo` (8×16) | – | – | – |

## How to run

```bash
sudo apt install iverilog gtkwave    # one-time
make sim TOP=tb_async_fifo           # run a testbench
make wave TOP=tb_async_fifo          # view waveforms
make lint                            # Verilator lint
```

## What I learned

<!-- TODO: 3-4 lines once done -->

## References

- C. Cummings, *Simulation and Synthesis Techniques for Asynchronous FIFO Design*, SNUG 2002
- C. Cummings, *Clock Domain Crossing (CDC) Design & Verification Techniques Using SystemVerilog*, SNUG 2008
