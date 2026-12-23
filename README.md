# UVM verification of the OpenCores I2C master

Work in progress. The design under test is the unmodified OpenCores I2C master
core (Wishbone interface). The testbench is written from scratch in
SystemVerilog and UVM 1.2.

Running the simulations needs a machine with Synopsys VCS. Copy
`scripts/env.example.sh` to `scripts/env.local.sh`, fill it in, then:

    git config core.hooksPath .githooks
    scripts/remote.sh hello
