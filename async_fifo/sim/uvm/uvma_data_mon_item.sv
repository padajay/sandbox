class uvma_data_mon_item extends uvm_sequence_item;

    `uvm_object_utils(uvma_data_mon_item)

    logic incr, flag;    
    logic [DATA_WIDTH-1:0] data;

    extern function new(string name="uvma_data_mon_item");

endclass : uvma_data_mon_item


function uvma_data_mon_item::new(string name = "uvma_data_mon_item");

    super.new(name);

endfunction
