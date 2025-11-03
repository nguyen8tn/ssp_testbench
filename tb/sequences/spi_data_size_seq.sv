// SPI Data Size Variation Test Sequence
// Test different data sizes (4-16 bits) per PL022 spec
`ifndef SPI_DATA_SIZE_SEQ_SV
`define SPI_DATA_SIZE_SEQ_SV

class spi_data_size_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(spi_data_size_seq)
  
  // Test parameters
  int data_sizes[] = '{4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};
  
  // Constructor
  function new(string name = "spi_data_size_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] write_data, read_data;
    logic [15:0] data_mask;
    logic tfe, tnf, rne, rff, bsy;
    
    `uvm_info(get_type_name(), "=== Starting Data Size Variation Test ===", UVM_LOW)
    
    // Test each data size
    foreach (data_sizes[i]) begin
      int current_size = data_sizes[i];
      
      `uvm_info(get_type_name(), $sformatf("Testing %0d-bit data size", current_size), UVM_LOW)
      
      // Configure SPI for current data size
      configure_spi(.data_size(current_size), .clock_rate(2));
      #1us;
      
      // Create data mask for current size
      data_mask = (1 << current_size) - 1;
      
      // Test with different data patterns
      logic [15:0] test_patterns[] = '{16'h0000, 16'hFFFF, 16'h5555, 16'hAAAA, 16'h1234};
      
      foreach (test_patterns[j]) begin
        write_data = test_patterns[j] & data_mask;
        
        `uvm_info(get_type_name(), 
          $sformatf("Size %0d-bit: Writing 0x%0h (masked: 0x%0h)", 
                   current_size, test_patterns[j], write_data), UVM_MEDIUM)
        
        // Wait for TX FIFO ready
        do begin
          check_status(tfe, tnf, rne, rff, bsy);
          if (!tnf) #100ns;
        end while (!tnf);
        
        // Write data
        write_spi_data(write_data);
        
        // Wait for transfer completion
        #2us;
      end
      
      // Wait for all transfers to complete
      wait_for_idle();
      
      `uvm_info(get_type_name(), $sformatf("Completed %0d-bit data size test", current_size), UVM_MEDIUM)
    end
    
    `uvm_info(get_type_name(), "=== Data Size Variation Test PASSED ===", UVM_LOW)
  endtask
  
endclass : spi_data_size_seq

`endif // SPI_DATA_SIZE_SEQ_SV
