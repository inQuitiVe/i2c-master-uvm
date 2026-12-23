# Verification plan: OpenCores I2C master

Version 0, 2026-12-22. The design under test is described in `rtl/SOURCE.md`.

## Sources and how a result is judged

| Tag | Document | Used for |
|---|---|---|
| CS | I2C-Master Core Specification, Rev. 0.9, July 3, 2003 (title page; footers say Rev. 0.8) | registers and commands |
| UM | NXP UM10204, I2C-bus specification and user manual `[UNVERIFIED: edition not chosen, document not obtained yet; no search done; look for "UM10204" on nxp.com]` | behaviour on SCL and SDA |
| RTL | the source files | behaviour that neither document describes |

- **P/F** (pass/fail): one of the two documents states the behaviour. Rows that
  cite UM get their section numbers, and any timing limit gets its value, when
  the document is in hand. No UM timing check is enabled before that.
- **C** (characterisation): no document states it. The test records what the
  core does and does not judge it.
- A result is called a DUT bug only when the RTL breaks an explicit statement
  in CS or UM.

IDs are `VP-<block>-<nn>`. Tests and covergroups quote them in comments. Test
names from M2 on are provisional. Status is open, pass, fail or recorded.

## Registers and Wishbone

| ID | Feature | Source | Check | Test | Coverage | Stage | Status |
|---|---|---|---|---|---|---|---|
| VP-REG-01 | Reset values: PRER 0xFFFF, all others 0x00 | CS 3.2 | P/F | `wb_reset_read_test` (M1: PRERlo, PRERhi, CTR), `reg_hw_reset_test` (all) | each register read | M1, M2 | open |
| VP-REG-02 | PRERlo, PRERhi and CTR hold what is written | CS 3.1 | P/F | `reg_bit_bash_test` | each register written and read | M2 | open |
| VP-REG-03 | Reserved bits: SR[4:2] read as zeros; CTR[5:0] is marked RW in its table but "read as zeros" in the general note | CS 3.2.2, 3.2.6 | SR P/F, CTR C | `reg_bit_bash_test` | CTR reserved bits written as 1 | M2 | open |
| VP-REG-04 | 0x5 reads TXR, 0x6 reads CR, 0x7 reads 0 | RTL | C | `reg_readback_test` | reads of 0x5 to 0x7 | M2 | open |
| VP-REG-05 | Writes to 0x5 to 0x7 change nothing | RTL | C | `reg_readback_test` | writes to 0x5 to 0x7 | M2 | open |
| VP-REG-06 | A command written while EN = 0 has no effect on the bus | CS 3.2.2 | P/F | `cr_write_disabled_test` | CR write x EN | M2 | open |
| VP-REG-07 | TIP = 1 from the command until the transfer is done, including a read of SR in the clocks right after the CR write | CS 3.2.6, 4.2.3 | P/F | `i2c_random_test` | idle clocks between CR write and SR read: 0, 1, more | M3 | open |
| VP-WB-01 | `wb_ack_o` only with `cyc` and `stb`, one clock long | CS 2.2 | P/F | SVA, all tests | assertion hit | M3 | open |
| VP-WB-02 | No X on outputs or read data after reset | RTL | P/F | Wishbone monitor, SVA, all tests | assertion hit | M1, M3 | open |

## Commands and transfers

| ID | Feature | Source | Check | Test | Coverage | Stage | Status |
|---|---|---|---|---|---|---|---|
| VP-CMD-01 | Write: the byte on the bus equals TXR | CS 4.2.3 | P/F | `i2c_smoke_write_test`, `i2c_random_test` | length, direction, legal command combinations | M1, M3 | open |
| VP-CMD-02 | Read: RXR equals the byte on the bus | CS 4.2.3 | P/F | `i2c_smoke_read_test`, `i2c_random_test` | length, direction, legal command combinations | M1, M3 | open |
| VP-CMD-03 | On a read the core sends ACK or NACK as CR.ACK says | CS 3.2.5 | P/F | `i2c_smoke_read_test`, `i2c_random_test` | CR.ACK x last byte | M1, M3 | open |
| VP-CMD-04 | STOP-only command: STOP appears on the bus, IF is set; TIP is recorded | CS 4.2.4; RTL for TIP | STOP P/F, TIP C | `i2c_random_test` | STO without RD or WR | M3 | open |
| VP-CMD-05 | One command produces one transfer, also when any register is written in the clock where the command completes | CS 3.2.5 (STA, STO, RD, WR clear automatically) | P/F | `cmd_complete_collision_test` | Wishbone write in the `done` clock | M4 | open |
| VP-CMD-06 | RxACK equals the acknowledge bit seen on the bus | CS 3.2.6 | P/F | `i2c_random_test`, `i2c_nack_test` | RxACK 0 and 1 | M3 | open |
| VP-CMD-07 | IF is set when a byte is done and cleared by IACK | CS 3.2.5, 3.2.6 | P/F | `i2c_irq_test` | IF x IACK | M3, M4 | open |

