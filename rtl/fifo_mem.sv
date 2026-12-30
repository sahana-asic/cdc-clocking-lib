`timescale 1ns/1ps
// =============================================================================
// fifo_mem : simple dual-port memory (1 write port, 1 read port, 2 clocks)
// -----------------------------------------------------------------------------
// Written so Vivado can infer distributed RAM (LUTRAM):
//   - no reset on the memory array
//   - write is synchronous to clk_w
//   - read is COMBINATIONAL: rdata = mem[raddr] with no clock delay
//     ("first-word fall-through"). async_fifo relies on this: the word at the
//     head of the FIFO is visible on rdata as soon as empty goes low.
// clk_r is kept as a port so the read side can be switched to a registered
// (block RAM) read later without changing async_fifo's port list.
// =============================================================================
module fifo_mem #(
    parameter int DATA_WIDTH = 8,
    parameter int ADDR_WIDTH = 4
) (
    input  logic                  clk_w,
    input  logic                  we,
    input  logic [ADDR_WIDTH-1:0] waddr,
    input  logic [DATA_WIDTH-1:0] wdata,

    /* verilator lint_off UNUSED */
    input  logic                  clk_r,   // unused with combinational read
    /* verilator lint_on UNUSED */
    input  logic [ADDR_WIDTH-1:0] raddr,
    output logic [DATA_WIDTH-1:0] rdata
);

    localparam int DEPTH = 2**ADDR_WIDTH;

    // The storage: DEPTH words, each DATA_WIDTH bits. No reset (RAM inference).
    logic [DATA_WIDTH-1:0] mem [DEPTH];

    // Write port: on a rising clk_w edge, if we is high, store wdata at waddr.
    always_ff @(posedge clk_w) begin
        if (we)
            mem[waddr] <= wdata;
    end

    // Read port: combinational, rdata follows raddr immediately.
    assign rdata = mem[raddr];

endmodule
