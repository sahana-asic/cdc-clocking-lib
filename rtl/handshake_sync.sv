`timescale 1ns/1ps
// =============================================================================
// handshake_sync : moves a MULTI-BIT word between clock domains using
//                  a 4-phase req/ack handshake
// -----------------------------------------------------------------------------
//  src: latch data, raise req  ------(sync)------>  dst: see req, capture data,
//                                                        pulse dst_valid, raise ack
//  src: see ack, drop req      <-----(sync)-------  dst: see req low, drop ack
//  src: ready for next word
// Data is held STABLE while req is high, so it is safe to sample in clk_dst
// without synchronizing every bit. Slow (several cycles per word) but always safe.
// =============================================================================
module handshake_sync #(
    parameter int WIDTH = 8
) (
    // source domain
    input  logic             clk_src,
    input  logic             rst_src_n,
    input  logic             src_valid,   // request to send src_data
    input  logic [WIDTH-1:0] src_data,
    output logic             src_ready,   // high when a new word can be accepted

    // destination domain
    input  logic             clk_dst,
    input  logic             rst_dst_n,
    output logic             dst_valid,   // 1-cycle pulse: dst_data is new
    output logic [WIDTH-1:0] dst_data
);

    // TODO 1: src side FSM: IDLE -> REQ (hold data, req=1) -> wait ack -> drop req -> wait !ack
    // TODO 2: synchronize req into clk_dst   (sync_2ff)
    // TODO 3: dst side: on rising edge of synced req -> capture data, pulse dst_valid, ack=1;
    //         when synced req falls -> ack=0
    // TODO 4: synchronize ack back into clk_src (sync_2ff)
    // TODO 5: src_ready = 1 only in IDLE

endmodule
