// Reads the three plain read/write registers straight after reset. (VP-REG-01)
class wb_reset_read_seq extends wb_base_seq;
  `uvm_object_utils(wb_reset_read_seq)

  bit [7:0] prerlo, prerhi, ctr;

  function new(string name = "wb_reset_read_seq");
    super.new(name);
  endfunction

  virtual task body();
    wb_read(ADDR_PRERLO, prerlo);
    wb_read(ADDR_PRERHI, prerhi);
    wb_read(ADDR_CTR,    ctr);
  endtask
endclass

class wb_reset_read_test extends i2c_base_test;
  `uvm_component_utils(wb_reset_read_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    wb_reset_read_seq seq = wb_reset_read_seq::type_id::create("seq");
    // +force_fail plants a wrong expectation, to prove that the check can fail.
    bit [7:0] exp_prerlo = $test$plusargs("force_fail") ? 8'h00 : 8'hFF;

    phase.raise_objection(this);
    seq.start(env.wb.sqr);

    if (seq.prerlo !== exp_prerlo)
      `uvm_error("RST", $sformatf("PRERlo=%02h, expected %02h", seq.prerlo, exp_prerlo))
    if (seq.prerhi !== 8'hFF)
      `uvm_error("RST", $sformatf("PRERhi=%02h, expected ff", seq.prerhi))
    if (seq.ctr !== 8'h00)
      `uvm_error("RST", $sformatf("CTR=%02h, expected 00", seq.ctr))
    phase.drop_objection(this);
  endtask
endclass
