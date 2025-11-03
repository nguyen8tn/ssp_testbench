# Makefile for SPI UVM Testbench

# Simulator selection (questa, vcs, xcelium)
SIM ?= questa

# Test selection
TEST ?= spi_basic_test

# Verbosity
VERBOSITY ?= UVM_MEDIUM

# Simulation time
SIM_TIME ?= 1ms

# Common directories
TB_DIR = ../tb
RTL_DIR = ../rtl
SIM_DIR = .

# File list
FLIST = filelist.f

#==============================================================================
# Questa/ModelSim specific settings
#==============================================================================
ifeq ($(SIM),questa)
  COMP = vlog
  COMP_OPTS = -sv +acc -timescale=1ns/1ps
  COMP_OPTS += +incdir+$(UVM_HOME)/src
  COMP_OPTS += $(UVM_HOME)/src/uvm_pkg.sv
  
  SIM_EXEC = vsim
  SIM_OPTS = -c -do "run -all; quit -f"
  SIM_OPTS += +UVM_TESTNAME=$(TEST)
  SIM_OPTS += +UVM_VERBOSITY=$(VERBOSITY)
  SIM_OPTS += -sv_seed random
  
  WORK_LIB = work
endif

#==============================================================================
# VCS specific settings
#==============================================================================
ifeq ($(SIM),vcs)
  COMP = vcs
  COMP_OPTS = -sverilog -ntb_opts uvm
  COMP_OPTS += -timescale=1ns/1ps
  COMP_OPTS += -debug_access+all
  COMP_OPTS += -full64
  
  SIM_EXEC = ./simv
  SIM_OPTS = +UVM_TESTNAME=$(TEST)
  SIM_OPTS += +UVM_VERBOSITY=$(VERBOSITY)
  SIM_OPTS += -l simv.log
endif

#==============================================================================
# Xcelium specific settings
#==============================================================================
ifeq ($(SIM),xcelium)
  COMP = xrun
  COMP_OPTS = -uvm
  COMP_OPTS += -sv
  COMP_OPTS += -timescale 1ns/1ps
  COMP_OPTS += -access +rwc
  
  SIM_OPTS = +UVM_TESTNAME=$(TEST)
  SIM_OPTS += +UVM_VERBOSITY=$(VERBOSITY)
  SIM_OPTS += -input xcelium.tcl
endif

#==============================================================================
# Targets
#==============================================================================

.PHONY: all compile sim run clean help

all: compile

compile:
	@echo "Compiling testbench with $(SIM)..."
ifeq ($(SIM),questa)
	@if [ ! -d $(WORK_LIB) ]; then vlib $(WORK_LIB); fi
	@vmap work $(WORK_LIB)
	$(COMP) $(COMP_OPTS) -f $(FLIST)
else ifeq ($(SIM),vcs)
	$(COMP) $(COMP_OPTS) -f $(FLIST) -o simv
else ifeq ($(SIM),xcelium)
	@echo "For Xcelium, use 'make run' to compile and run"
endif
	@echo "Compilation complete"

sim: compile
	@echo "Running simulation with test: $(TEST)"
ifeq ($(SIM),questa)
	$(SIM_EXEC) $(SIM_OPTS) tb_top
else ifeq ($(SIM),vcs)
	$(SIM_EXEC) $(SIM_OPTS)
else ifeq ($(SIM),xcelium)
	$(COMP) $(COMP_OPTS) -f $(FLIST) $(SIM_OPTS)
endif

run: sim

# Run specific tests
basic_test:
	$(MAKE) run TEST=spi_basic_test

fifo_test:
	$(MAKE) run TEST=spi_fifo_test

random_test:
	$(MAKE) run TEST=spi_random_test

# Run all tests
regression:
	@echo "Running regression tests..."
	$(MAKE) run TEST=spi_basic_test
	$(MAKE) run TEST=spi_fifo_test
	$(MAKE) run TEST=spi_random_test
	@echo "Regression complete"

# Clean simulation files
clean:
	@echo "Cleaning simulation files..."
	rm -rf work
	rm -rf simv*
	rm -rf csrc
	rm -rf *.log
	rm -rf *.vcd
	rm -rf *.vpd
	rm -rf DVEfiles
	rm -rf ucli.key
	rm -rf *.fsdb
	rm -rf verdiLog
	rm -rf novas*
	rm -rf transcript
	rm -rf xcelium.d
	rm -rf INCA_libs
	@echo "Clean complete"

# Display help
help:
	@echo "SPI UVM Testbench Makefile"
	@echo "=========================="
	@echo ""
	@echo "Targets:"
	@echo "  make compile       - Compile the testbench"
	@echo "  make sim          - Compile and run simulation"
	@echo "  make run          - Same as sim"
	@echo "  make basic_test   - Run basic test"
	@echo "  make fifo_test    - Run FIFO test"
	@echo "  make random_test  - Run random test"
	@echo "  make regression   - Run all tests"
	@echo "  make clean        - Clean simulation files"
	@echo "  make help         - Display this help"
	@echo ""
	@echo "Options:"
	@echo "  SIM=<simulator>   - Select simulator (questa/vcs/xcelium)"
	@echo "  TEST=<test_name>  - Select test to run"
	@echo "  VERBOSITY=<level> - UVM verbosity (UVM_LOW/MEDIUM/HIGH/DEBUG)"
	@echo ""
	@echo "Examples:"
	@echo "  make compile SIM=questa"
	@echo "  make run TEST=spi_basic_test VERBOSITY=UVM_HIGH"
	@echo "  make regression SIM=vcs"
