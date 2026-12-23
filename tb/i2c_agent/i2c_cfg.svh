class i2c_cfg extends uvm_object;
  virtual i2c_if          vif;
  uvm_active_passive_enum is_active  = UVM_ACTIVE;
  bit [6:0]               slave_addr = 7'h50;
  bit [7:0]               rd_data[$];  // bytes the slave returns, in order

  `uvm_object_utils(i2c_cfg)

  function new(string name = "i2c_cfg");
    super.new(name);
  endfunction
endclass
