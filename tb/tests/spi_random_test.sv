// SPI Random Test
`ifndef SPI_RANDOM_TEST_SV
`define SPI_RANDOM_TEST_SV

class spi_random_test extends spi_base_test;
  
  // UVM Factory registration
  `uvm_component_utils(spi_random_test)
  
  // Constructor
  function new(string name = "spi_random_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    spi_basic_seq seq;
    int num_sequences;
    
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting random test", UVM_LOW)
    
    num_sequences = $urandom_range(3, 10);
    
    // Run multiple random sequences
    for (int i = 0; i < num_sequences; i++) begin
      seq = spi_basic_seq::type_id::create($sformatf("seq_%0d", i));
      
      // Randomize number of transfers
      if (!seq.randomize() with {num_transfers inside {[1:8]};}) begin
        `uvm_error(get_type_name(), "Sequence randomization failed")
      end
      
      `uvm_info(get_type_name(), $sformatf("Running sequence %0d with %0d transfers", 
                i, seq.num_transfers), UVM_LOW)
      
      seq.start(env.apb_agt.sequencer);
      
      // Random delay between sequences
      #($urandom_range(1, 5) * 1us);
    end
    
    // Final wait
    #10us;
    
    `uvm_info(get_type_name(), "Random test completed", UVM_LOW)
    
    phase.drop_objection(this);
  endtask
  
endclass : spi_random_test

`endif // SPI_RANDOM_TEST_SV
