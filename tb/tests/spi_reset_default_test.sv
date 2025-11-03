// SPI Reset Default Value Test
// Test ID: default_value_register_test
// Priority: High
// Type: Directed
// Coverage: ICT (Initial Condition Test)
// Version: 20250101
// Description: Verify reset state per TRM 3.3
`ifndef SPI_RESET_DEFAULT_TEST_SV
`define SPI_RESET_DEFAULT_TEST_SV

class spi_reset_default_test extends spi_base_test;
  
  // UVM Factory registration
  `uvm_component_utils(spi_reset_default_test)
  
  // Constructor
  function new(string name = "spi_reset_default_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Set sequence for APB agent
    uvm_config_db#(uvm_object_wrapper)::set(this, 
                                           "env.apb_agt.sequencer.run_phase", 
                                           "default_sequence", 
                                           spi_reset_default_seq::type_id::get());
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    spi_reset_default_seq reset_seq;
    
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting SPI Reset Default Value Test", UVM_LOW)
    `uvm_info(get_type_name(), "Test Case: 1.1 Read default value", UVM_LOW)
    `uvm_info(get_type_name(), "Objective: Verify reset state per TRM 3.3", UVM_LOW)
    
    // Create and start the reset default sequence
    reset_seq = spi_reset_default_seq::type_id::create("reset_seq");
    reset_seq.start(env.apb_agt.sequencer);
    
    // Additional verification delay
    #100ns;
    
    `uvm_info(get_type_name(), "SPI Reset Default Value Test completed", UVM_LOW)
    
    phase.drop_objection(this);
  endtask
  
  // Report phase - enhanced reporting for this specific test
  function void report_phase(uvm_phase phase);
    uvm_report_server svr;
    super.report_phase(phase);
    
    svr = uvm_report_server::get_server();
    
    `uvm_info(get_type_name(), "=== TEST CASE SUMMARY ===", UVM_NONE)
    `uvm_info(get_type_name(), "Test ID: default_value_register_test", UVM_NONE)
    `uvm_info(get_type_name(), "Priority: High", UVM_NONE)
    `uvm_info(get_type_name(), "Type: Directed", UVM_NONE)
    `uvm_info(get_type_name(), "Coverage: ICT (Initial Condition Test)", UVM_NONE)
    `uvm_info(get_type_name(), "Version: 20250101", UVM_NONE)
    `uvm_info(get_type_name(), "Objective: Verify reset state per TRM 3.3", UVM_NONE)
    
    if (svr.get_severity_count(UVM_FATAL) + svr.get_severity_count(UVM_ERROR) > 0) begin
      `uvm_info(get_type_name(), "*** RESET DEFAULT VALUE TEST FAILED ***", UVM_NONE)
      `uvm_info(get_type_name(), $sformatf("Errors: %0d, Fatals: %0d", 
                svr.get_severity_count(UVM_ERROR), 
                svr.get_severity_count(UVM_FATAL)), UVM_NONE)
    end else begin
      `uvm_info(get_type_name(), "*** RESET DEFAULT VALUE TEST PASSED ***", UVM_NONE)
      `uvm_info(get_type_name(), "All registers match expected reset values", UVM_NONE)
    end
    
    `uvm_info(get_type_name(), $sformatf("Warnings: %0d", 
              svr.get_severity_count(UVM_WARNING)), UVM_NONE)
    `uvm_info(get_type_name(), "=== END TEST SUMMARY ===", UVM_NONE)
  endfunction
  
endclass : spi_reset_default_test

`endif // SPI_RESET_DEFAULT_TEST_SV
