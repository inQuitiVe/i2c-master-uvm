// Register access helpers for sequences that program the core.
class wb_base_seq extends uvm_sequence #(wb_item);
  `uvm_object_utils(wb_base_seq)

  // One idle clock between accesses. With none, a status read that follows a
  // command write is sampled before the core has set TIP.
  int unsigned idle_cycles = 1;

  function new(string name = "wb_base_seq");
    super.new(name);
  endfunction

  task wb_write(input bit [2:0] addr, input bit [7:0] data);
    wb_item item = wb_item::type_id::create("item");
    start_item(item);
    item.kind        = WB_WRITE;
    item.addr        = addr;
    item.data        = data;
    item.idle_cycles = idle_cycles;
    finish_item(item);
  endtask

  task wb_read(input bit [2:0] addr, output bit [7:0] data);
    wb_item item = wb_item::type_id::create("item");
    start_item(item);
    item.kind        = WB_READ;
    item.addr        = addr;
    item.idle_cycles = idle_cycles;
    finish_item(item);
    data = item.data;  // filled in by the driver
  endtask
endclass
