// One transfer as seen on the bus: from a START to the next START or STOP.
class i2c_item extends uvm_sequence_item;
  bit [6:0] addr;
  bit       rw;              // 1 = read
  bit       addr_ack;        // 1 = acknowledged
  bit [7:0] data[$];
  bit       data_ack[$];     // one entry per data byte, 1 = acknowledged
  bit       repeated_start;  // began without a STOP before it
  bit       stop_seen;       // ended with a STOP, not with a repeated START

  `uvm_object_utils(i2c_item)

  function new(string name = "i2c_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    string s = $sformatf("%s, %s %02h/%s",
                         pick(repeated_start, "repeated START", "START"),
                         pick(rw, "read", "write"), addr,
                         pick(addr_ack, "ACK", "NACK"));
    foreach (data[i])
      s = {s, $sformatf(" %02h/%s", data[i], pick(data_ack[i], "ACK", "NACK"))};
    return {s, pick(stop_seen, ", STOP", ", no STOP")};
  endfunction
endclass
