# =============================================================================
# cdc-clocking-lib
#   make sim  TOP=tb_async_fifo   compile + run a testbench (Icarus Verilog)
#   make wave TOP=tb_async_fifo   open the waveform in GTKWave
#   make lint                     Verilator lint on all RTL
#   make clean
# =============================================================================
TOP      ?= tb_async_fifo
RTL      := $(wildcard rtl/*.sv)
SIM_DIR  := sim

# Verilator: use the system one if installed, otherwise the local copy in ~/Documents/verilator
ifneq ($(shell command -v verilator 2>/dev/null),)
  VERILATOR := verilator
else
  export VERILATOR_ROOT := $(HOME)/Documents/verilator/install/usr/share/verilator
  VERILATOR := $(HOME)/Documents/verilator/install/usr/bin/verilator_bin
endif

.PHONY: sim wave lint clean

sim:
	@mkdir -p $(SIM_DIR)
	iverilog -g2012 -Wall -o $(SIM_DIR)/$(TOP).vvp -s $(TOP) $(RTL) tb/$(TOP).sv
	vvp -n $(SIM_DIR)/$(TOP).vvp

wave:
	gtkwave $(SIM_DIR)/$(TOP).vcd &

lint:
	@for f in $(RTL); do \
	  m=$$(basename $$f .sv); \
	  echo "== lint $$m"; \
	  $(VERILATOR) --lint-only -Wall -Irtl --top-module $$m $$f || exit 1; \
	done
	@echo "Lint clean."

clean:
	rm -f $(SIM_DIR)/*.vvp $(SIM_DIR)/*.vcd
