`timescale 1ns/1ps

// The two I2C lines. Both are open-drain: a device pulls a line low or lets
// it go, and the pull-up in tb_top makes a released line high.
interface i2c_if(input logic clk, inout tri1 scl, inout tri1 sda);
  logic scl_drive_low = 1'b0;
  logic sda_drive_low = 1'b0;

  assign scl = scl_drive_low ? 1'b0 : 1'bz;
  assign sda = sda_drive_low ? 1'b0 : 1'bz;
endinterface
