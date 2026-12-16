`timescale 1ns/1ps
// =============================================================================
// pulse_sync : transfers a 1-cycle pulse from clk_src to clk_dst
// -----------------------------------------------------------------------------
// Method: toggle -> synchronize -> edge detect
//   src: every input pulse flips a toggle flop
//   dst: synchronize the toggle (sync_2ff), XOR with its delayed copy
//        -> one 1-cycle pulse in the destination domain
// LIMIT: input pulses must be spaced far enough apart for the destination
//        to see every toggle. Work out (and document in the README) the
//        minimum spacing in terms of the two clock periods.
// =============================================================================
module pulse_sync (
    input  logic clk_src,
    input  logic rst_src_n,
    input  logic pulse_in,      // 1-cycle pulse, clk_src domain

    input  logic clk_dst,
    input  logic rst_dst_n,
    output logic pulse_out      // 1-cycle pulse, clk_dst domain
);

    // TODO 1: toggle flop in clk_src domain (flips when pulse_in = 1)
    // TODO 2: synchronize the toggle into clk_dst (instantiate sync_2ff)
    // TODO 3: register the synchronized toggle once more
    // TODO 4: pulse_out = synced ^ synced_delayed

endmodule
