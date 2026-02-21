class uvma_clknrst_agent extends uvm_agent;

    virtual uvma_data_if vif;

    uvma_clknrst_drv driver;
    //uvma_clknrst_mon monitor;
    uvma_clknrst_sqr sequencer;

    //uvm_analysis_port#(uvma_clknrst_mon_item) ap;

    `uvm_component_utils(uvma_clknrst_agent)

    extern function new(string name="uvma_clknrst_agent", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual function void connect_phase(uvm_phase phase);

    extern virtual function void retrieve_vif();

endclass : uvma_clknrst_agent


function uvma_clknrst_agent::new(string name="uvma_clknrst_agent", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvma_clknrst_agent::build_phase(uvm_phase phase);

    super.build_phase(phase);

    retrieve_vif();

    driver    = uvma_clknrst_drv::type_id::create("driver", this);
    //monitor   = uvma_clknrst_mon::type_id::create("monitor", this);
    sequencer = uvma_clknrst_sqr::type_id::create("sequencer", this);

    //ap = new("ap", this);

endfunction : build_phase


function void uvma_clknrst_agent::connect_phase(uvm_phase phase);

    driver.seq_item_port.connect(sequencer.seq_item_export);
    //monitor.ap.connect(ap);

endfunction : connect_phase


function void uvma_clknrst_agent::retrieve_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "vif", vif)) begin
        `uvm_fatal("VIF", $sformatf("Could not find vif handle of type %s in uvm_config_db", $typename(vif)))
    end
    else begin
        `uvm_info("VIF", $sformatf("Found vif handle of type %s in uvm_config_db", $typename(vif)), UVM_DEBUG)
    end
   
endfunction : retrieve_vif
