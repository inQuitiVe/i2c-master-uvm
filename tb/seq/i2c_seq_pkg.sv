`timescale 1ns/1ps
`include "uvm_macros.svh"

package i2c_seq_pkg;
  import uvm_pkg::*;
  import wb_pkg::*;

  `include "i2c_reg_defs.svh"
  `include "wb_base_seq.svh"
  `include "i2c_smoke_write_seq.svh"
endpackage
