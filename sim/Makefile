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

.PHONY: hello orig_bench lint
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

lint: ## syntax and lint check of the RTL, runs locally with Verilator
	mkdir -p $(OUT)/lint
	verilator --lint-only -Wall -Wno-fatal --top-module i2c_master_top \
	    -f rtl.f > $(OUT)/lint/lint.log 2>&1 || { cat $(OUT)/lint/lint.log; exit 1; }
	@! grep '%Error' $(OUT)/lint/lint.log
	@echo "lint: no errors; warnings by type:"
	@grep -o '^%Warning-[A-Z0-9]*' $(OUT)/lint/lint.log | sort | uniq -c || true
