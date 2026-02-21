class uvma_clknrst_restart_clk_seq extends uvm_sequence #(
    .REQ(uvma_clknrst_seq_item),
    .RSP(uvma_clknrst_seq_item)
);

    `uvm_object_utils(uvma_clknrst_restart_clk_seq);

    extern function new(string name="uvma_clknrst_restart_clk_seq");

    extern task body();

endclass : uvma_clknrst_restart_clk_seq


function uvma_clknrst_restart_clk_seq::new(string name="uvma_clknrst_restart_clk_seq");

    super.new(name);

endfunction : new


task uvma_clknrst_restart_clk_seq::body();
   
    uvma_clknrst_seq_item clknrst_seq_item;

    clknrst_seq_item = uvma_clknrst_seq_item::type_id::create("clknrst_seq_item");
    start_item(clknrst_seq_item);
    clknrst_seq_item.action = UVMA_CLKNRST_SEQ_ITEM_ACTION_RESTART_CLK;
    finish_item(clknrst_seq_item);

endtask : body

