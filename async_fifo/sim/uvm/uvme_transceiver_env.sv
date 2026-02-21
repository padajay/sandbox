class uvme_transceiver_env extends uvm_env;

    virtual uvma_data_if vif;

    uvma_clknrst_agent clknrst_agent;
    uvma_data_agent data_agent;

    //uvm_analysis_port#(uvma_clknrst_mon_item) clknrst_ap;
    uvm_analysis_port#(uvma_data_mon_item) data_ap;

    `uvm_component_utils(uvme_transceiver_env)

    extern function new(string name="uvme_transceiver_env", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual function void connect_phase(uvm_phase phase);

    extern virtual task run_phase(uvm_phase phase);

    extern virtual function void retrieve_vif();

endclass : uvme_transceiver_env



function uvme_transceiver_env::new(string name="uvme_transceiver_env", uvm_component parent=null);

    super.new(name, parent);

endfunction : new

function void uvme_transceiver_env::build_phase(uvm_phase phase);

    super.build_phase(phase);

    retrieve_vif();

    clknrst_agent = uvma_clknrst_agent::type_id::create("clknrst_agent", this);
    data_agent    = uvma_data_agent::type_id::create("data_agent", this);

    //clknrst_ap = new("clknrst_ap", this);
    data_ap    = new("data_ap", this);

endfunction : build_phase


function void uvme_transceiver_env::connect_phase(uvm_phase phase);

    super.connect_phase(phase);

    //clknrst_agent.ap.connect(clknrst_ap);
    data_agent.ap.connect(data_ap);

endfunction : connect_phase


task uvme_transceiver_env::run_phase(uvm_phase phase);

    super.run_phase(phase);

endtask : run_phase


function void uvme_transceiver_env::retrieve_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "vif", vif)) begin
        `uvm_fatal("VIF", $sformatf("Could not find vif handle of type %s in uvm_config_db", $typename(vif)))
    end
    else begin
        `uvm_info("VIF", $sformatf("Found vif handle of type %s in uvm_config_db", $typename(vif)), UVM_DEBUG)
    end
   
endfunction : retrieve_vif
