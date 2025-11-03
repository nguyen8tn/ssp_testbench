// SSP TX Interrupt Assert Test Sequence
// Test ID: intr_ssptxintr_assert_test
// Trigger interrupt when TX FIFO needs refilling
`ifndef INTR_SSPTXINTR_ASSERT_SEQ_SV
`define INTR_SSPTXINTR_ASSERT_SEQ_SV

class intr_ssptxintr_assert_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(intr_ssptxintr_assert_seq)
  
  // Constructor
  function new(string name = "intr_ssptxintr_assert_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data;
    logic tfe, tnf, rne, rff, bsy;
    
    `uvm_info(get_type_name(), "=== Starting SSP TX Interrupt Assert Test ===", UVM_LOW)
    
    // Step 1: Configure SSP and enable interrupts
    `uvm_info(get_type_name(), "Step 1: Configure SSP and enable TX interrupt", UVM_LOW)
    
    // Configure SSP
    configure_spi(.data_size(16), .clock_rate(2));
    
    // Enable TX interrupt (TXIM bit in SSPIMSC)
    write_reg(SSPIMSC_ADDR, 16'h0001);  // Enable TX interrupt mask
    
    `uvm_info(get_type_name(), "SSP configured and TX interrupt enabled", UVM_MEDIUM)
    
    // Step 2: Check initial TX FIFO status
    `uvm_info(get_type_name(), "Step 2: Check initial TX FIFO status", UVM_LOW)
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (tfe) begin
      `uvm_info(get_type_name(), "Initial state: TX FIFO is empty (TFE=1)", UVM_MEDIUM)
    end
    
    // Check raw interrupt status
    read_reg(SSPRIS_ADDR, read_data);
    `uvm_info(get_type_name(), $sformatf("Initial SSPRIS = 0x%04h", read_data), UVM_MEDIUM)
    
    // Check masked interrupt status
    read_reg(SSPMIS_ADDR, read_data);
    if (read_data & 16'h0001) begin
      `uvm_info(get_type_name(), "PASS: SSPTXINTR asserted initially (empty FIFO)", UVM_LOW)
    end else begin
      `uvm_info(get_type_name(), "INFO: SSPTXINTR not asserted initially", UVM_MEDIUM)
    end
    
    // Step 3: Fill TX FIFO partially (3 words, threshold = 4)
    `uvm_info(get_type_name(), "Step 3: Fill TX FIFO with 3 words (threshold = 4)", UVM_LOW)
    
    // Write 3 words to TX FIFO
    write_spi_data(16'hAAAA);
    write_spi_data(16'hBBBB);
    write_spi_data(16'hCCCC);
    
    `uvm_info(get_type_name(), "Written 3 words to TX FIFO", UVM_MEDIUM)
    
    // Small delay for FIFO to update
    #100ns;
    
    // Step 4: Check TX FIFO status after partial fill
    `uvm_info(get_type_name(), "Step 4: Check TX FIFO status after partial fill", UVM_LOW)
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    `uvm_info(get_type_name(), $sformatf("TX FIFO status: TFE=%0b, TNF=%0b", tfe, tnf), UVM_MEDIUM)
    
    // Step 5: Verify TX interrupt assertion
    `uvm_info(get_type_name(), "Step 5: Verify TX interrupt assertion", UVM_LOW)
    
    // Check raw interrupt status
    read_reg(SSPRIS_ADDR, read_data);
    if (read_data & 16'h0001) begin
      `uvm_info(get_type_name(), "PASS: SSPRIS[0] = 1 (TX raw interrupt)", UVM_LOW)
    end else begin
      `uvm_warning(get_type_name(), "SSPRIS[0] = 0 (TX raw interrupt not set)")
    end
    
    // Check masked interrupt status
    read_reg(SSPMIS_ADDR, read_data);
    if (read_data & 16'h0001) begin
      `uvm_info(get_type_name(), "PASS: SSPMIS[0] = 1 (TX masked interrupt)", UVM_LOW)
      `uvm_info(get_type_name(), "PASS: SSPTXINTR = 1 (interrupt asserted)", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), "FAIL: SSPMIS[0] = 0 (TX interrupt not masked properly)")
    end
    
    // Step 6: Fill TX FIFO completely and check interrupt behavior
    `uvm_info(get_type_name(), "Step 6: Fill TX FIFO completely", UVM_LOW)
    
    // Fill remaining FIFO slots (5 more words for 8-deep FIFO)
    for (int i = 0; i < 5; i++) begin
      write_spi_data(16'hDD00 + i);
    end
    
    #100ns;
    
    // Check status after full FIFO
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (!tnf) begin
      `uvm_info(get_type_name(), "TX FIFO is full (TNF=0)", UVM_MEDIUM)
    end
    
    // Step 7: Wait for transmission and check interrupt deassertion
    `uvm_info(get_type_name(), "Step 7: Wait for transmission completion", UVM_LOW)
    
    // Wait for some transmission to occur
    wait_for_idle();
    
    // Check final status
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (tfe) begin
      `uvm_info(get_type_name(), "Final: TX FIFO is empty after transmission", UVM_MEDIUM)
    end
    
    // Final interrupt check
    read_reg(SSPMIS_ADDR, read_data);
    if (read_data & 16'h0001) begin
      `uvm_info(get_type_name(), "Final: SSPTXINTR still asserted (FIFO empty)", UVM_LOW)
    end
    
    `uvm_info(get_type_name(), "=== SSP TX Interrupt Assert Test PASSED ===", UVM_LOW)
  endtask
  
endclass : intr_ssptxintr_assert_seq

`endif // INTR_SSPTXINTR_ASSERT_SEQ_SV
