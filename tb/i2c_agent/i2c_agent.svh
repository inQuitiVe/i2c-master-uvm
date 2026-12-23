// Groups the I2C monitor and the slave. A passive agent has only the monitor.
class i2c_agent extends uvm_agent;
  `uvm_component_utils(i2c_agent)

  i2c_cfg                       cfg;
  i2c_monitor                   mon;
  i2c_slave_driver              drv;
  uvm_analysis_port #(i2c_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(i2c_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("CFG", "i2c_agent needs an i2c_cfg named \"cfg\"")
    is_active = cfg.is_active;

    mon     = i2c_monitor::type_id::create("mon", this);
    mon.cfg = cfg;
    if (is_active == UVM_ACTIVE) begin
      drv     = i2c_slave_driver::type_id::create("drv", this);
      drv.cfg = cfg;
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.ap.connect(ap);
  endfunction
endclass
