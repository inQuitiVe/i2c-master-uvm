// Builds the agents and collects what their monitors see. Tests read the
// fifos directly until the scoreboard takes over in M2.
class i2c_env extends uvm_env;
  `uvm_component_utils(i2c_env)

  i2c_env_cfg                      cfg;
  wb_agent                         wb;
  uvm_tlm_analysis_fifo #(wb_item) wb_fifo;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(i2c_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("CFG", "i2c_env needs an i2c_env_cfg named \"cfg\"")

    uvm_config_db#(wb_cfg)::set(this, "wb", "cfg", cfg.wb);
    wb      = wb_agent::type_id::create("wb", this);
    wb_fifo = new("wb_fifo", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    wb.ap.connect(wb_fifo.analysis_export);
  endfunction
endclass
