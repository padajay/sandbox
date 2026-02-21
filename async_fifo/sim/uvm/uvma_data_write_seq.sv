class uvma_data_write_seq extends uvm_sequence #(
    .REQ(uvma_data_seq_item),
    .RSP(uvma_data_seq_item)
);

    rand int num;

    `uvm_object_utils(uvma_data_write_seq)

    constraint burst_size { soft num inside {[1:10]}; }

    extern function new(string name="uvma_data_write_seq");

    extern virtual task body();

endclass : uvma_data_write_seq

function uvma_data_write_seq::new(string name="uvma_data_write_seq");

    super.new(name);

endfunction : new

task uvma_data_write_seq::body();

    uvma_data_seq_item data_seq_item;

    for (int i=0;i<num;i++) begin
        data_seq_item = uvma_data_seq_item::type_id::create("data_seq_item");
        start_item(data_seq_item);
        data_seq_item.randomize() with { action dist { UVMA_DATA_SEQ_ITEM_ACTION_WRITE:=8, UVMA_DATA_SEQ_ITEM_ACTION_IDLE:=2 }; };
        finish_item(data_seq_item);
    end

endtask : body
