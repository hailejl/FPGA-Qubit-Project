YOSYS ?= yosys
NEXTPNR ?= nextpnr-ice40
ICEPACK ?= icepack
CORE = top_controller.sv quantum_register.sv hadamard.sv phase.sv CNOT.sv probability.sv measurement.sv 7_seg_prob_display.sv
SOURCES = top.sv ledandkey.sv $(CORE)

.DELETE_ON_ERROR:
.PHONY: build flash
build: build/top.bin

build/top.json: $(SOURCES) Makefile
	mkdir -p build
	$(YOSYS) -p 'read_verilog -sv $(SOURCES); synth_ice40 -top top -dsp -spram -json $@'

build/top.asc: build/top.json pins.pcf
	$(NEXTPNR) --up5k --package sg48 --freq 6 --pcf pins.pcf --json $< --asc $@

build/top.bin: build/top.asc
	$(ICEPACK) $< $@

# Only this explicit target writes to the board.
flash: build/top.bin
	iceprog $<

# Keep Verilator's generated Makefiles away from spaces in Windows paths.
VERILATOR ?= verilator
SIM_DIR ?= $(HOME)/verilator-build/qubit-demo
.PHONY: sim
sim:
	mkdir -p "$(SIM_DIR)"
	$(VERILATOR) --binary --top-module tb_demo --Mdir "$(SIM_DIR)/demo" $(CORE) tb_demo.sv
	"$(SIM_DIR)/demo/Vtb_demo"
	$(VERILATOR) --binary --top-module tb_hadamard --Mdir "$(SIM_DIR)/hadamard" hadamard.sv tb_hadamard.sv
	"$(SIM_DIR)/hadamard/Vtb_hadamard"
