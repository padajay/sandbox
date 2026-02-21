class uvm_test_top extends uvm_test;

    virtual uvma_data_if rif, wif;

    int unsigned rclk_period, wclk_period;

    uvme_async_fifo_env environment;

    `uvm_component_utils(uvm_test_top);

    extern function new(string name="uvm_test_top", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);
    
    extern virtual task run_phase(uvm_phase phase);

    extern virtual function void get_and_set_vif();

    extern virtual function void get_and_set_clk_period();

endclass : uvm_test_top


function uvm_test_top::new(string name="uvm_test_top", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvm_test_top::build_phase(uvm_phase phase);

    super.build_phase(phase);

    get_and_set_vif();
    get_and_set_clk_period();

    environment = uvme_async_fifo_env::type_id::create("environment", this);

endfunction : build_phase


task uvm_test_top::run_phase(uvm_phase phase);

    uvma_clknrst_start_clk_seq      start_wclk_seq, start_rclk_seq;
    uvma_clknrst_stop_clk_seq       stop_wclk_seq, stop_rclk_seq;
    uvma_clknrst_assert_reset_seq   assert_wreset_seq, assert_rreset_seq;
    uvma_data_read_seq              read_seq;
    uvma_data_write_seq             write_seq;

    phase.raise_objection(this);

    fork
        begin   // write domain startup
            start_wclk_seq    = uvma_clknrst_start_clk_seq::type_id::create("start_wclk_seq");
            assert_wreset_seq = uvma_clknrst_assert_reset_seq::type_id::create("assert_wreset_seq");

            start_wclk_seq.start(environment.write_env.clknrst_agent.sequencer);
            assert_wreset_seq.start(environment.write_env.clknrst_agent.sequencer);
        end

        begin   // read domain startup
            start_rclk_seq    = uvma_clknrst_start_clk_seq::type_id::create("start_rclk_seq");
            assert_rreset_seq = uvma_clknrst_assert_reset_seq::type_id::create("assert_rreset_seq");

            start_rclk_seq.start(environment.read_env.clknrst_agent.sequencer);
            assert_rreset_seq.start(environment.read_env.clknrst_agent.sequencer);
        end
    join

    fork
        begin   // send reads
            forever begin
                read_seq  = uvma_data_read_seq::type_id::create("read_seq");
                read_seq.randomize();
                read_seq.start(environment.read_env.data_agent.sequencer);
            end
        end

        begin   // send writes
            for (int n=0;n<100;n++) begin
                write_seq = uvma_data_write_seq::type_id::create("write_seq");
                write_seq.randomize();
                write_seq.start(environment.write_env.data_agent.sequencer);
            end
        end
    join_any

    // for read domain synchronized wptr in worst case scenario
    repeat(2) @(posedge rif.clk);

    // wait for FIFO to empty
    while (!rif.flag)
        @(posedge rif.clk);

    disable fork;

    stop_wclk_seq = uvma_clknrst_stop_clk_seq::type_id::create("stop_wclk_seq");
    stop_rclk_seq = uvma_clknrst_stop_clk_seq::type_id::create("stop_rclk_seq");

    stop_rclk_seq.start(environment.read_env.clknrst_agent.sequencer);
    stop_wclk_seq.start(environment.write_env.clknrst_agent.sequencer);

    phase.drop_objection(this);    

endtask : run_phase


function void uvm_test_top::get_and_set_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "rif", rif)) begin
        `uvm_fatal("RIF", $sformatf("Could not find rif handle of type %s in uvm_config_db", $typename(rif)))
    end
    else begin
        `uvm_info("RIF", $sformatf("Found rif handle of type %s in uvm_config_db", $typename(rif)), UVM_DEBUG)
    end
    uvm_config_db#(virtual uvma_data_if)::set(this, "environment", "rif", rif);

    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "wif", wif)) begin
        `uvm_fatal("WIF", $sformatf("Could not find wif handle of type %s in uvm_config_db", $typename(wif)))
    end
    else begin
        `uvm_info("WIF", $sformatf("Found wif handle of type %s in uvm_config_db", $typename(wif)), UVM_DEBUG)
    end
    uvm_config_db#(virtual uvma_data_if)::set(this, "environment", "wif", wif);
   
endfunction : get_and_set_vif


function void uvm_test_top::get_and_set_clk_period();
   
    if (!uvm_config_db#(int unsigned)::get(this, "", "rclk_period", rclk_period)) begin
        `uvm_fatal("RCLK", $sformatf("Could not find rclk_period handle of type %s in uvm_config_db", $typename(rclk_period)))
    end
    else begin
        `uvm_info("RCLK", $sformatf("Found rclk_period handle of type %s in uvm_config_db", $typename(rclk_period)), UVM_DEBUG)
    end
    uvm_config_db#(int unsigned)::set(this, "environment", "rclk_period", rclk_period);

    if (!uvm_config_db#(int unsigned)::get(this, "", "wclk_period", wclk_period)) begin
        `uvm_fatal("WCLK", $sformatf("Could not find wclk_period handle of type %s in uvm_config_db", $typename(wclk_period)))
    end
    else begin
        `uvm_info("WCLK", $sformatf("Found wclk_period handle of type %s in uvm_config_db", $typename(wclk_period)), UVM_DEBUG)
    end
    uvm_config_db#(int unsigned)::set(this, "environment", "wclk_period", wclk_period);

endfunction : get_and_set_clk_period
