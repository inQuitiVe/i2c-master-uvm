// Writes one byte to the slave and checks what appeared on the bus.
// (VP-CMD-01, VP-I2C-01)
class i2c_smoke_write_test extends i2c_base_test;
  `uvm_component_utils(i2c_smoke_write_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  // +slave_addr=<hex> moves the slave, so that nobody answers the sequence.
  virtual function void build_phase(uvm_phase phase);
    bit [6:0] addr;
    super.build_phase(phase);
    if ($value$plusargs("slave_addr=%h", addr))
      cfg.i2c_slv.slave_addr = addr;
  endfunction

  virtual task run_phase(uvm_phase phase);
    i2c_smoke_write_seq seq = i2c_smoke_write_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.wb.sqr);
    check_bus();
    phase.drop_objection(this);
  endtask

  protected function void check_bus();
    i2c_item it;
    if (!env.i2c_fifo.try_get(it)) begin
      `uvm_error("SMOKE", "no I2C transfer observed")
      return;
    end
    `uvm_info("SMOKE", it.convert2string(), UVM_LOW)

    if (it.addr !== 7'h50)
      `uvm_error("SMOKE", $sformatf("addr=%02h, expected 50", it.addr))
    if (it.rw !== 1'b0)
      `uvm_error("SMOKE", "expected a write, saw a read")
    if (it.addr_ack !== 1'b1)
      `uvm_error("SMOKE", "address not ACKed")
    if (it.data.size() != 1)
      `uvm_error("SMOKE", $sformatf("%0d data bytes, expected 1", it.data.size()))
    else begin
      if (it.data[0] !== 8'h5A)
        `uvm_error("SMOKE", $sformatf("data=%02h, expected 5a", it.data[0]))
      if (it.data_ack[0] !== 1'b1)
        `uvm_error("SMOKE", "data not ACKed")
    end
    if (it.stop_seen !== 1'b1)
      `uvm_error("SMOKE", "no STOP")
    if (!env.i2c_fifo.is_empty())
      `uvm_error("SMOKE", "more than one transfer observed")
  endfunction
endclass
