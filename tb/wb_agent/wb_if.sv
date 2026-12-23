`timescale 1ns/1ps

// Wishbone Classic signals, named from the bus master's side.
interface wb_if(input logic clk, input logic rst);
  logic [2:0] adr;
  logic [7:0] dat_w;
  logic [7:0] dat_r;
  logic       we;
  logic       stb;
  logic       cyc;
  logic       ack;
  logic       inta;

  // Inputs are sampled just before the clock edge and outputs change 1 ns
  // after it, so the testbench never races with the design.
  clocking drv_cb @(posedge clk);
    default input #1step output #1ns;
    output adr, dat_w, we, stb, cyc;
    input  rst, dat_r, ack;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst, adr, dat_w, dat_r, we, stb, cyc, ack, inta;
  endclocking
endinterface
