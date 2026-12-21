// =============================================================================
// tb_sync_2ff : self-checking testbench for sync_2ff
// -----------------------------------------------------------------------------
// Checks:
//   1. q_sync is 0 during reset
//   2. after d_async changes, q_sync follows in STAGES or STAGES+1 clk_dst edges
//   3. q_sync only ever changes right at a clk_dst rising edge
// Note: simulation cannot show real metastability (simulators use clean 0/1);
//       this testbench checks latency and behaviour.
// Run:  make sim TOP=tb_sync_2ff
// =============================================================================
`timescale 1ns/1ps

module tb_sync_2ff;

    localparam int STAGES   = 2;     // try 3 as well
    localparam int N_CHANGE = 200;   // number of random input changes

    logic clk_a = 0, clk_b = 0;      // clk_a = source, clk_b = destination
    logic rst_n;
    logic d_async;
    logic q_sync;

    always #5.0  clk_a = ~clk_a;     // 100 MHz
    always #13.5 clk_b = ~clk_b;     // ~37 MHz, asynchronous to clk_a

    sync_2ff #(.WIDTH(1), .STAGES(STAGES)) dut (
        .clk_dst (clk_b),
        .rst_n   (rst_n),
        .d_async (d_async),
        .q_sync  (q_sync)
    );

    int errors = 0;

    // ---- Check 3: q_sync may only change at a clk_b rising edge ----
    realtime last_b_edge;
    always @(posedge clk_b) last_b_edge = $realtime;

    always @(q_sync) begin
        if (rst_n && $realtime != last_b_edge) begin
            $display("ERROR @%0t: q_sync changed away from a clk_b edge", $realtime);
            errors++;
        end
    end

    // ---- Check 2: change d_async on a clk_a edge, count clk_b edges until q follows ----
    task automatic change_and_check(input logic val);
        int edges = 0;
        @(posedge clk_a);
        d_async <= val;
        while (q_sync !== val && edges <= STAGES + 2) begin
            @(posedge clk_b);
            #0.1;                    // let the flops update before looking
            edges++;
        end
        if (edges < STAGES || edges > STAGES + 1) begin
            $display("ERROR @%0t: latency %0d clk_b edges, expected %0d..%0d",
                     $realtime, edges, STAGES, STAGES + 1);
            errors++;
        end
    endtask

    initial begin
        $dumpfile("sim/tb_sync_2ff.vcd");
        $dumpvars(0, tb_sync_2ff);

        d_async = 0;
        rst_n   = 0;

        // ---- Check 1: output held at 0 in reset, even if the input is 1 ----
        repeat (3) @(posedge clk_b);
        d_async = 1;
        repeat (3) @(posedge clk_b);
        #0.1;
        if (q_sync !== 1'b0) begin
            $display("ERROR: q_sync = %b during reset, expected 0", q_sync);
            errors++;
        end
        d_async = 0;
        repeat (STAGES + 2) @(posedge clk_b);
        rst_n = 1;
        repeat (STAGES + 2) @(posedge clk_b);

        // ---- Random changes: toggle, then hold long enough to be seen ----
        for (int i = 0; i < N_CHANGE; i++) begin
            change_and_check(~d_async);
            repeat ($urandom_range(0, 7)) @(posedge clk_a);   // vary the phase vs clk_b
        end

        if (errors == 0) $display("PASS: %0d changes, latency within %0d..%0d clk_dst cycles",
                                  N_CHANGE, STAGES, STAGES + 1);
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin
        #1_000_000;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
