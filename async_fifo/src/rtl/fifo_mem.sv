module fifo_mem #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 8
) (
    input  wire                 wclk,
    input  logic                wen,
    input  logic [ADDR_WIDTH-1:0] waddr,
    input  logic [DATA_WIDTH-1:0] wdata,

    input  logic [ADDR_WIDTH-1:0] raddr,

    output logic [DATA_WIDTH-1:0] rdata
);

    reg [DATA_WIDTH-1:0] [0:(1<<ADDR_WIDTH)-1] mem;

    assign rdata = mem[raddr];

    always_ff @(posedge wclk) begin
        if (wen)
            mem[waddr] <= wdata;
    end

endmodule: fifo_mem
