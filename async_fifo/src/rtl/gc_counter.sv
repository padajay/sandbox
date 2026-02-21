module gc_counter #(
    parameter WIDTH = 5
) (
    input  wire                 clk,
    input  wire                 rstn,
    input  logic                en,

    output logic [WIDTH-1:0]    count
);
    logic [WIDTH-1:0] g, b, gnext, bnext;

    assign count = g;

    // convert gray code to binary
    generate
        for (genvar i=0;i<WIDTH-1;i++) begin : g2b_convert
            assign b[i] = ^(g >> i);
        end
    endgenerate

    assign b[WIDTH-1] = g[WIDTH-1];

    // increment binary counter
    assign bnext = b + 1;

    // convert binary to gray code
    generate
        for (genvar j=0;j<WIDTH-1;j++) begin : bnext2gnext_convert
            assign gnext[j] = bnext[j] ^ bnext[j+1];
        end
    endgenerate

    assign gnext[WIDTH-1] = bnext[WIDTH-1];
   
    always_ff @(posedge clk) begin
        if (!rstn)
            g <= 'b0;
        else if (en)
            g <= gnext;
    end


endmodule : gc_counter
