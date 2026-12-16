`timescale 1ns/1ps
// =============================================================================
// glitch_free_clk_mux : switches between two ASYNCHRONOUS clocks without
//                       producing glitches or runt pulses on clk_out
// -----------------------------------------------------------------------------
// Idea: each clock has an enable flop chain clocked on its OWN NEGATIVE edge.
//   en0 is set only when sel = 0 AND clock 1 is already disabled (and vice versa).
//   For async clocks, synchronize the cross-enable with 2 negedge flops.
//   clk_out = (clk0 & en0) | (clk1 & en1)
// NOTE: in an ASIC you would use clock-gating cells; on FPGA prefer BUFGMUX.
//       This RTL version is for learning / interview purposes -- say so in the README.
// =============================================================================
module glitch_free_clk_mux (
    input  logic clk0,
    input  logic clk1,
    input  logic rst_n,
    input  logic sel,      // 0 -> clk0, 1 -> clk1 (asynchronous to both clocks)
    output logic clk_out
);

    // TODO 1: en0 path: (~sel & ~en1_synced) -> 2 flops on negedge clk0
    // TODO 2: en1 path: ( sel & ~en0_synced) -> 2 flops on negedge clk1
    // TODO 3: clk_out = (clk0 & en0) | (clk1 & en1)
    // TODO 4: in the testbench, check clk_out never has a high/low pulse shorter
    //         than the faster clock's half period

endmodule
