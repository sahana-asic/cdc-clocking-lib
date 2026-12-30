`timescale 1ns/1ps
// =============================================================================
// tb_handshake_sync : self-checking testbench for handshake_sync
// -----------------------------------------------------------------------------
// Sends N_WORDS random values from clk_src to clk_dst. Scoreboard queue: push
// on every accepted word, pop and compare on every dst_valid. src_data is
// scrambled after each accepted word to prove the design uses its held copy.
// Swap T_SRC and T_DST to test a slow source and a fast destination.
// Run:  make sim TOP=tb_handshake_sync
// =============================================================================
module tb_handshake_sync;

    // ---------------- settings ----------------
    localparam int    WIDTH   = 8;
    localparam int    N_WORDS = 100;
    localparam real   T_SRC   = 5.0;    // half period: 10 ns -> 100 MHz
    localparam real   T_DST   = 13.5;   // half period: 27 ns -> ~37 MHz

    // ---------------- signals ----------------
    logic             clk_src   = 0;
    logic             clk_dst   = 0;
    logic             rst_src_n = 0;
    logic             rst_dst_n = 0;
    logic             src_valid = 0;
    logic [WIDTH-1:0] src_data  = '0;
    logic             src_ready;
    logic             dst_valid;
    logic [WIDTH-1:0] dst_data;

    logic [WIDTH-1:0] expected_q [$];   // scoreboard queue
    int sent = 0, got = 0, errors = 0;

    // ---------------- clocks ----------------
    always #(T_SRC) clk_src = ~clk_src;
    always #(T_DST) clk_dst = ~clk_dst;

    // ---------------- DUT ----------------
    handshake_sync #(.WIDTH(WIDTH)) dut (.*);

    // ---------------- send one word ----------------
    task automatic send_word(input logic [WIDTH-1:0] value);
        src_valid <= 1'b1;
        src_data  <= value;
        do @(posedge clk_src); while (!src_ready);   // accepted at this edge
        expected_q.push_back(value);
        sent++;
        src_valid <= 1'b0;
        src_data  <= $urandom;                       // scramble: must not matter
    endtask

    // ---------------- monitor + scoreboard ----------------
    always @(posedge clk_dst) begin
        if (dst_valid) begin
            got++;
            if (expected_q.size() == 0) begin
                $display("ERROR @%0t: dst_valid with nothing sent (data %h)", $time, dst_data);
                errors++;
            end else begin
                logic [WIDTH-1:0] exp;
                exp = expected_q.pop_front();
                if (dst_data !== exp) begin
                    $display("ERROR @%0t: got %h, expected %h", $time, dst_data, exp);
                    errors++;
                end
            end
        end
    end

    // ---------------- main test ----------------
    initial begin
        repeat (5) @(posedge clk_dst);
        rst_src_n = 1;
        rst_dst_n = 1;
        repeat (3) @(posedge clk_src);

        if (src_ready !== 1'b1) begin
            $display("ERROR: src_ready should be 1 after reset");
            errors++;
        end

        for (int i = 0; i < N_WORDS; i++) begin
            send_word($urandom);
            repeat ($urandom_range(0, 5)) @(posedge clk_src);   // random idle time
        end

        // let the last word arrive
        repeat (20) @(posedge clk_dst);

        if (got != sent || expected_q.size() != 0) begin
            $display("ERROR: sent %0d, received %0d, %0d still missing", sent, got, expected_q.size());
            errors++;
        end

        if (errors == 0) $display("PASS: %0d words sent and received correctly, in order", sent);
        else             $display("FAIL: %0d errors (sent %0d, received %0d)", errors, sent, got);
        $finish;
    end

    initial begin
        #500us;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
