`timescale 1ns/1ps
// =============================================================================
// sync_2ff : multi-stage flip-flop synchronizer for SINGLE-BIT signals
// -----------------------------------------------------------------------------
// Use for: level signals (enable, status flags) crossing into clk_dst.
// Do NOT use for: multi-bit binary buses (bits may settle on different cycles)
//                 or 1-cycle pulses from a faster clock (they can be missed).
//
// Latency: STAGES clk_dst cycles (STAGES+1 if d_async changes right at an edge).
// =============================================================================
module sync_2ff #(
    parameter int WIDTH  = 1,   // number of INDEPENDENT 1-bit signals
    parameter int STAGES = 2    // >= 2; more stages -> higher MTBF, more latency
) (
    input  logic             clk_dst,   // destination clock
    input  logic             rst_n,     // active-low async reset (destination domain)
    input  logic [WIDTH-1:0] d_async,   // signal from the source domain
    output logic [WIDTH-1:0] q_sync     // synchronized signal
);

    // Synchronizer chain: sync_ff[0] is the first (possibly metastable) stage,
    // sync_ff[STAGES-1] is the last (stable) stage.
    // ASYNC_REG tells Vivado to place these flops close together (maximum
    // settling time), to recognise them as a synchronizer in report_cdc, and
    // not to optimise them away.
    (* ASYNC_REG = "TRUE" *) logic [STAGES-1:0][WIDTH-1:0] sync_ff;

    always_ff @(posedge clk_dst or negedge rst_n) begin
        if (!rst_n)
            sync_ff <= '0;
        else
            sync_ff <= {sync_ff[STAGES-2:0], d_async};   // shift one stage per clock
    end

    assign q_sync = sync_ff[STAGES-1];

endmodule
