// Builds the environment and prints the verdict the Makefile looks for.
class i2c_base_test extends uvm_test;
  `uvm_component_utils(i2c_base_test)

  i2c_env     env;
  i2c_env_cfg cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cfg = i2c_env_cfg::type_id::create("cfg");
    if (!uvm_config_db#(virtual wb_if)::get(this, "", "wb_vif", cfg.wb.vif))
      `uvm_fatal("CFG", "tb_top did not provide \"wb_vif\"")
    if (!uvm_config_db#(virtual i2c_if)::get(this, "", "i2c_slv_vif", cfg.i2c_slv.vif))
      `uvm_fatal("CFG", "tb_top did not provide \"i2c_slv_vif\"")

    uvm_config_db#(i2c_env_cfg)::set(this, "env", "cfg", cfg);
    env = i2c_env::type_id::create("env", this);

    // Ends a test that hangs, with a UVM_FATAL.
    uvm_top.set_timeout(5ms);
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    print_verdict();
  endfunction

  // A UVM_FATAL ends the simulation without running report_phase.
  virtual function void pre_abort();
    super.pre_abort();
    print_verdict();
  endfunction

  protected function void print_verdict();
    uvm_report_server svr = uvm_report_server::get_server();
    bit failed = (svr.get_severity_count(UVM_ERROR) +
                  svr.get_severity_count(UVM_FATAL)) > 0;
    `uvm_info("VERDICT", failed ? "TEST FAILED" : "TEST PASSED", UVM_NONE)
  endfunction
endclass
