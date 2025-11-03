// SPI Data Size Variation Test
// Test ID: data_size_variation_test
// Priority: High
// Type: Directed
// Coverage: Data size 4-16 bits per PL022 spec
`ifndef SPI_DATA_SIZE_TEST_SV
`define SPI_DATA_SIZE_TEST_SV

class spi_data_size_test extends spi_base_test;
  
  // UVM Factory registration
  `uvm_component_utils(spi_data_size_test)
  
  // Constructor
  function new(string name = "spi_data_size_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    spi_data_size_seq data_size_seq;
    
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting SPI Data Size Variation Test", UVM_LOW)
    `uvm_info(get_type_name(), "Test Case: Data Size 4-16 bits", UVM_LOW)
    `uvm_info(get_type_name(), "Objective: Verify all supported data sizes", UVM_LOW)
    
    // Create and start the data size sequence
    data_size_seq = spi_data_size_seq::type_id::create("data_size_seq");
    data_size_seq.start(env.apb_agt.sequencer);
    
    #100ns;
    
    `uvm_info(get_type_name(), "SPI Data Size Variation Test completed", UVM_LOW)
    
    phase.drop_objection(this);
  endtask
  
endclass : spi_data_size_test

`endif // SPI_DATA_SIZE_TEST_SV
