`timescale 1ns/1ps
// =============================================================================
// async_fifo : asynchronous FIFO with Gray-coded pointer synchronization
// -----------------------------------------------------------------------------
// Reference: C. Cummings, "Simulation and Synthesis Techniques for
//            Asynchronous FIFO Design", SNUG 2002.
//
//   write domain                                  read domain
//   wptr_bin / wptr_gray --gray--> [sync_2ff] --> compare -> rempty
//   wfull <- compare <-- [sync_2ff] <--gray-- rptr_bin / rptr_gray
//
// Pointers are ADDR_WIDTH+1 bits: the extra MSB distinguishes FULL from EMPTY.
// =============================================================================
module async_fifo #(
    parameter int DATA_WIDTH   = 8,
    parameter int ADDR_WIDTH   = 4,                    // depth = 2**ADDR_WIDTH
    parameter int ALMOST_FULL  = (2**ADDR_WIDTH) - 2,  // threshold (words used)
    parameter int ALMOST_EMPTY = 2                     // threshold (words used)
) (
    // write domain
    input  logic                  wclk,
    input  logic                  wrst_n,
    input  logic                  winc,          // write request
    input  logic [DATA_WIDTH-1:0] wdata,
    output logic                  wfull,
    output logic                  walmost_full,

    // read domain
    input  logic                  rclk,
    input  logic                  rrst_n,
    input  logic                  rinc,          // read request
    output logic [DATA_WIDTH-1:0] rdata,
    output logic                  rempty,
    output logic                  ralmost_empty
);

    // ---------------- write side ----------------
    // TODO 1: binary + Gray write pointer (ADDR_WIDTH+1 bits)
    //         increment only when (winc && !wfull)
    //         gray = bin ^ (bin >> 1)
    // TODO 2: synchronize the READ Gray pointer into wclk (sync_2ff, WIDTH = ADDR_WIDTH+1)
    // TODO 3: wfull = next write Gray ptr == { ~rq2_wptr[MSB:MSB-1], rq2_wptr[MSB-2:0] }
    //         (top TWO bits inverted -- be ready to explain why!)
    // TODO 4: walmost_full: convert the synced read Gray ptr back to binary,
    //         compute fill level, compare with ALMOST_FULL

    // ---------------- read side -----------------
    // TODO 5: binary + Gray read pointer; increment only when (rinc && !rempty)
    // TODO 6: synchronize the WRITE Gray pointer into rclk
    // TODO 7: rempty = next read Gray ptr == synced write Gray ptr
    // TODO 8: ralmost_empty (same idea as walmost_full)

    // ---------------- memory --------------------
    // TODO 9: instantiate fifo_mem (address = lower ADDR_WIDTH bits of the binary pointers)

    // ---------------- assertions (simulation) ---
    // TODO 10: SVA, e.g.
    //   - never write when full is accepted
    //   - Gray pointer changes by at most 1 bit per clock ($countones(g ^ $past(g)) <= 1)

endmodule
