`timescale 1ns/1ps
`include "uvm_macros.svh"

package wb_pkg;
  import uvm_pkg::*;

  typedef enum {WB_READ, WB_WRITE} wb_kind_e;

  `include "wb_item.svh"
  `include "wb_cfg.svh"
  `include "wb_driver.svh"
  `include "wb_monitor.svh"
  `include "wb_agent.svh"
endpackage
