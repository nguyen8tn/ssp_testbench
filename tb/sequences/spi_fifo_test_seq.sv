// SPI FIFO Test Sequence
`ifndef SPI_FIFO_TEST_SEQ_SV
`define SPI_FIFO_TEST_SEQ_SV

class spi_fifo_test_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(spi_fifo_test_seq)
  
  // Constructor
  function new(string name = "spi_fifo_test_seq");
    super.new(name);
  endfunction
  
  // Main body task
  task body();
    logic [15:0] write_data;
    logic tfe, tnf, rne, rff, bsy;
    
    `uvm_info(get_type_name(), "Starting FIFO test sequence", UVM_LOW)
    
    // Configure SPI
    configure_spi(.data_size(16), .clock_rate(2));
    #1us;
    
    // Test: Fill TX FIFO
    `uvm_info(get_type_name(), "Test 1: Filling TX FIFO", UVM_LOW)
    for (int i = 0; i < 8; i++) begin  // FIFO is 8 deep
      write_data = 16'hA000 + i;
      write_spi_data(write_data);
      `uvm_info(get_type_name(), $sformatf("Wrote 0x%0h to FIFO", write_data), UVM_MEDIUM)
      #100ns;
    end
    
    // Check TX FIFO full status
    check_status(tfe, tnf, rne, rff, bsy);
    if (!tnf) begin
      `uvm_info(get_type_name(), "PASS: TX FIFO is full", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), "FAIL: TX FIFO should be full")
    end
    
    // Wait for transfers to complete
    wait_for_idle();
    
    // Check TX FIFO empty status
    check_status(tfe, tnf, rne, rff, bsy);
    if (tfe) begin
      `uvm_info(get_type_name(), "PASS: TX FIFO is empty after transfer", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), "FAIL: TX FIFO should be empty")
    end
    
    `uvm_info(get_type_name(), "FIFO test sequence completed", UVM_LOW)
  endtask
  
endclass : spi_fifo_test_seq

`endif // SPI_FIFO_TEST_SEQ_SV
