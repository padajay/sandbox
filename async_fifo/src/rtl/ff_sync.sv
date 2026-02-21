module ff_sync #(
    parameter INIT_VAL = 1'b0
) (
    input  wire  clk,
    input  wire  rstn,
    input  logic d,
    
    output logic d_sync
);

    logic dd;

    always_ff @(posedge clk) begin
        if (!rstn) begin
            dd      <= INIT_VAL;
            d_sync  <= INIT_VAL;
        end
        else begin
            dd      <= d;
            d_sync  <= dd;
        end
    end

endmodule : ff_sync
