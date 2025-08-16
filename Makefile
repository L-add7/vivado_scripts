SHELL                   := /bin/csh
ABS_TOP                 := $(subst /cygdrive/c/,C:/, $(shell pwd))
SCRIPTS                 := $(ABS_TOP)/scripts
VIVADO                  ?= vivado
VIVADO_OPTS             ?= -nolog -nojournal -mode batch
FPGA_PART               ?= xc7z020clg400-1
RTL                     += $(subst /cygdrive/c/,C:/, $(shell find $(ABS_TOP)/src -type f \( -name "*.v" -o -name "*.sv" -o -name "*.vhdl" \)))
CONSTRAINTS             += $(subst /cygdrive/c/,C:/, $(shell find $(ABS_TOP)/xdc -type f -name "*.xdc"))
TOP                     ?= riscv
VCS                     := vcs -full64 -cpp g++-11 -cc gcc-11 -LDFLAGS -Wl,--no-as-needed 
VCS_OPTS                := -notice -line +lint=all,noVCDE,noNS,noSVA-UA -sverilog -timescale=1ns/10ps -debug_acc+pp+f+fn+dmptf -debug_region+cell+encrypt
VCS_VERDI               := vcs -full64 -cpp g++-11 -cc gcc-11 -LDFLAGS -Wl,--no-as-needed 
VCS_VERDI_OPTS          := -sverilog -kdb -lca -debug_access+all -fsdb +define+FSDB 
SIM_RTL                 := $(subst /cygdrive/c/,C:/, $(shell find $(ABS_TOP)/sim -type f -name "*.v"))


sim/%.tb: sim/%.v $(RTL)
	cd sim; \
	$(VCS) $(VCS_OPTS) -o $*.tb $(RTL) $*.v -top $*

sim/%.fsdb: 
	cd sim; \
	$(VCS_VERDI) $(VCS_VERDI_OPTS) $(RTL) $*.v 

verdi:
	cd sim; \
	./simv -gui=verdi

build/target.tcl: $(RTL) $(CONSTRAINTS)
	mkdir -p build
	printf "" > $@
	echo "set ABS_TOP                        $(ABS_TOP)" >> $@
	echo "set TOP                            $(TOP)" >> $@
	echo "set FPGA_PART                      $(FPGA_PART)" >> $@
	echo "set_param general.maxThreads       4" >> $@
	echo "set_param general.maxBackupLogs    0" >> $@
	echo "set RTL { $(RTL) }" >> $@
	echo "set CONSTRAINTS { $(CONSTRAINTS) }" >> $@
setup: build/target.tcl

elaborate: build/target.tcl $(SCRIPTS)/elaborate.tcl
	mkdir -p ./build
	cd ./build; \
	$(VIVADO) $(VIVADO_OPTS) -source $(SCRIPTS)/elaborate.tcl |& tee elaborate.log

build/synth/$(TOP).dcp: build/target.tcl $(SCRIPTS)/synth.tcl
	mkdir -p ./build/synth/
	cd ./build/synth/; \
	$(VIVADO) $(VIVADO_OPTS) -source $(SCRIPTS)/synth.tcl |& tee synth.log

synth: build/synth/$(TOP).dcp

build/impl/$(TOP).bit: build/synth/$(TOP).dcp $(SCRIPTS)/impl.tcl
	mkdir -p ./build/impl/
	cd ./build/impl; \
	$(VIVADO) $(VIVADO_OPTS) -source $(SCRIPTS)/impl.tcl |& tee impl.log

impl: build/impl/$(TOP).bit
all: build/impl/$(TOP).bit

program: build/impl/$(TOP).bit $(SCRIPTS)/program.tcl
	cd build/impl; \
	$(VIVADO) $(VIVADO_OPTS) -source $(SCRIPTS)/program.tcl

program-force:
	cd build/impl; \
	$(VIVADO) $(VIVADO_OPTS) -source $(SCRIPTS)/program.tcl

vivado: build
	cd build; \
	nohup $(VIVADO) >& /dev/null &


clean:
	-rm -rf ./build
	-rm -f *.daidir
	-rm -f sim/output.txt
	-rm -f sim/*.tb
	-rm -rf sim/*.daidir
	-rm -rf sim/csrc
	-rm -f sim/ucli.key
	-rm -f sim/*.vpd
	-rm -f sim/*.vcd
	-rm -f sim/*.tbi
	-rm -f sim/*.fst
	-rm -f sim/*.jou
	-rm -f sim/*.log
	-rm -f sim/*.out
	-rm -f *.vpd
	-rm -rf verdiLog
	-rm -f sim/*.fsdb
	-rm -f sim/*rc
	-rm -f sim/*.conf
	-rm -f sim/simv
	-rm -rf sim/verdiLog
	-rm -f ucli.key
	-rm -rf DVEfiles
	-rm -f *.key
	-rm -f *.vpd
	-rm -rf xsim.dir
	-rm -f xvlog.log
	-rm -f xvlog.pb


.PHONY: setup synth impl program program-force vivado all clean %.tb
.PRECIOUS: sim/%.tb sim/%.tbi sim/%.fst sim/%.vpd