// A minimal I2C slave: answers one 7-bit address, acknowledges every byte
// written to it and returns the bytes in cfg.rd_data when read. It only
// reacts to the bus, so it has no sequencer yet.
class i2c_slave_driver extends uvm_component;
  `uvm_component_utils(i2c_slave_driver)

  // SDA changes this long after SCL falls, never while SCL is high.
  localparam time SDA_DELAY = 100ns;

  i2c_cfg cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task run_phase(uvm_phase phase);
    bit restarted = 1'b0;

    cfg.vif.scl_drive_low = 1'b0;
    cfg.vif.sda_drive_low = 1'b0;

    forever begin
      if (!restarted) wait_start();
      restarted = 1'b0;

      // Whatever the slave is doing, a START or a STOP ends it.
      fork
        begin
          answer_transfer();
          wait (0);  // not addressed, or done: stay quiet until START or STOP
        end
        begin
          wait_start();
          restarted = 1'b1;
        end
        wait_stop();
      join_any
      disable fork;

      cfg.vif.sda_drive_low = 1'b0;
    end
  endtask

  protected task wait_start();
    @(negedge cfg.vif.sda iff cfg.vif.scl === 1'b1);
  endtask

  protected task wait_stop();
    @(posedge cfg.vif.sda iff cfg.vif.scl === 1'b1);
  endtask

  protected task answer_transfer();
    bit [7:0] header, data;
    bit       acked;

    receive_byte(header);
    if (header[7:1] != cfg.slave_addr) return;
    send_ack();

    if (header[0]) begin
      do begin
        data = (cfg.rd_data.size() > 0) ? cfg.rd_data.pop_front() : 8'hFF;
        send_byte(data, acked);
      end while (acked);
    end
    else begin
      forever begin
        receive_byte(data);
        send_ack();
      end
    end
  endtask

  protected task receive_byte(output bit [7:0] data);
    for (int i = 7; i >= 0; i--) begin
      @(posedge cfg.vif.scl);
      data[i] = cfg.vif.sda;
    end
  endtask

  // Called while SCL is high in the eighth bit. Returns in the SCL low phase
  // after the ninth.
  protected task send_ack();
    @(negedge cfg.vif.scl);
    #SDA_DELAY cfg.vif.sda_drive_low = 1'b1;
    @(negedge cfg.vif.scl);
    #SDA_DELAY cfg.vif.sda_drive_low = 1'b0;
  endtask

  // Called while SCL is low. Returns in the SCL low phase after the ninth bit.
  protected task send_byte(input bit [7:0] data, output bit acked);
    for (int i = 7; i >= 0; i--) begin
      cfg.vif.sda_drive_low = !data[i];
      @(negedge cfg.vif.scl);
      #SDA_DELAY;
    end
    cfg.vif.sda_drive_low = 1'b0;
    @(posedge cfg.vif.scl);
    acked = (cfg.vif.sda === 1'b0);
    @(negedge cfg.vif.scl);
    #SDA_DELAY;
  endtask
endclass
