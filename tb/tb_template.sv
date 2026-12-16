// =============================================================================
// tb_template : copy this to tb/tb_<module>.sv for each new module
// Run: make sim TOP=tb_<module>
// =============================================================================
`timescale 1ns/1ps

module tb_template;

    logic clk_a = 0, clk_b = 0;
    logic rst_n;

    always #5.0  clk_a = ~clk_a;   // 100 MHz
    always #13.5 clk_b = ~clk_b;   // ~37 MHz (asynchronous to clk_a)

    // TODO: instantiate the DUT

    int errors = 0;

    initial begin
        $dumpfile("sim/tb_template.vcd");
        $dumpvars(0, tb_template);

        rst_n = 0;
        #100 rst_n = 1;

        // TODO: stimulus + checks (increment errors on mismatch)

        #1000;
        if (errors == 0) $display("PASS");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

endmodule
