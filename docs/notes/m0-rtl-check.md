# M0: environment and RTL check

Date: 2026-12-22. RTL: see `rtl/SOURCE.md`. "Spec" is the core specification,
Rev. 0.9. Its title page says Rev. 0.9, the page footers still say Rev. 0.8.

## Environment

- One `hello` run leaves 17 MB in the work directory; `/tmp` has 18 GB free.
- VCS L-2016.06 returns a value from `get_inst_coverage()` only when the
  covergroup sets `option.per_instance = 1`. Without it the call returned 0 or
  -1 while `get_coverage()` returned 100.

## Baseline with the shipped testbench

`scripts/remote.sh orig_bench` passes: both bytes are read back (`received a5`,
`received 5a`) and no error line appears. The bench reports problems only as
text containing `ERROR` or `Data compare error`, so the make target decides on
the log. With one bit inversion planted in the receive shift register the
target fails, as it should.

The bench connects the `wb_ack_o` outputs of two cores to one net. From reading
the code, the net is X whenever one core acknowledges, and `while(~ack)` leaves
the loop on X. The bench therefore says nothing about `wb_ack_o` timing.

Verilator 5.054 lint: no errors, one warning (`WIDTHTRUNC`,
`i2c_master_bit_ctrl.v:257`, `clk_cnt >> 2` assigned to 14 bits; the dropped
bits are always zero).

## Agreement with the design document

| Item | Result |
|---|---|
| Ports, `ARST_LVL` | agree |
| CTR, CR and SR bit positions | agree |
| Decoding of 0x0 to 0x7 | agree; 0x5 reads TXR, 0x6 reads CR, 0x7 reads 0, writes to 0x5 to 0x7 are ignored |
| Reset values | agree |
| CR writable only when EN = 1 | agrees |
| Version | top level is rev 1.12 (2009-01-19); the design document was written from rev 1.11 |
| Glitch filter | present: two synchroniser stages, then a majority of three samples taken every `(PRER >> 2) + 1` clocks |
| 10-bit addressing | no hardware support; software sends two address bytes (spec 4.2.2) |

## Points to test

Found by reading the RTL against the spec, or in the baseline log. None is
confirmed by this project's own testbench yet, so none is called a bug.

| # | Point | Evidence | Plan row |
|---|---|---|---|
| 1 | Repeated START setup time is too short at 100 kHz: 3.18 us where the shipped slave model requires 4.7 us | baseline log, 2 violations of the model's `$setup` check | VP-I2C-05 |
| 2 | SCL runs slower than the prescale formula: about 89 kHz where the formula gives 99.5 kHz. The bench adds a 600 ns line delay, so only part of this belongs to the core | baseline log, time of one 9-bit read | VP-CLK-01 |
| 3 | A command can repeat. CR is cleared by the one-cycle `done` pulse only in a clock without a Wishbone write; a write to any register in that clock skips the clear | `i2c_master_top.v:206-218` | VP-CMD-05 |
| 4 | Reading SR with no idle clock after writing CR returns TIP = 0, because TIP is set one clock after CR. Polling software would conclude that the transfer has ended | `i2c_master_top.v:206-209, 279` | VP-REG-07 |
| 5 | CTR[5:0] reads back what was written. The spec says reserved bits read as zeros, but its CTR table marks them RW | `i2c_master_top.v:167, 195`; spec 3.2.2 and note in 3.2.6 | VP-REG-03 |
| 6 | TIP stays 0 during a STOP-only command, because TIP is `RD or WR` | `i2c_master_top.v:279` | VP-CMD-04 |
| 7 | RD and WR together perform a read | `i2c_master_byte_ctrl.v`, state `ST_IDLE` | VP-ERR-01 |

Numbers for point 2: 100 MHz clock and PRER = 200 give 100 MHz / (5 x 201) =
99.5 kHz. One 9-bit read takes 100.98 us between log messages, 11.22 us per
bit. The interval includes a few clocks of register access.
