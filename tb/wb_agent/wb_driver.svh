// Turns each wb_item into one Wishbone Classic access.
class wb_driver extends uvm_driver #(wb_item);
  `uvm_component_utils(wb_driver)

  wb_cfg cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    drive_idle();
    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end
  endtask

  protected task drive_idle();
    cfg.vif.drv_cb.cyc   <= 1'b0;
    cfg.vif.drv_cb.stb   <= 1'b0;
    cfg.vif.drv_cb.we    <= 1'b0;
    cfg.vif.drv_cb.adr   <= '0;
    cfg.vif.drv_cb.dat_w <= '0;
  endtask

  protected task drive_item(wb_item item);
    int unsigned waited = 0;

    repeat (item.idle_cycles) @(cfg.vif.drv_cb);
    while (cfg.vif.drv_cb.rst !== 1'b0) @(cfg.vif.drv_cb);

    cfg.vif.drv_cb.cyc   <= 1'b1;
    cfg.vif.drv_cb.stb   <= 1'b1;
    cfg.vif.drv_cb.we    <= (item.kind == WB_WRITE);
    cfg.vif.drv_cb.adr   <= item.addr;
    cfg.vif.drv_cb.dat_w <= (item.kind == WB_WRITE) ? item.data : '0;

    do begin
      @(cfg.vif.drv_cb);
      waited++;
    end while (cfg.vif.drv_cb.ack !== 1'b1 && waited < cfg.ack_timeout_cycles);

    if (cfg.vif.drv_cb.ack !== 1'b1)
      `uvm_error("WB_TIMEOUT", $sformatf("no ack after %0d clocks: %s",
                                         waited, item.convert2string()))
    else if (item.kind == WB_READ)
      item.data = cfg.vif.drv_cb.dat_r;

    drive_idle();
  endtask
endclass
