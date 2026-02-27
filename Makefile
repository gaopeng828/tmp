TOP        ?= counter
RTL        ?= rtl/$(TOP).v
TB         ?= tb/$(TOP)_tb.cpp
VERILATOR  ?= verilator
BIN        ?= obj_dir/V$(TOP)
WAVE       ?= wave.fst

.PHONY: all lint build sim wave clean

all: sim

lint:
	$(VERILATOR) --lint-only -Wall $(RTL)

build:
	$(VERILATOR) -Wall --cc --exe --build --trace-fst $(RTL) $(TB)

sim: build
	./$(BIN)

wave: sim
	gtkwave $(WAVE)

clean:
	-$(RM) -r obj_dir
	-$(RM) $(WAVE)
