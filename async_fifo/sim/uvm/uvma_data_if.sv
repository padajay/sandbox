`include "uvm_macros.svh"

interface uvma_data_if #(parameter DATA_WIDTH = 8) ();

    import uvm_pkg::*;

    // Control fields
    realtime  clk_period    ;
    bit       clk_active = 0;

    logic clk;
    logic rstn;
    logic incr, flag;   // flag used for either empty or full
    logic [DATA_WIDTH-1:0] data;

    // CLocking block for monitoring signals
    clocking monitor @(posedge clk);
        default input #1step;
        input incr, flag, data;
    endclocking

    /**
     * Clock generation loop
     */
    initial begin
        wait (clk_active);
        forever begin
            #(clk_period);
            if (clk_active) begin
                case (clk)
                    '0: clk = 1; // 0 -> 1
                    '1: clk = 0; // 1 -> 0
                    'X: clk = 0; // X -> 0
                endcase
            end
        end
    end
   
    always @* begin
        if (clk_active && clk_period == 0.0) 
            `uvm_fatal("DATA_IF", $sformatf("%m: Clock is active with 0 period"))
    end

    /**
     * Sets clk_period
     */
    function void set_period(realtime new_clk_period);
        `uvm_info("DATA_IF", $sformatf("Changing clock period to %0t", new_clk_period), UVM_LOW)
        clk_period = new_clk_period;
    endfunction : set_period

    /**
     * Sets clk_active to 1
     */
    function void start_clk();
        `uvm_info("DATA_IF", "Starting clock generation", UVM_HIGH)
        if (clk_period) clk_active = 1;
    endfunction : start_clk

    /**
     * Sets clk_active to 0
     */
    function void stop_clk();
        `uvm_info("DATA_IF", "Stopping clock generation", UVM_HIGH)
        clk_active = 0;
    endfunction : stop_clk

    task send_transaction();
        while (flag | !rstn) begin
            incr = 0;
            @(posedge clk);
        end
        incr = 1;
        @(posedge clk);
        incr = 0;
        @(posedge clk);
    endtask : send_transaction

endinterface : uvma_data_if
