module fifo_read #(
    parameter ADDR_WIDTH = 4
) (
    input  wire                     rclk,
    input  wire                     rrstn,
    input  logic                    rincr,
    input  logic [ADDR_WIDTH:0]     rwptr,  // write pointer synchronized in the read clock domain

    output logic                    rempty,
    output logic [ADDR_WIDTH-1:0]   raddr,
    output logic [ADDR_WIDTH:0]     rptr    // gray code read pointer
);
    gc_counter #(
        .WIDTH(ADDR_WIDTH+1)
    ) read_pointer (
        //inputs
        .clk(rclk),
        .rstn(rrstn),
        .en(rincr & !rempty),

        //output
        .count(rptr)
    );

    assign raddr  = { rptr[ADDR_WIDTH] ^ rptr[ADDR_WIDTH-1], rptr[ADDR_WIDTH-2:0] };
    assign rempty = (rptr == rwptr);

endmodule : fifo_read
