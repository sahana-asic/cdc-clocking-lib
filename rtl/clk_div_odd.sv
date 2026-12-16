`timescale 1ns/1ps
// =============================================================================
// clk_div_odd : divide a clock by an ODD number N with 50% duty cycle
// -----------------------------------------------------------------------------
// Idea: a counter 0..N-1; generate one waveform on posedge and a copy shifted
//       by half a cycle on negedge; OR them -> 50% duty.
// Classic interview question: "divide by 3 with 50% duty cycle".
// NOTE: on FPGA, use an MMCM/PLL for real clocks; this is for learning.
// =============================================================================
module clk_div_odd #(
    parameter int N = 3     // odd, >= 3
) (
    input  logic clk_in,
    input  logic rst_n,
    output logic clk_out
);

    // TODO 1: counter 0..N-1 on posedge clk_in
    // TODO 2: clk_p: high for (N-1)/2 counts, registered on posedge
    // TODO 3: clk_n: clk_p re-registered on negedge clk_in
    // TODO 4: clk_out = clk_p | clk_n   -> check 50% duty in the testbench

endmodule
