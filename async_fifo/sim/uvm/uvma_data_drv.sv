class uvma_data_drv extends uvm_driver #(
    .REQ(uvma_data_seq_item),
    .RSP(uvma_data_seq_item)
);

    virtual uvma_data_if vif;

    `uvm_component_utils(uvma_data_drv)

    extern function new(string name="uvma_data_drv", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual task run_phase(uvm_phase phase);

    extern task drv_req(uvma_data_seq_item req);

    extern virtual function void retrieve_vif();

endclass : uvma_data_drv


function uvma_data_drv::new(string name="uvma_data_drv", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvma_data_drv::build_phase(uvm_phase phase);

    super.build_phase(phase);

    retrieve_vif();

endfunction : build_phase


task uvma_data_drv::run_phase(uvm_phase phase);

    uvma_data_seq_item req;

    super.run_phase(phase);

    forever begin
        seq_item_port.get_next_item(req);
        drv_req(req);
        seq_item_port.item_done();
    end

endtask : run_phase


task uvma_data_drv::drv_req(uvma_data_seq_item req);

    case (req.action)
        UVMA_DATA_SEQ_ITEM_ACTION_READ: begin
            vif.send_transaction();
        end

        UVMA_DATA_SEQ_ITEM_ACTION_WRITE: begin
            vif.data = req.data;
            vif.send_transaction();
        end

        UVMA_DATA_SEQ_ITEM_ACTION_IDLE:
            @(posedge vif.clk);
    endcase

endtask : drv_req


function void uvma_data_drv::retrieve_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "vif", vif)) begin
        `uvm_fatal("VIF", $sformatf("Could not find vif handle of type %s in uvm_config_db", $typename(vif)))
    end
    else begin
        `uvm_info("VIF", $sformatf("Found vif handle of type %s in uvm_config_db", $typename(vif)), UVM_DEBUG)
    end
   
endfunction : retrieve_vif
