class uvma_data_sqr extends uvm_sequencer #(
    .REQ(uvma_data_seq_item),
    .RSP(uvma_data_seq_item)
);

    `uvm_component_utils(uvma_data_sqr)

    extern function new(string name="uvma_data_sqr", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

endclass : uvma_data_sqr

function uvma_data_sqr::new(string name="uvma_data_sqr", uvm_component parent=null);

    super.new(name, parent);

endfunction : new

function void uvma_data_sqr::build_phase(uvm_phase phase);

    super.build_phase(phase);

endfunction : build_phase
