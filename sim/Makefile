# All simulator options live here; nothing under tb/ depends on VCS.
SHELL  := /bin/bash
OUT    ?= out
SEED   ?= 1
COMMIT ?= nogit
UVM    ?= uvm-1.2

SIM_DIR := $(CURDIR)
VCS     := vcs -full64 -sverilog -ntb_opts $(UVM) -timescale=1ns/1ps

# $(call banner,<test name>) is the first line of every run.log.
banner = echo "TEST=$(1) SEED=$(SEED) COMMIT=$(COMMIT)"

# One UVM test:  make run TEST=<name> [SEED=n] [PLUSARGS="+a +b"] [EXPECT_FAIL=1]
TEST        ?=
PLUSARGS    ?=
EXPECT_FAIL ?= 0
BUILD       := $(OUT)/build
RUN_DIR      = $(OUT)/$(TEST)_$(SEED)
RUN_LOG      = $(RUN_DIR)/run.log
SOURCES     := $(wildcard ../rtl/i2c/*.v ../tb/*.sv ../tb/*/*.sv ../tb/*/*.svh) \
               rtl.f tb.f Makefile

.PHONY: hello orig_bench lint compile run
hello: ## toolchain check: randomize, constraint and covergroup under UVM
	mkdir -p $(OUT)/hello
	$(call banner,hello) > $(OUT)/hello/run.log
	cd $(OUT)/hello && $(VCS) -l compile.log -o simv $(SIM_DIR)/hello/hello_uvm.sv
	cd $(OUT)/hello && ./simv +UVM_TESTNAME=hello_test +UVM_NO_RELNOTES \
	    +ntb_random_seed=$(SEED) >> run.log 2>&1
	grep -q 'UVM_OK' $(OUT)/hello/run.log
	grep -q 'UVM_ERROR :    0' $(OUT)/hello/run.log
	grep -q 'UVM_FATAL :    0' $(OUT)/hello/run.log

# The shipped bench reports problems only as text, so the log decides: it must
# reach the end, read back both bytes it wrote, and print no error line.
orig_bench: ## testbench shipped with the core, as a baseline
	mkdir -p $(OUT)/orig_bench
	$(call banner,orig_bench) > $(OUT)/orig_bench/run.log
	vcs -full64 +v2k -f rtl.f -f orig_bench.f -top tst_bench_top \
	    -Mdir=$(OUT)/orig_bench/csrc -o $(OUT)/orig_bench/simv \
	    -l $(OUT)/orig_bench/compile.log
	cd $(OUT)/orig_bench && ./simv >> run.log 2>&1
	grep -q 'Testbench done' $(OUT)/orig_bench/run.log
	grep -q 'received a5' $(OUT)/orig_bench/run.log
	grep -q 'received 5a' $(OUT)/orig_bench/run.log
	! grep -E 'ERROR|Data compare error' $(OUT)/orig_bench/run.log
	@echo "orig_bench: passed, $$(grep -c 'Timing violation' $(OUT)/orig_bench/run.log) timing messages from the slave model (docs/notes/m0-rtl-check.md)"

compile: $(BUILD)/simv ## build the UVM testbench

$(BUILD)/simv: $(SOURCES)
	mkdir -p $(BUILD)
	$(VCS) -f tb.f -f rtl.f -top tb_top \
	    -Mdir=$(BUILD)/csrc -o $@ -l $(BUILD)/compile.log

# The banner is written before compiling, so a compile error cannot leave the
# log of an earlier run in place. EXPECT_FAIL=1 needs the testbench itself to
# report the failure; a compile error or a crash does not count.
run: ## run one UVM test and judge its log
	@test -n "$(TEST)" || { echo "run: set TEST=<name>"; exit 1; }
	mkdir -p $(RUN_DIR)
	$(call banner,$(TEST)) > $(RUN_LOG)
	$(MAKE) --no-print-directory compile
	cd $(RUN_DIR) && ../build/simv +UVM_TESTNAME=$(TEST) +UVM_NO_RELNOTES \
	    +ntb_random_seed=$(SEED) $(PLUSARGS) >> run.log 2>&1
ifeq ($(EXPECT_FAIL),1)
	grep -q 'TEST FAILED' $(RUN_LOG)
	@echo "run: $(TEST) seed $(SEED) failed, as expected"
else
	grep -q 'TEST PASSED' $(RUN_LOG)
	grep -Eq '^UVM_ERROR : +0$$' $(RUN_LOG)
	grep -Eq '^UVM_FATAL : +0$$' $(RUN_LOG)
	@echo "run: $(TEST) seed $(SEED) passed"
endif

lint: ## syntax and lint check of the RTL, runs locally with Verilator
	mkdir -p $(OUT)/lint
	verilator --lint-only -Wall -Wno-fatal --top-module i2c_master_top \
	    -f rtl.f > $(OUT)/lint/lint.log 2>&1 || { cat $(OUT)/lint/lint.log; exit 1; }
	@! grep '%Error' $(OUT)/lint/lint.log
	@echo "lint: no errors; warnings by type:"
	@grep -o '^%Warning-[A-Z0-9]*' $(OUT)/lint/lint.log | sort | uniq -c || true
