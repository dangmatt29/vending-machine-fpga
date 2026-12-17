GHDL   ?= ghdl
FLAGS  ?= --std=08 --workdir=build
SRC    := src/button_input.vhd src/vending_fsm.vhd src/seg7_decoder.vhd src/top.vhd
TB     := sim/tb_top.vhd

.PHONY: sim clean

sim: | build
	$(GHDL) -a $(FLAGS) $(SRC) $(TB)
	$(GHDL) -e $(FLAGS) tb_top
	$(GHDL) -r $(FLAGS) tb_top --assert-level=error --wave=build/tb_top.ghw

build:
	mkdir -p build

clean:
	rm -rf build *.o *.cf tb_top
