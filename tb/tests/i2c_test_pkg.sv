`timescale 1ns/1ps
`include "uvm_macros.svh"

package i2c_test_pkg;
  import uvm_pkg::*;
  import wb_pkg::*;
  import i2c_pkg::*;
  import i2c_env_pkg::*;
  import i2c_seq_pkg::*;

  `include "i2c_base_test.svh"
  `include "wb_reset_read_test.svh"
  `include "i2c_smoke_write_test.svh"
endpackage
