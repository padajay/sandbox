covergroup cg_async_fifo(string name)
    with function sample(uvma_data_mon_item write_item, uvma_data_mon_item read_item);

    option.per_instance = 1;
    option.name = name;

    fifo_flags: coverpoint {write_item.flag, read_item.flag} {
        bins partial          = {2'b00};
        bins empty            = {2'b01};
        bins full             = {2'b10};
        illegal_bins both_set = {2'b11};
    }

    fifo_rw: coverpoint {write_item.incr, read_item.incr} {
        bins idle   = {2'b00};
        bins read   = {2'b01};
        bins write  = {2'b10};
        bins rd_wr  = {2'b11};
    }

    cross_cmds_status: cross fifo_flags, fifo_rw {
        illegal_bins illegal_empty_access = (binsof(fifo_rw.read) || binsof(fifo_rw.rd_wr)) &&
                                             binsof(fifo_flags.empty);
        illegal_bins illegal_full_access  = (binsof(fifo_rw.write) || binsof(fifo_rw.rd_wr)) &&
                                             binsof(fifo_flags.full);
    }
endgroup


`uvm_analysis_imp_decl(_rd)
`uvm_analysis_imp_decl(_wr)


class uvme_async_fifo_cov_model extends uvm_component;

    uvm_analysis_imp_rd #(uvma_data_mon_item, uvme_async_fifo_cov_model) rd_analysis_imp;
    uvm_analysis_imp_wr #(uvma_data_mon_item, uvme_async_fifo_cov_model) wr_analysis_imp;

    uvma_data_mon_item read_data_mon_item, write_data_mon_item;
    
    cg_async_fifo async_fifo_cg;

    `uvm_component_utils(uvme_async_fifo_cov_model)

    extern function new(string name="uvme_async_fifo_cov_model", uvm_component parent=null);

    extern virtual function void build_phase(uvm_phase phase);

    extern virtual function void write_rd(uvma_data_mon_item data_mon_item);

    extern virtual function void write_wr(uvma_data_mon_item data_mon_item);

    extern virtual function void report_phase(uvm_phase phase);

endclass : uvme_async_fifo_cov_model


function uvme_async_fifo_cov_model::new(string name="uvme_async_fifo_cov_model", uvm_component parent=null);

    super.new(name, parent);

endfunction : new


function void uvme_async_fifo_cov_model::build_phase(uvm_phase phase);

    super.build_phase(phase);

    rd_analysis_imp = new("rd_analysis_imp", this);
    wr_analysis_imp = new("wr_analysis_imp", this);

    async_fifo_cg = new("async_fifo_cg");

    read_data_mon_item = new("read_data_mon_item");
    write_data_mon_item = new("write_data_mon_item");

endfunction : build_phase


function void uvme_async_fifo_cov_model::write_rd(uvma_data_mon_item data_mon_item);

    this.read_data_mon_item = data_mon_item;

    if (this.write_data_mon_item != null) begin
        async_fifo_cg.sample(this.write_data_mon_item, this.read_data_mon_item);
    end

endfunction : write_rd


function void uvme_async_fifo_cov_model::write_wr(uvma_data_mon_item data_mon_item);

    this.write_data_mon_item = data_mon_item;

    if (this.read_data_mon_item != null) begin
        async_fifo_cg.sample(this.write_data_mon_item, this.read_data_mon_item);
    end

endfunction : write_wr


function void uvme_async_fifo_cov_model::report_phase(uvm_phase phase);

    real current_coverage = async_fifo_cg.get_inst_coverage();
    `uvm_info("COV_RESULT", $sformatf("Final Coverage: %0.2f%%", current_coverage), UVM_LOW)

endfunction : report_phase
