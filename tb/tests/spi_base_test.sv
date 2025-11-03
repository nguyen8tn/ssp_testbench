// SPI Base Test
`ifndef SPI_BASE_TEST_SV
`define SPI_BASE_TEST_SV

class spi_base_test extends uvm_test;
  
  // Environment handle
  spi_env env;
  
  // UVM Factory registration
  `uvm_component_utils(spi_base_test)
  
  // Constructor
  function new(string name = "spi_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Create environment
    env = spi_env::type_id::create("env", this);
  endfunction
  
  // End of elaboration phase
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    
    // Print topology
    uvm_top.print_topology();
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    // Base test does nothing, derived tests will implement specific scenarios
    `uvm_info(get_type_name(), "Starting base test", UVM_LOW)
  endtask
  
  // Report phase
  function void report_phase(uvm_phase phase);
    uvm_report_server svr;
    super.report_phase(phase);
    
    svr = uvm_report_server::get_server();
    
    if (svr.get_severity_count(UVM_FATAL) + svr.get_severity_count(UVM_ERROR) > 0) begin
      `uvm_info(get_type_name(), "*** TEST FAILED ***", UVM_NONE)
    end else begin
      `uvm_info(get_type_name(), "*** TEST PASSED ***", UVM_NONE)
    end
  endfunction
  
endclass : spi_base_test

`endif // SPI_BASE_TEST_SV
