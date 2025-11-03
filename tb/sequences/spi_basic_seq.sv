// SPI Basic Test Sequence
`ifndef SPI_BASIC_SEQ_SV
`define SPI_BASIC_SEQ_SV

class spi_basic_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(spi_basic_seq)
  
  // Number of transfers
  rand int num_transfers;
  
  constraint num_transfers_c {
    num_transfers inside {[1:10]};
  }
  
  // Constructor
  function new(string name = "spi_basic_seq");
    super.new(name);
  endfunction
  
  // Main body task
  task body();
    logic [15:0] write_data;
    logic [15:0] read_data;
    logic tfe, tnf, rne, rff, bsy;
    
    `uvm_info(get_type_name(), $sformatf("Starting basic SPI sequence with %0d transfers", num_transfers), UVM_LOW)
    
    // Configure SPI
    configure_spi(.data_size(16), .clock_rate(2));
    
    // Wait a bit after configuration
    #1us;
    
    // Perform transfers
    for (int i = 0; i < num_transfers; i++) begin
      write_data = $urandom_range(0, 16'hFFFF);
      
      // Wait for TX FIFO to be not full
      do begin
        check_status(tfe, tnf, rne, rff, bsy);
        if (!tnf) #100ns;
      end while (!tnf);
      
      // Write data
      `uvm_info(get_type_name(), $sformatf("Transfer %0d: Writing 0x%0h", i, write_data), UVM_LOW)
      write_spi_data(write_data);
      
      // Small delay between transfers
      #500ns;
    end
    
    // Wait for all transfers to complete
    wait_for_idle();
    
    `uvm_info(get_type_name(), "Basic SPI sequence completed", UVM_LOW)
  endtask
  
endclass : spi_basic_seq

`endif // SPI_BASIC_SEQ_SV
