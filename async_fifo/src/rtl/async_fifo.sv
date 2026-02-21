module async_fifo #(
    parameter FIFO_SIZE  = 4,   // FIFO memory capacity is 2^(FIFO_SIZE)
    parameter DATA_WIDTH = 8
) (
    input  wire                     wclk,
    input  wire                     wrstn,
    input  logic                    wincr,
    input  logic [DATA_WIDTH-1:0]   wdata,

    input  wire                     rclk,
    input  wire                     rrstn,
    input  logic                    rincr,

    output logic                    wfull,

    output logic                    rempty,
    output logic [DATA_WIDTH-1:0]   rdata
);

    logic [FIFO_SIZE-1:0]   waddr;
    logic [FIFO_SIZE:0]     wptr, wsync_rptr;
    
    logic [FIFO_SIZE-1:0]   raddr;
    logic [FIFO_SIZE:0]     rptr, rsync_wptr;

    generate
        for (genvar i=0;i<FIFO_SIZE+1;i++) begin : wrptr_sync
            ff_sync #(
                .INIT_VAL(1'b0)
            ) i_wrptr_sync (
                // inputs
                .clk    (wclk),
                .rstn   (wrstn),
                .d      (rptr[i]),

                // output
                .d_sync (wsync_rptr[i])
            );
        end
    endgenerate

    generate
        for (genvar i=0;i<FIFO_SIZE+1;i++) begin : rwptr_sync
            ff_sync #(
                .INIT_VAL(1'b0)
            ) i_rwptr_sync (
                // inputs
                .clk    (rclk),
                .rstn   (rrstn),
                .d      (wptr[i]),

                // output
                .d_sync (rsync_wptr[i])
            );
        end
    endgenerate

    fifo_mem #(
        .ADDR_WIDTH(FIFO_SIZE),
        .DATA_WIDTH(DATA_WIDTH)
    ) i_fifo_mem (
        // inputs
        .wclk   (wclk),
        .wdata  (wdata),
        .wen    (wincr),
        .waddr  (waddr),

        .raddr  (raddr),

        //output
        .rdata  (rdata)
    );

    fifo_write #(
        .ADDR_WIDTH(FIFO_SIZE)
    ) i_fifo_write (
        //inputs
        .wclk   (wclk),
        .wrstn  (wrstn),
        .wincr  (wincr),
        .wrptr  (wsync_rptr),

        //outputs
        .wfull  (wfull),
        .waddr  (waddr),
        .wptr   (wptr)
    );

    fifo_read #(
        .ADDR_WIDTH(FIFO_SIZE)
    ) i_fifo_read (
        //inputs
        .rclk   (rclk),
        .rrstn  (rrstn),
        .rincr  (rincr),
        .rwptr  (rsync_wptr),

        //outputs
        .rempty (rempty),
        .raddr  (raddr),
        .rptr   (rptr)
    );

endmodule : async_fifo
