// One Wishbone access. For a read, data is filled in by the driver (in the
// item the sequence sent) and by the monitor (in the item it publishes).
class wb_item extends uvm_sequence_item;
  rand wb_kind_e    kind;
  rand bit [2:0]    addr;
  rand bit [7:0]    data;
  rand int unsigned idle_cycles;  // clocks to wait before the access

  constraint c_idle { idle_cycles inside {[0:5]}; }

  `uvm_object_utils(wb_item)

  function new(string name = "wb_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("%s addr=%0h data=%02h", kind.name(), addr, data);
  endfunction
endclass
