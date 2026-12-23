class i2c_env_cfg extends uvm_object;
  wb_cfg  wb;
  i2c_cfg i2c_slv;

  `uvm_object_utils(i2c_env_cfg)

  function new(string name = "i2c_env_cfg");
    super.new(name);
    wb      = wb_cfg::type_id::create("wb");
    i2c_slv = i2c_cfg::type_id::create("i2c_slv");
  endfunction
endclass
