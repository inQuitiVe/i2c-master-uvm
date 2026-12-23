// Publishes every completed access. Never drives anything.
class wb_monitor extends uvm_monitor;
  `uvm_component_utils(wb_monitor)

  wb_cfg                        cfg;
  uvm_analysis_port #(wb_item)  ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    forever begin
      @(cfg.vif.mon_cb);
      if (cfg.vif.mon_cb.rst === 1'b0 && cfg.vif.mon_cb.cyc === 1'b1 &&
          cfg.vif.mon_cb.stb === 1'b1 && cfg.vif.mon_cb.ack === 1'b1)
        collect();
    end
  endtask

  protected function void collect();
    wb_item item = wb_item::type_id::create("item");

    item.kind = cfg.vif.mon_cb.we ? WB_WRITE : WB_READ;
    item.addr = cfg.vif.mon_cb.adr;

    // wb_item stores two-state data, which would silently turn X into 0.
    if (item.kind == WB_READ && $isunknown(cfg.vif.mon_cb.dat_r)) begin
      `uvm_error("WB_X", $sformatf("read data is %b at addr=%0h",
                                   cfg.vif.mon_cb.dat_r, item.addr))
      return;
    end

    item.data = (item.kind == WB_WRITE) ? cfg.vif.mon_cb.dat_w
                                        : cfg.vif.mon_cb.dat_r;
    `uvm_info("WB_MON", item.convert2string(), UVM_HIGH)
    ap.write(item);
  endfunction
endclass
