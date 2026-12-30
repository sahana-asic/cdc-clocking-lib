`timescale 1ns/1ps
// =============================================================================
// tb_pulse_sync : self-checking testbench for pulse_sync
// -----------------------------------------------------------------------------
// Sends N_PULSES 1-cycle pulses from 100 MHz to ~37 MHz with random gaps.
// Checks: no pulse after reset, every pulse arrives exactly once (sent == got),
//         and every output pulse is exactly 1 clk_dst cycle long.
// Try MIN_GAP = MAX_GAP = 2 to see the minimum-spacing limit fail.
// Run:  make sim TOP=tb_pulse_sync
// =============================================================================
module tb_pulse_sync;

    // ---------------- settings ----------------
    localparam int N_PULSES = 50;    // how many pulses to send
    localparam int MIN_GAP  = 10;    // clk_src cycles between pulses (try 2!)
    localparam int MAX_GAP  = 20;

    // ---------------- signals ----------------
    logic clk_src  = 0;
    logic clk_dst  = 0;
    logic rst_src_n  = 0;              // start in reset (active-low)
    logic rst_dst_n  = 0;
    logic pulse_in = 0;
    logic pulse_out;

    int   sent   = 0;                // pulses sent in
    int   got    = 0;                // pulses that came out
    int   errors = 0;
    logic prev_out = 0;              // pulse_out in the previous clk_dst cycle

    // ---------------- clocks ----------------
    always #5    clk_src = ~clk_src; // 100 MHz (10 ns period)
    always #13.5 clk_dst = ~clk_dst; // ~37 MHz (27 ns period), unrelated

    // ---------------- design under test ----------------
    pulse_sync dut (
        .clk_src  (clk_src),
        .rst_src_n  (rst_src_n),
        .clk_dst  (clk_dst),
        .rst_dst_n  (rst_dst_n),
        .pulse_in (pulse_in),
        .pulse_out(pulse_out)
    );

    // ---------------- monitor: count output pulses ----------------
    // Also check each output pulse is exactly 1 clk_dst cycle long.
    always @(posedge clk_dst) begin
        if (pulse_out) begin
            got++;
            if (prev_out) begin
                $display("ERROR @%0t: pulse_out high for 2 cycles in a row", $time);
                errors++;
            end
        end
        prev_out = pulse_out;
    end

    // ---------------- send one 1-cycle pulse ----------------
    task automatic send_pulse();
        @(posedge clk_src) pulse_in <= 1;
        @(posedge clk_src) pulse_in <= 0;
        sent++;
    endtask

    // ---------------- main test ----------------
    initial begin
        // reset
        repeat (5) @(posedge clk_dst);
        rst_src_n = 1;
        rst_dst_n = 1;
        repeat (3) @(posedge clk_dst);

        // check: no output pulse right after reset
        if (got != 0) begin
            $display("ERROR: %0d pulse(s) came out with no input", got);
            errors++;
        end

        // send pulses with random gaps (random gaps = random phase vs clk_dst)
        repeat (N_PULSES) begin
            send_pulse();
            repeat ($urandom_range(MIN_GAP, MAX_GAP)) @(posedge clk_src);
        end

        // let the last pulse arrive
        repeat (10) @(posedge clk_dst);

        // result
        if (got != sent) begin
            $display("ERROR: sent %0d pulses, received %0d", sent, got);
            errors++;
        end

        if (errors == 0) $display("PASS: sent %0d, received %0d", sent, got);
        else             $display("FAIL: %0d errors (sent %0d, received %0d)", errors, sent, got);
        $finish;
    end

    // safety net: stop if the test hangs
    initial begin
        #100us;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
