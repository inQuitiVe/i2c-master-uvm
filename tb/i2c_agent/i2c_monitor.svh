// Rebuilds transfers from SCL and SDA alone. It uses no clock and knows
// nothing about the core, so what it publishes is independent evidence.
class i2c_monitor extends uvm_monitor;
  `uvm_component_utils(i2c_monitor)

  typedef enum {BUS_START, BUS_STOP, BUS_BIT} bus_event_e;

  i2c_cfg                       cfg;
  uvm_analysis_port #(i2c_item) ap;

  protected i2c_item  item;       // transfer in progress, null while idle
  protected bit       addr_done;  // the address byte of item is complete
  protected bit [7:0] shift;
  protected int       bit_count;  // bits of the current byte, 0 to 8

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    bus_event_e ev;
    logic       value;

    forever begin
      next_event(ev, value);
      case (ev)
        BUS_START: begin
          bit repeated = (item != null);
          end_transfer(.stop(1'b0));
          item                = i2c_item::type_id::create("item");
          item.repeated_start = repeated;
          addr_done           = 1'b0;
          bit_count           = 0;
        end
        BUS_STOP: end_transfer(.stop(1'b1));
        BUS_BIT:  if (item != null) add_bit(value);
      endcase
    end
  endtask

  // Waits for the next START, STOP or data bit. A bit counts only once SCL has
  // fallen again: SCL also rises before a STOP or a repeated START, and those
  // clocks carry no data.
  protected task next_event(output bus_event_e ev, output logic value);
    bit   scl_rose = 1'b0;
    logic scl_was, sda_was, sampled;

    forever begin
      scl_was = cfg.vif.scl;
      sda_was = cfg.vif.sda;
      @(cfg.vif.scl or cfg.vif.sda);

      if (scl_was === 1'b1 && cfg.vif.scl === 1'b1) begin
        if (sda_was === 1'b1 && cfg.vif.sda === 1'b0) begin
          ev = BUS_START;
          return;
        end
        if (sda_was === 1'b0 && cfg.vif.sda === 1'b1) begin
          ev = BUS_STOP;
          return;
        end
      end
      else if (scl_was === 1'b0 && cfg.vif.scl === 1'b1) begin
        scl_rose = 1'b1;
        sampled  = cfg.vif.sda;
      end
      else if (scl_rose && cfg.vif.scl === 1'b0) begin
        ev    = BUS_BIT;
        value = sampled;
        return;
      end
    end
  endtask

  protected function void add_bit(logic value);
    if ($isunknown(value))
      `uvm_error("I2C_X", "SDA is unknown while SCL is high")

    if (bit_count < 8) begin
      shift = {shift[6:0], value};
      bit_count++;
      return;
    end

    // Ninth bit: the receiver pulls SDA low to acknowledge.
    if (!addr_done) begin
      {item.addr, item.rw} = shift;
      item.addr_ack        = (value === 1'b0);
      addr_done            = 1'b1;
    end
    else begin
      item.data.push_back(shift);
      item.data_ack.push_back(value === 1'b0);
    end
    bit_count = 0;
  endfunction

  protected function void end_transfer(bit stop);
    if (item == null) return;

    if (!addr_done || bit_count != 0)
      `uvm_error("I2C_CUT", $sformatf("%s after %0d bits of a byte",
                 pick(stop, "STOP", "repeated START"), bit_count))

    if (addr_done) begin
      item.stop_seen = stop;
      `uvm_info("I2C_MON", item.convert2string(), UVM_HIGH)
      ap.write(item);
    end
    item = null;
  endfunction
endclass
