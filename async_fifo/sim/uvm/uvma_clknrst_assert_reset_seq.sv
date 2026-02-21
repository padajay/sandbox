class uvma_clknrst_assert_reset_seq extends uvm_sequence #(
    .REQ(uvma_clknrst_seq_item),
    .RSP(uvma_clknrst_seq_item)
);

    `uvm_object_utils(uvma_clknrst_assert_reset_seq);

    extern function new(string name="uvma_clknrst_assert_reset_seq");

    extern task body();

endclass : uvma_clknrst_assert_reset_seq


function uvma_clknrst_assert_reset_seq::new(string name="uvma_clknrst_assert_reset_seq");

    super.new(name);

endfunction : new


task uvma_clknrst_assert_reset_seq::body();
   
    uvma_clknrst_seq_item clknrst_seq_item;

    int unsigned rst_deassert_period;

    if (!uvm_config_db#(int unsigned)::get(m_sequencer, "", "rst_deassert_period", rst_deassert_period)) begin
        `uvm_warning("SEQ_RESET_PERIOD", "rst_deassert_period not found in config_db")
        rst_deassert_period = uvma_clknrst_default_rst_deassert_period;
    end

    clknrst_seq_item = uvma_clknrst_seq_item::type_id::create("clknrst_seq_item");
    start_item(clknrst_seq_item);
    clknrst_seq_item.action              = UVMA_CLKNRST_SEQ_ITEM_ACTION_ASSERT_RESET;
    clknrst_seq_item.rst_deassert_period = rst_deassert_period;
    finish_item(clknrst_seq_item);

endtask : body

