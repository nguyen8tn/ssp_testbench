// SPI FIFO Test
`ifndef SPI_FIFO_TEST_SV
`define SPI_FIFO_TEST_SV

class spi_fifo_test extends spi_base_test;
  
  // UVM Factory registration
  `uvm_component_utils(spi_fifo_test)
  
  // Constructor
  function new(string name = "spi_fifo_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    spi_fifo_test_seq seq;
    
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting FIFO test", UVM_LOW)
    
    // Create and start sequence
    seq = spi_fifo_test_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    // Wait for some time
    #20us;
    
    `uvm_info(get_type_name(), "FIFO test completed", UVM_LOW)
    
    phase.drop_objection(this);
  endtask
  
endclass : spi_fifo_test

`endif // SPI_FIFO_TEST_SV
