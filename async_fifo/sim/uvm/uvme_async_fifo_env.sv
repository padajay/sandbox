class uvme_async_fifo_env extends uvm_env;

    virtual uvma_data_if rif, wif;

    int unsigned rclk_period, wclk_period;

    uvme_transceiver_env      write_env, read_env ;
    uvme_async_fifo_sb        scoreboard          ;
    uvme_async_fifo_cov_model cov_model           ;

    `uvm_component_utils(uvme_async_fifo_env)

    extern function new(string name="uvme_async_fifo_env", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual function void connect_phase(uvm_phase phase);

    extern virtual task run_phase(uvm_phase phase);

    extern virtual function void get_and_set_vif();

    extern virtual function void get_and_set_clk_period();

endclass : uvme_async_fifo_env



function uvme_async_fifo_env::new(string name="uvme_async_fifo_env", uvm_component parent=null);

    super.new(name, parent);

endfunction : new

function void uvme_async_fifo_env::build_phase(uvm_phase phase);

    super.build_phase(phase);

    get_and_set_vif();
    get_and_set_clk_period();

    write_env  = uvme_transceiver_env::type_id::create("write_env", this);
    read_env   = uvme_transceiver_env::type_id::create("read_env", this);
    scoreboard = uvme_async_fifo_sb::type_id::create("scoreboard", this);
    cov_model  = uvme_async_fifo_cov_model::type_id::create("cov_model", this);

endfunction : build_phase


function void uvme_async_fifo_env::connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    // connect scoreboard analysis exports
    write_env.data_ap.connect(scoreboard.write_data_fifo.analysis_export);
    read_env.data_ap.connect(scoreboard.read_data_fifo.analysis_export);
    
    // connect coverage model analysis exports
    write_env.data_ap.connect(cov_model.wr_analysis_imp);
    read_env.data_ap.connect(cov_model.rd_analysis_imp);

endfunction : connect_phase


task uvme_async_fifo_env::run_phase(uvm_phase phase);

    super.run_phase(phase);

endtask : run_phase


function void uvme_async_fifo_env::get_and_set_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "rif", rif)) begin
        `uvm_fatal("RIF", $sformatf("Could not find rif handle of type %s in uvm_config_db", $typename(rif)))
    end
    else begin
        `uvm_info("RIF", $sformatf("Found rif handle of type %s in uvm_config_db", $typename(rif)), UVM_DEBUG)
    end
    uvm_config_db#(virtual uvma_data_if)::set(this, "read_env*", "vif", rif);

    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "wif", wif)) begin
        `uvm_fatal("WIF", $sformatf("Could not find wif handle of type %s in uvm_config_db", $typename(wif)))
    end
    else begin
        `uvm_info("WIF", $sformatf("Found wif handle of type %s in uvm_config_db", $typename(wif)), UVM_DEBUG)
    end
    uvm_config_db#(virtual uvma_data_if)::set(this, "write_env*", "vif", wif);
   
endfunction : get_and_set_vif


function void uvme_async_fifo_env::get_and_set_clk_period();
   
    if (!uvm_config_db#(int unsigned)::get(this, "", "rclk_period", rclk_period)) begin
        `uvm_fatal("RCLK", $sformatf("Could not find rclk_period handle of type %s in uvm_config_db", $typename(rclk_period)))
    end
    else begin
        `uvm_info("RCLK", $sformatf("Found rclk_period handle of type %s in uvm_config_db", $typename(rclk_period)), UVM_DEBUG)
    end
    uvm_config_db#(int unsigned)::set(this, "read_env*", "clk_period", rclk_period);

    if (!uvm_config_db#(int unsigned)::get(this, "", "wclk_period", wclk_period)) begin
        `uvm_fatal("WCLK", $sformatf("Could not find wclk_period handle of type %s in uvm_config_db", $typename(wclk_period)))
    end
    else begin
        `uvm_info("WCLK", $sformatf("Found wclk_period handle of type %s in uvm_config_db", $typename(wclk_period)), UVM_DEBUG)
    end
    uvm_config_db#(int unsigned)::set(this, "write_env*", "clk_period", wclk_period);

endfunction : get_and_set_clk_period
