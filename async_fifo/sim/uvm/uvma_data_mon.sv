class uvma_data_mon extends uvm_monitor;

    virtual uvma_data_if vif;

    uvm_analysis_port#(uvma_data_mon_item) ap;

    `uvm_component_utils(uvma_data_mon);

    extern function new(string name="uvma_data_mon", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);
    
    extern virtual task run_phase(uvm_phase phase);

    extern virtual function void retrieve_vif();

endclass : uvma_data_mon


function uvma_data_mon::new(string name="uvma_data_mon", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvma_data_mon::build_phase(uvm_phase phase);

    super.build_phase(phase);

    retrieve_vif();

    ap = new("ap", this);

endfunction : build_phase


task uvma_data_mon::run_phase(uvm_phase phase);

    uvma_data_mon_item data_mon_item;

    super.run_phase(phase);

    forever begin
        data_mon_item = uvma_data_mon_item::type_id::create("data_mon_item");
        @(posedge vif.clk);
        data_mon_item.data = vif.monitor.data;
        data_mon_item.incr = vif.monitor.incr;
        data_mon_item.flag = vif.monitor.flag;
        ap.write(data_mon_item);
    end

endtask : run_phase


function void uvma_data_mon::retrieve_vif();

    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "vif", vif)) begin
        `uvm_fatal("VIF", $sformatf("Could not find vif handle of type %s in uvm_config_db", $typename(vif)))
    end
    else begin
        `uvm_info("VIF", $sformatf("Found vif handle of type %s in uvm_config_db", $typename(vif)), UVM_DEBUG)
    end
   
endfunction : retrieve_vif
