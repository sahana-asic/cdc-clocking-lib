`timescale 1ns/1ps
// =============================================================================
// tb_fifo_mem : self-checking testbench for fifo_mem
// -----------------------------------------------------------------------------
// Test 1: write every address with a known pattern, read all back.
// Test 2: a write with we = 0 must NOT change memory.
// Test 3: random writes/reads checked against a reference model (an array).
// Write clock 100 MHz, read clock about 37 MHz (unrelated clocks).
// =============================================================================
module tb_fifo_mem;

    localparam int DATA_WIDTH = 8;
    localparam int ADDR_WIDTH = 4;
    localparam int DEPTH      = 2**ADDR_WIDTH;
    localparam real T_W = 5.0;    // half period -> 100 MHz
    localparam real T_R = 13.5;   // half period -> ~37 MHz

    logic                  clk_w = 0, clk_r = 0;
    logic                  we    = 0;
    logic [ADDR_WIDTH-1:0] waddr = '0;
    logic [DATA_WIDTH-1:0] wdata = '0;
    logic [ADDR_WIDTH-1:0] raddr = '0;
    logic [DATA_WIDTH-1:0] rdata;

    logic [DATA_WIDTH-1:0] model [DEPTH];   // what memory SHOULD contain
    int errors = 0;
    int checks = 0;

    always #T_W clk_w = ~clk_w;
    always #T_R clk_r = ~clk_r;

    fifo_mem #(.DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) dut (.*);

    // Write one word: drive on the clock edge, DUT captures on the next edge.
    task automatic write_word(input logic [ADDR_WIDTH-1:0] a,
                              input logic [DATA_WIDTH-1:0] d);
        @(posedge clk_w);
        we    <= 1'b1;
        waddr <= a;
        wdata <= d;
        @(posedge clk_w);
        we    <= 1'b0;
        model[a] = d;
    endtask

    // Read one word on the read clock and compare with the model.
    task automatic check_read(input logic [ADDR_WIDTH-1:0] a);
        @(posedge clk_r);
        raddr <= a;
        #1;   // combinational read: give rdata time to settle
        checks++;
        if (rdata !== model[a]) begin
            errors++;
            $display("ERROR t=%0t addr=%0d expected=%h got=%h",
                     $time, a, model[a], rdata);
        end
    endtask

    initial begin
        // ---- Test 1: fill every address, read all back --------------------
        for (int i = 0; i < DEPTH; i++)
            write_word(i, 8'hA0 + i);
        for (int i = 0; i < DEPTH; i++)
            check_read(i);
        $display("Test 1 done (fill + read back)");

        // ---- Test 2: we = 0 must not write --------------------------------
        @(posedge clk_w);
        we    <= 1'b0;
        waddr <= 4'd5;
        wdata <= 8'hFF;
        repeat (3) @(posedge clk_w);
        check_read(5);      // must still be A5
        $display("Test 2 done (we = 0 ignored)");

        // ---- Test 3: random writes and reads ------------------------------
        repeat (200) begin
            write_word($urandom_range(0, DEPTH-1), $urandom);
            check_read($urandom_range(0, DEPTH-1));
        end
        $display("Test 3 done (random)");

        // ---- Result -------------------------------------------------------
        if (errors == 0)
            $display("PASS: %0d reads checked, 0 errors", checks);
        else
            $display("FAIL: %0d errors out of %0d reads", errors, checks);
        $finish;
    end

    initial begin
        #100us;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
