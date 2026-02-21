class uvme_async_fifo_sb extends uvm_scoreboard;

    uvm_tlm_analysis_fifo#(uvma_data_mon_item) write_data_fifo;
    uvm_tlm_analysis_fifo#(uvma_data_mon_item) read_data_fifo;

    logic [DATA_WIDTH-1:0] queue[$];

    int unsigned match_count, error_count;

    `uvm_component_utils(uvme_async_fifo_sb);

    extern function new(string name="uvme_async_fifo_sb", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern task run_phase(uvm_phase phase);

    extern virtual function void report_phase(uvm_phase phase);

endclass : uvme_async_fifo_sb


function uvme_async_fifo_sb::new(string name="uvme_async_fifo_sb", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvme_async_fifo_sb::build_phase(uvm_phase phase);

    super.build_phase(phase);

    write_data_fifo = new("write_data_fifo", this);
    read_data_fifo  = new("read_data_fifo", this);

    match_count = 0;
    error_count = 0;

endfunction : build_phase


task uvme_async_fifo_sb::run_phase(uvm_phase phase);

    uvma_data_mon_item write_mon_item;
    uvma_data_mon_item read_mon_item;

    logic [DATA_WIDTH-1:0] exp_data;

    super.run_phase(phase);

    fork
        begin // store writes into internal queue
            forever begin
                write_data_fifo.get(write_mon_item);
                if (write_mon_item.incr && !write_mon_item.flag) begin
                    queue.push_back(write_mon_item.data);
                    phase.raise_objection(this);    // write data stored for pending read
                end
            end
        end

        begin // process read data and compare to write data from internal queue
            forever begin
                read_data_fifo.get(read_mon_item);
                if(read_mon_item.incr && !read_mon_item.flag) begin
                    if (queue.size() > 0) begin
                        exp_data = queue.pop_front();
                        if (exp_data != read_mon_item.data) begin
                            `uvm_error("SCB_MISMATCH", $sformatf("Expected: %x, Actual: %x", exp_data, read_mon_item.data))
                            error_count++;
                        end else begin
                            match_count++;
                        end
                        phase.drop_objection(this); // read complete
                    end else begin
                        `uvm_fatal("SCB_EMPTY_ERR", $sformatf("Internal queue was empty for read"))
                        error_count++;
                    end
                end
            end
        end
    join_none

endtask : run_phase


function void uvme_async_fifo_sb::report_phase(uvm_phase phase);

    super.report_phase(phase);
  
    // check for pending data in queue
    if (queue.size() != 0) begin
        `uvm_error("SCB_DRAIN_ERR", $sformatf("Test ended with %0d items in queue", queue.size()))
    end else begin
        `uvm_info("SCB_SUCCESS", "FIFO empty, all data processed", UVM_LOW)
    end

    // results summary
    `uvm_info("SCB_SUMMARY", $sformatf("Total Matches: %0d | Total Errors: %0d", match_count, error_count), UVM_LOW)

endfunction : report_phase
