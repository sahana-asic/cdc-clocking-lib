`timescale 1ns/1ps
// =============================================================================
// fifo_mem : simple dual-port memory (1 write port, 1 read port, 2 clocks)
// -----------------------------------------------------------------------------
// Written so Vivado can infer distributed/block RAM:
//   - no reset on the memory array
//   - write on clk_w, read address used on clk_r
// Decide (and document): registered read (1-cycle latency) or combinational
// read (first-word fall-through). This choice affects async_fifo's rdata timing.
// =============================================================================
module fifo_mem #(
    parameter int DATA_WIDTH = 8,
    parameter int ADDR_WIDTH = 4
) (
    input  logic                  clk_w,
    input  logic                  we,
    input  logic [ADDR_WIDTH-1:0] waddr,
    input  logic [DATA_WIDTH-1:0] wdata,

    input  logic                  clk_r,
    input  logic [ADDR_WIDTH-1:0] raddr,
    output logic [DATA_WIDTH-1:0] rdata
);

    // TODO 1: declare the memory array: logic [DATA_WIDTH-1:0] mem [2**ADDR_WIDTH];
    // TODO 2: write on posedge clk_w when we
    // TODO 3: read (registered on clk_r, or combinational -- your choice)

endmodule
