module fifo_write #(
    parameter ADDR_WIDTH = 4
) (
    input  wire                     wclk,
    input  wire                     wrstn,
    input  logic                    wincr,
    input  logic [ADDR_WIDTH:0]     wrptr,  // read pointer synchronized in the write clock domain

    output logic                    wfull,
    output logic [ADDR_WIDTH-1:0]   waddr,
    output logic [ADDR_WIDTH:0]     wptr    // gray code write pointer
);
    gc_counter #(
        .WIDTH(ADDR_WIDTH+1)
    ) write_pointer (
        //inputs
        .clk(wclk),
        .rstn(wrstn),
        .en(wincr & !wfull),

        //output
        .count(wptr)
    );

    assign waddr = { wptr[ADDR_WIDTH] ^ wptr[ADDR_WIDTH-1], wptr[ADDR_WIDTH-2:0] };
    assign wfull = ((wptr[ADDR_WIDTH] != wrptr[ADDR_WIDTH]) &&
                    (waddr == { wrptr[ADDR_WIDTH] ^ wrptr[ADDR_WIDTH-1], wrptr[ADDR_WIDTH-2:0] }));

endmodule : fifo_write
