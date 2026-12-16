// =============================================================================
// tb_async_fifo : self-checking testbench for async_fifo
// -----------------------------------------------------------------------------
// Run:  make sim TOP=tb_async_fifo      Waves:  make wave TOP=tb_async_fifo
// =============================================================================
`timescale 1ns/1ps

module tb_async_fifo;

    localparam int DATA_WIDTH = 8;
    localparam int ADDR_WIDTH = 4;

    // Change these to test different clock ratios (fast write / fast read / odd ratios)
    localparam real WCLK_PERIOD = 10.0;   // 100 MHz
    localparam real RCLK_PERIOD = 27.0;   // ~37 MHz

    logic wclk = 0, rclk = 0;
    logic wrst_n, rrst_n;
    logic winc, rinc;
    logic [DATA_WIDTH-1:0] wdata, rdata;
    logic wfull, walmost_full, rempty, ralmost_empty;

    always #(WCLK_PERIOD/2) wclk = ~wclk;
    always #(RCLK_PERIOD/2) rclk = ~rclk;

    async_fifo #(.DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) dut (.*);

    // ---------------- scoreboard ----------------
    logic [DATA_WIDTH-1:0] expected_q [$];   // reference model: a simple queue
    int errors = 0;
    int n_written = 0, n_read = 0;

    // TODO 1: WRITE monitor -- on posedge wclk, if (winc && !wfull) push wdata to expected_q
    // TODO 2: READ checker  -- on the cycle rdata is valid (depends on your fifo_mem
    //         read latency!), pop expected_q and compare; increment errors on mismatch

    // ---------------- stimulus ------------------
    initial begin
        $dumpfile("sim/tb_async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);

        winc = 0; rinc = 0; wdata = '0;
        wrst_n = 0; rrst_n = 0;
        #100;
        wrst_n = 1; rrst_n = 1;

        // TODO 3: test 1 -- write until full, check wfull asserts and extra writes are ignored
        // TODO 4: test 2 -- read until empty, check rempty asserts
        // TODO 5: test 3 -- random winc/rinc for e.g. 10_000 cycles
        // TODO 6: test 4 -- reset in the middle of traffic

        #1000;
        if (errors == 0) $display("PASS: %0d written, %0d read", n_written, n_read);
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    // Safety timeout
    initial begin
        #5_000_000;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
