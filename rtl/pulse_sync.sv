`timescale 1ns/1ps
// =============================================================================
// pulse_sync : transfers a 1-cycle pulse from clk_src to clk_dst
// -----------------------------------------------------------------------------
// Method: toggle -> synchronize -> edge detect
//   src: every input pulse flips a toggle flop (a level that lasts)
//   dst: synchronize the toggle (sync_2ff), XOR with its delayed copy
//        -> one 1-cycle pulse in the destination domain per input pulse
//
// Latency: 3-4 clk_dst cycles.
// LIMIT:   input pulses must be at least ~3 clk_dst cycles apart. If two
//          pulses arrive closer, the output pulses merge, or the toggle flips
//          twice between clk_dst edges and both pulses are lost.
// =============================================================================
module pulse_sync (
    input  logic clk_src,
    input  logic rst_src_n,
    input  logic pulse_in,      // 1-cycle pulse, clk_src domain

    input  logic clk_dst,
    input  logic rst_dst_n,
    output logic pulse_out      // 1-cycle pulse, clk_dst domain
);

    // Source domain: each pulse flips the toggle
    logic toggle;
    always_ff @(posedge clk_src or negedge rst_src_n) begin
        if (!rst_src_n)    toggle <= 1'b0;
        else if (pulse_in) toggle <= ~toggle;
    end

    // Destination domain: synchronize the toggle (the only signal that crosses)
    logic synced;
    sync_2ff #(.WIDTH(1), .STAGES(2)) u_sync (
        .clk_dst (clk_dst),
        .rst_n   (rst_dst_n),
        .d_async (toggle),
        .q_sync  (synced)
    );

    // Destination domain: remember the previous synced value
    logic delayed;
    always_ff @(posedge clk_dst or negedge rst_dst_n) begin
        if (!rst_dst_n) delayed <= 1'b0;
        else            delayed <= synced;
    end

    // A change in the synced toggle = one input pulse
    assign pulse_out = synced ^ delayed;

endmodule
