// Groups the Wishbone driver, sequencer and monitor. A passive agent has only
// the monitor.
class wb_agent extends uvm_agent;
  `uvm_component_utils(wb_agent)

  wb_cfg                       cfg;
  wb_driver                    drv;
  wb_monitor                   mon;
  uvm_sequencer #(wb_item)     sqr;
  uvm_analysis_port #(wb_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(wb_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("CFG", "wb_agent needs a wb_cfg named \"cfg\"")
    is_active = cfg.is_active;

    mon     = wb_monitor::type_id::create("mon", this);
    mon.cfg = cfg;
    if (is_active == UVM_ACTIVE) begin
      drv     = wb_driver::type_id::create("drv", this);
      drv.cfg = cfg;
      sqr     = uvm_sequencer#(wb_item)::type_id::create("sqr", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.ap.connect(ap);
    if (is_active == UVM_ACTIVE)
      drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass
