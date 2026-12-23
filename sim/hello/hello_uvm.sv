// Toolchain check: proves that UVM, constrained random and functional
// coverage work on this simulator before the real testbench relies on them.
`include "uvm_macros.svh"

package hello_pkg;
  import uvm_pkg::*;

  class hello_item extends uvm_sequence_item;
    rand bit [7:0] data;
    rand bit       rw;
    constraint c_data { data inside {[8'h10:8'h1f]}; }
    `uvm_object_utils(hello_item)
    function new(string name = "hello_item");
      super.new(name);
    endfunction
  endclass

  class hello_test extends uvm_test;
    `uvm_component_utils(hello_test)
    hello_item item;

    covergroup cg;
      option.per_instance = 1;  // VCS 2016 needs this for get_inst_coverage()
      cp_rw:   coverpoint item.rw;
      cp_half: coverpoint item.data[3];
      x_both:  cross cp_rw, cp_half;
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      cg = new();
    endfunction

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      item = hello_item::type_id::create("item");
      repeat (100) begin
        if (!item.randomize())
          `uvm_error("HELLO", "randomize failed")
        if (!(item.data inside {[8'h10:8'h1f]}))
          `uvm_error("HELLO", $sformatf("constraint ignored, data=%0h", item.data))
        cg.sample();
        #10ns;
      end
      if (cg.get_inst_coverage() < 100.0)
        `uvm_error("HELLO", $sformatf("coverage %0.1f, expected 100", cg.get_inst_coverage()))
      else
        `uvm_info("HELLO", "UVM_OK", UVM_NONE)
      phase.drop_objection(this);
    endtask
  endclass
endpackage

module hello_top;
  import uvm_pkg::*;
  import hello_pkg::*;
  initial run_test();
endmodule
