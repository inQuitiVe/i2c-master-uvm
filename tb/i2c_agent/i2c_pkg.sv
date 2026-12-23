`timescale 1ns/1ps
`include "uvm_macros.svh"

package i2c_pkg;
  import uvm_pkg::*;

  // For messages. A plain ?: between two literals pads the shorter one.
  function automatic string pick(bit sel, string yes, string no);
    return sel ? yes : no;
  endfunction

  `include "i2c_item.svh"
  `include "i2c_cfg.svh"
  `include "i2c_monitor.svh"
  `include "i2c_slave_driver.svh"
  `include "i2c_agent.svh"
endpackage
