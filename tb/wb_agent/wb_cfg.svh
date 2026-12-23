class wb_cfg extends uvm_object;
  virtual wb_if           vif;
  uvm_active_passive_enum is_active          = UVM_ACTIVE;
  int unsigned            ack_timeout_cycles = 16;

  `uvm_object_utils(wb_cfg)

  function new(string name = "wb_cfg");
    super.new(name);
  endfunction
endclass
