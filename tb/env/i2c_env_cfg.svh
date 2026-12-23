class i2c_env_cfg extends uvm_object;
  wb_cfg wb;

  `uvm_object_utils(i2c_env_cfg)

  function new(string name = "i2c_env_cfg");
    super.new(name);
    wb = wb_cfg::type_id::create("wb");
  endfunction
endclass
