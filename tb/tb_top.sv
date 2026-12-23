`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  import i2c_test_pkg::*;

  logic clk = 1'b0;
  logic rst = 1'b0;

  always #10ns clk = ~clk;  // 50 MHz

  // Five clocks of synchronous reset. +no_reset leaves the registers at X, to
  // prove that the monitor reports it.
  initial if (!$test$plusargs("no_reset")) begin
    rst = 1'b1;
    repeat (5) @(posedge clk);
    rst <= 1'b0;
  end

  wb_if wb(.clk(clk), .rst(rst));

  // Open-drain I2C lines: the pull-up holds them high unless someone pulls low.
  tri1 scl;
  tri1 sda;
  wire scl_pad_o, scl_padoen_o;
  wire sda_pad_o, sda_padoen_o;
  assign scl = scl_padoen_o ? 1'bz : scl_pad_o;
  assign sda = sda_padoen_o ? 1'bz : sda_pad_o;

  i2c_if i2c_slv(.clk(clk), .scl(scl), .sda(sda));

  i2c_master_top dut (
    .wb_clk_i     (clk),
    .wb_rst_i     (rst),
    .arst_i       (1'b1),  // asynchronous reset, active low, not used here
    .wb_adr_i     (wb.adr),
    .wb_dat_i     (wb.dat_w),
    .wb_dat_o     (wb.dat_r),
    .wb_we_i      (wb.we),
    .wb_stb_i     (wb.stb),
    .wb_cyc_i     (wb.cyc),
    .wb_ack_o     (wb.ack),
    .wb_inta_o    (wb.inta),
    .scl_pad_i    (scl),
    .scl_pad_o    (scl_pad_o),
    .scl_padoen_o (scl_padoen_o),
    .sda_pad_i    (sda),
    .sda_pad_o    (sda_pad_o),
    .sda_padoen_o (sda_padoen_o)
  );

  initial begin
    uvm_config_db#(virtual wb_if)::set(null, "uvm_test_top", "wb_vif", wb);
    uvm_config_db#(virtual i2c_if)::set(null, "uvm_test_top", "i2c_slv_vif", i2c_slv);
    run_test();
  end
endmodule