## I2C bus

| ID | Feature | Source | Check | Test | Coverage | Stage | Status |
|---|---|---|---|---|---|---|---|
| VP-I2C-01 | START and STOP appear where the command asks for them | CS 4.2.1, 4.2.4; UM | P/F | `i2c_smoke_write_test`, `i2c_random_test` | STA and STO in each legal combination | M1, M3 | open |
| VP-I2C-02 | Repeated START between a write and a read, without STOP | CS 4.2.1; UM | P/F | `i2c_rep_start_test` | repeated START x direction | M3 | open |
| VP-I2C-03 | SDA is stable while SCL is high, except START and STOP | CS 4.1; UM | P/F | SVA, all tests | assertion hit | M3 | open |
| VP-I2C-04 | The core only pulls low or releases, and releases both lines after STOP | CS 2.3; UM | P/F | SVA, all tests | assertion hit | M3 | open |
| VP-I2C-05 | START, repeated START and STOP setup and hold times in standard and fast mode | UM | P/F once limits are known | `i2c_prer_sweep_test`, `i2c_rep_start_test` | mode x timing parameter | M3 | open |
| VP-I2C-06 | 10-bit addressing, write and read | CS 4.2.2 note; UM | P/F | `i2c_addr10_test` | address mode x direction | M3 | open |
| VP-I2C-07 | Address NACK and data NACK at each position | CS 4.2.3; UM | P/F | `i2c_nack_test` | NACK position | M3 | open |
| VP-I2C-08 | Clock stretching in the address, data and ACK phases | CS 4.3.2; UM | P/F | `i2c_stretch_test` | stretch length x phase, stretch x direction | M3 | open |
| VP-I2C-09 | Busy is 1 from START to STOP, including transfers by another master | CS 3.2.6 | P/F | `i2c_bus_busy_test` | Busy x owner | M3, M4 | open |
| VP-CLK-01 | SCL frequency follows `prescale = f_clk / (5 x f_scl) - 1` when nothing stretches the clock. The tolerance and its reason are written here before the check is enabled | CS 3.2.1 | P/F | `i2c_prer_sweep_test` | PRER minimum, 100 kHz, 400 kHz, large; PRER x direction | M3 | open |

## Interrupt, arbitration, errors, reset

| ID | Feature | Source | Check | Test | Coverage | Stage | Status |
|---|---|---|---|---|---|---|---|
| VP-INT-01 | `wb_inta_o` equals IF and IEN, one clock later | CS 3.2.2, 3.2.6; RTL for the delay | P/F | `i2c_irq_test`, SVA | IEN x IF x IACK | M4 | open |
| VP-INT-02 | Interrupt mode and polling mode give the same transfers | CS features | P/F | `i2c_irq_test` | mode | M4 | open |
| VP-ARB-01 | The core drives SDA high while SDA is low: AL and IF are set, the transfer is cancelled, both lines are released | CS 3.2.6; UM | P/F | `i2c_arb_lost_test` | lost in the address or data phase | M4 | open |
| VP-ARB-02 | An unrequested STOP during a transfer sets AL | CS 3.2.6 | P/F | `i2c_arb_lost_test` | cause of AL | M4 | open |
| VP-ERR-01 | Illegal commands, for example RD with WR | RTL | C | `i2c_illegal_cmd_test` | each illegal combination | M4 | open |
| VP-ERR-02 | EN cleared during a transfer; CS says the core can hang the bus. A watchdog ends the test | CS 3.2.2 | C | `i2c_en_clear_test` | EN cleared idle or in a transfer | M4 | open |
| VP-RST-01 | `wb_rst_i` and `arst_i` when idle: registers return to their reset values | CS 2.2, 3.2 | P/F | `i2c_reset_test` | reset type, idle | M4 | open |
| VP-RST-02 | `wb_rst_i` and `arst_i` during a transfer: state of the bus afterwards | RTL | C | `i2c_reset_test` | reset type, in a transfer | M4 | open |

## Runs that are not features

| ID | Run | Check | Stage | Status |
|---|---|---|---|---|
| VP-RUN-01 | Testbench shipped with the core (`make orig_bench`) | both bytes read back, no error line | M0 | pass 2026-12-22, with 2 timing messages, see `docs/notes/m0-rtl-check.md` |
| VP-RUN-02 | Regression: all tests, several seeds | all pass or explained | M5 | open |

Coverage of the design document's test list (section 7), checked 2026-12-22: 19 tests, 0 missing.
