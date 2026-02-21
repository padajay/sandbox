class uvma_clknrst_seq_item extends uvm_sequence_item;

    rand uvma_clknrst_seq_item_action_enum      action;
    rand uvma_clknrst_seq_item_init_val_enum    init_val;

    rand int unsigned clk_period;
    rand int unsigned rst_deassert_period;

    `uvm_object_utils(uvma_clknrst_seq_item)

    constraint default_cons {
        soft clk_period          == 0;
        soft rst_deassert_period == uvma_clknrst_default_rst_deassert_period;
    }

    extern function new(string name="uvma_clknrst_seq_item");

endclass : uvma_clknrst_seq_item

function uvma_clknrst_seq_item::new(string name="uvma_clknrst_seq_item");

    super.new(name);

endfunction : new

