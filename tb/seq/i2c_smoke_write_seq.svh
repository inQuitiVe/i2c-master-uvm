// Writes one byte to one slave and ends with a STOP.
class i2c_smoke_write_seq extends wb_base_seq;
  `uvm_object_utils(i2c_smoke_write_seq)

  bit [6:0] target_addr = 7'h50;
  bit [7:0] wr_byte     = 8'h5A;

  function new(string name = "i2c_smoke_write_seq");
    super.new(name);
  endfunction

  virtual task body();
    // TODO
  endtask
endclass
