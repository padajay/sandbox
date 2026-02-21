class uvma_clknrst_sqr extends uvm_sequencer #(
    .REQ(uvma_clknrst_seq_item),
    .RSP(uvma_clknrst_seq_item)
);

    `uvm_component_utils(uvma_clknrst_sqr)

    extern function new(string name="uvma_clknrst_sqr", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

endclass : uvma_clknrst_sqr

function uvma_clknrst_sqr::new(string name="uvma_clknrst_sqr", uvm_component parent=null);

    super.new(name, parent);

endfunction : new

function void uvma_clknrst_sqr::build_phase(uvm_phase phase);

    super.build_phase(phase);

endfunction : build_phase
