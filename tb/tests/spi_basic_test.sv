// SPI Basic Test
`ifndef SPI_BASIC_TEST_SV
`define SPI_BASIC_TEST_SV

class spi_basic_test extends spi_base_test;
  
  // UVM Factory registration
  `uvm_component_utils(spi_basic_test)
  
  // Constructor
  function new(string name = "spi_basic_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    spi_basic_seq seq;
    
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting basic test", UVM_LOW)
    
    // Create and start sequence
    seq = spi_basic_seq::type_id::create("seq");
    seq.num_transfers = 5;
    seq.start(env.apb_agt.sequencer);
    
    // Wait for some time
    #10us;
    
    `uvm_info(get_type_name(), "Basic test completed", UVM_LOW)
    
    phase.drop_objection(this);
  endtask
  
endclass : spi_basic_test

`endif // SPI_BASIC_TEST_SV
