//`default_nettype none
//`include "uvm_macros.svh"

module uvm_top_tb;

    import uvm_async_fifo_pkg::*;
    import uvm_pkg::*;

    uvma_data_if rif();
    uvma_data_if wif();

    async_fifo #(
        .FIFO_SIZE(4),
        .DATA_WIDTH(8)
    ) async_fifo_dut (
        .wclk(wif.clk),
        .wrstn(wif.rstn),
        .wincr(wif.incr),
        .wdata(wif.data),

        .rclk(rif.clk),
        .rrstn(rif.rstn),
        .rincr(rif.incr),

        .wfull(wif.flag),

        .rempty(rif.flag),
        .rdata(rif.data)
    );

    initial begin
        uvm_config_db#(virtual uvma_data_if)::set(null, "uvm_test_top", "rif", rif);
        uvm_config_db#(virtual uvma_data_if)::set(null, "uvm_test_top", "wif", wif);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top", "rclk_period", uvma_clknrst_default_clk_period*3);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top", "wclk_period", uvma_clknrst_default_clk_period);
        run_test("uvm_test_top");
        $finish;
    end

endmodule
