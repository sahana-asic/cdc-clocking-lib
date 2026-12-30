`timescale 1ns/1ps
// =============================================================================
// handshake_sync : passes a multi-bit value from clk_src to clk_dst
// -----------------------------------------------------------------------------
// Method: 4-phase req/ack handshake.
//   The data is NOT synchronized. It is held steady in src_hold while req is
//   high; only the 1-bit req and ack signals go through sync_2ff.
//
//   1. src: load src_hold, req = 1          (data now frozen)
//   2. dst: sees req rise -> capture data, pulse dst_valid, ack = 1
//   3. src: sees ack = 1  -> req = 0         (data may change again)
//   4. dst: sees req = 0  -> ack = 0
//      src: sees ack = 0  -> back to IDLE, src_ready = 1
//
// Slow (4 synchronizer delays per word) but safe for any clock ratio.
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

    // =========================================================================
    // SOURCE DOMAIN (clk_src)
    // =========================================================================
    typedef enum logic [1:0] {
        IDLE,           // req = 0, ready for a new word
        WAIT_ACK,       // req = 1, data held, waiting for ack to rise
        WAIT_ACK_LOW    // req = 0, waiting for ack to fall
    } state_t;

    state_t           state;
    logic             req;        // goes to the destination (from a flop)
    logic [WIDTH-1:0] src_hold;   // data register: stays steady while req = 1
    logic             ack_sync;   // ack, synchronized into clk_src
    logic             ack;        // from the destination (declared here because it is used below)

    always_ff @(posedge clk_src or negedge rst_src_n) begin
        if (!rst_src_n) begin
            state    <= IDLE;
            req      <= 1'b0;
            src_hold <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (src_valid) begin
                        src_hold <= src_data;     // freeze the data ...
                        req      <= 1'b1;         // ... and raise req on the same edge
                        state    <= WAIT_ACK;
                    end
                end
                WAIT_ACK: begin
                    if (ack_sync) begin           // destination has the data
                        req   <= 1'b0;
                        state <= WAIT_ACK_LOW;
                    end
                end
                WAIT_ACK_LOW: begin
                    if (!ack_sync)                // handshake complete
                        state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

    assign src_ready = (state == IDLE);

    // ack: clk_dst -> clk_src
    sync_2ff #(.WIDTH(1), .STAGES(2)) u_sync_ack (
        .clk_dst (clk_src),
        .rst_n   (rst_src_n),
        .d_async (ack),
        .q_sync  (ack_sync)
    );

    // =========================================================================
    // DESTINATION DOMAIN (clk_dst)
    // =========================================================================
    logic req_sync;     // req, synchronized into clk_dst
    logic req_delayed;  // req_sync one cycle ago
    logic req_rise;     // 1 for one cycle when req_sync goes 0 -> 1

    // req: clk_src -> clk_dst
    sync_2ff #(.WIDTH(1), .STAGES(2)) u_sync_req (
        .clk_dst (clk_dst),
        .rst_n   (rst_dst_n),
        .d_async (req),
        .q_sync  (req_sync)
    );

    assign req_rise = req_sync & ~req_delayed;

    always_ff @(posedge clk_dst or negedge rst_dst_n) begin
        if (!rst_dst_n) begin
            req_delayed <= 1'b0;
            ack         <= 1'b0;
            dst_valid   <= 1'b0;
            dst_data    <= '0;
        end else begin
            req_delayed <= req_sync;
            ack         <= req_sync;      // ack follows req (up, then down)
            dst_valid   <= req_rise;      // 1-cycle pulse
            if (req_rise)
                dst_data <= src_hold;     // safe: src_hold has been steady for >= 2 clk_dst cycles
        end
    end

endmodule
