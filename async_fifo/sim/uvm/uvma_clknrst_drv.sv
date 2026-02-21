class uvma_clknrst_drv extends uvm_driver #(
    .REQ(uvma_clknrst_seq_item),
    .RSP(uvma_clknrst_seq_item)
);

    virtual uvma_data_if vif;

    `uvm_component_utils(uvma_clknrst_drv)

    extern function new(string name="uvma_clknrst_drv", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual task run_phase(uvm_phase phase);

    extern task drv_req(uvma_clknrst_seq_item req);

    extern virtual function void retrieve_vif();

endclass : uvma_clknrst_drv


function uvma_clknrst_drv::new(string name="uvma_clknrst_drv", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvma_clknrst_drv::build_phase(uvm_phase phase);

    super.build_phase(phase);

    retrieve_vif();

endfunction : build_phase


task uvma_clknrst_drv::run_phase(uvm_phase phase);

    super.run_phase(phase);
    
    vif.rstn = '1;  // initial reset value hardcoded to 1

    forever begin
        seq_item_port.get_next_item(req);
        drv_req(req);
        seq_item_port.item_done();
    end

endtask : run_phase


task uvma_clknrst_drv::drv_req(uvma_clknrst_seq_item req);
    case (req.action)
        UVMA_CLKNRST_SEQ_ITEM_ACTION_START_CLK: begin
            if (vif.clk_active) begin
                `uvm_warning("CLKNRST", {"Attempting to start clock generation while it is already active. Ignoring req:\n", req.sprint()})
            end
            else begin
                if (req.clk_period != 0) begin
                    vif.set_period(req.clk_period * 1ps);
                end
                case (req.init_val)
                    UVMA_CLKNRST_SEQ_ITEM_INIT_VAL_0: vif.clk = '0;
                    UVMA_CLKNRST_SEQ_ITEM_INIT_VAL_1: vif.clk = '1;
                    UVMA_CLKNRST_SEQ_ITEM_INIT_VAL_X: vif.clk = 'X;
                endcase
                vif.start_clk();
            end
        end
      
        UVMA_CLKNRST_SEQ_ITEM_ACTION_STOP_CLK: begin
            if (!vif.clk_active) begin
                `uvm_warning("CLKNRST", {"Attempting to stop clock generation while it is already inactive. Ignoring req:\n", req.sprint()})
            end
            else begin
                wait (vif.clk == 1'b0);
                vif.stop_clk();
            end
        end

        UVMA_CLKNRST_SEQ_ITEM_ACTION_RESTART_CLK: begin
            if (vif.clk_active) begin
                `uvm_warning("CLKNRST", {"Attempting to restart clock generation while it is already active. Ignoring req:\n", req.sprint()})
            end
            else begin
                vif.start_clk();
            end
        end

        UVMA_CLKNRST_SEQ_ITEM_ACTION_ASSERT_RESET: begin
            `uvm_info("CLKNRST", $sformatf("Asserting reset for %0t", (req.rst_deassert_period * 1ps)), UVM_MEDIUM)
            vif.rstn = '0;
            #(req.rst_deassert_period * 1ps);
            `uvm_info("CLKNRST", "De-asserting reset", UVM_MEDIUM)
            vif.rstn = '1;
        end
    endcase

endtask : drv_req


function void uvma_clknrst_drv::retrieve_vif();
   
    if (!uvm_config_db#(virtual uvma_data_if)::get(this, "", "vif", vif)) begin
        `uvm_fatal("VIF", $sformatf("Could not find vif handle of type %s in uvm_config_db", $typename(vif)))
    end
    else begin
        `uvm_info("VIF", $sformatf("Found vif handle of type %s in uvm_config_db", $typename(vif)), UVM_DEBUG)
    end
   
endfunction : retrieve_vif
