class uvma_data_seq_item extends uvm_sequence_item;

    `uvm_object_utils(uvma_data_seq_item)

    rand logic [DATA_WIDTH-1:0] data;
    rand uvma_data_seq_item_action_enum action;

    extern function new(string name = "uvma_data_seq_item");

    //constraint default_data_con { soft action == UVMA_DATA_SEQ_ITEM_ACTION_IDLE; }

endclass : uvma_data_seq_item


function uvma_data_seq_item::new(string name = "uvma_data_seq_item");

    super.new(name);

endfunction
