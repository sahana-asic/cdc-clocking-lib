`timescale 1ns/1ps
// =============================================================================
// sync_2ff : multi-stage flip-flop synchronizer for SINGLE-BIT signals
// -----------------------------------------------------------------------------
// Use for: level signals (enable, status flags) crossing into clk_dst.
// Do NOT use for: multi-bit binary buses (bits may settle on different cycles)
//                 or 1-cycle pulses from a faster clock (they can be missed).
// =============================================================================
module sync_2ff #(
    parameter int WIDTH  = 1,   // number of INDEPENDENT 1-bit signals
    parameter int STAGES = 2    // >= 2; more stages -> higher MTBF, more latency
) (
    input  logic             clk_dst,   // destination clock
    input  logic             rst_n,     // active-low reset (destination domain)
    input  logic [WIDTH-1:0] d_async,   // signal from the source domain
    output logic [WIDTH-1:0] q_sync     // synchronized signal
);

    // TODO 1: declare a shift register of STAGES x WIDTH flops.
    //         Add (* ASYNC_REG = "TRUE" *) so Vivado places them together.
    // TODO 2: on reset clear all stages; otherwise shift d_async in.
    // TODO 3: drive q_sync from the LAST stage.

endmodule
