// File list for SPI UVM Testbench compilation

// UVM library (adjust path based on your simulator)
// For Questa/ModelSim:
// +incdir+$UVM_HOME/src
// $UVM_HOME/src/uvm_pkg.sv

// For VCS:
// -ntb_opts uvm

// For Xcelium:
// -uvm

// Timescale
+timescale+1ns/1ps

// Include directories
+incdir+../tb/includes
+incdir+../tb/agents/apb
+incdir+../tb/agents/spi
+incdir+../tb/env
+incdir+../tb/sequences
+incdir+../tb/tests

// Interface files
../tb/interfaces/apb_if.sv
../tb/interfaces/spi_if.sv

// Agent packages
../tb/agents/apb/apb_pkg.sv
../tb/agents/spi/spi_pkg.sv

// Testbench package
../tb/spi_tb_pkg.sv

// RTL files
// Dummy behavioral model for testing (replace with your actual RTL)
../rtl/spi_controller_dummy.sv
// ../rtl/spi_controller.sv  // Your actual RTL here

// Top level
../tb/top/tb_top.sv
