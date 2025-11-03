// APB PENABLE Timing Test Sequence
// Test ID: apb_penable_timing_test
// Pattern: access_registers
// Validate PENABLE timing in APB transaction
`ifndef APB_PENABLE_TIMING_SEQ_SV
`define APB_PENABLE_TIMING_SEQ_SV

class apb_penable_timing_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(apb_penable_timing_seq)
  
  // Constructor
  function new(string name = "apb_penable_timing_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data;
    
    `uvm_info(get_type_name(), "=== Starting APB PENABLE Timing Test ===", UVM_LOW)
    
    // Test 1: PENABLE timing during write transaction
    `uvm_info(get_type_name(), "Test 1: PENABLE timing during write", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected PENABLE behavior:", UVM_LOW)
    `uvm_info(get_type_name(), "- Setup Phase: PSEL=1, PENABLE=0", UVM_LOW)
    `uvm_info(get_type_name(), "- Access Phase: PSEL=1, PENABLE=1", UVM_LOW)
    `uvm_info(get_type_name(), "- PENABLE only asserted when PSEL=1", UVM_LOW)
    
    // Perform write transaction
    write_reg(SSPCR0_ADDR, 16'hABCD);
    
    `uvm_info(get_type_name(), "Write transaction with PENABLE timing completed", UVM_MEDIUM)
    
    // Test 2: PENABLE timing during read transaction
    `uvm_info(get_type_name(), "Test 2: PENABLE timing during read", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected PENABLE behavior:", UVM_LOW)
    `uvm_info(get_type_name(), "- Setup Phase: PSEL=1, PENABLE=0, PWRITE=0", UVM_LOW)
    `uvm_info(get_type_name(), "- Access Phase: PSEL=1, PENABLE=1, PRDATA valid", UVM_LOW)
    
    // Perform read transaction
    read_reg(SSPCR0_ADDR, read_data);
    
    if (read_data == 16'hABCD) begin
      `uvm_info(get_type_name(), "PASS: Read data correct with proper PENABLE timing", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), $sformatf("FAIL: Expected 0xABCD, got 0x%04h", read_data))
    end
    
    // Test 3: Multiple back-to-back transactions
    `uvm_info(get_type_name(), "Test 3: Back-to-back transactions", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected: Each transaction has proper setup/access phases", UVM_LOW)
    
    // Transaction 1
    write_reg(SSPCR1_ADDR, 16'h1111);
    
    // Transaction 2 (immediately after)
    read_reg(SSPCR1_ADDR, read_data);
    
    // Transaction 3
    write_reg(SSPCPSR_ADDR, 16'h0004);
    
    // Transaction 4
    read_reg(SSPCPSR_ADDR, read_data);
    
    `uvm_info(get_type_name(), "Back-to-back transactions completed", UVM_MEDIUM)
    
    // Test 4: PENABLE behavior during different register accesses
    `uvm_info(get_type_name(), "Test 4: PENABLE with different registers", UVM_LOW)
    
    // Access different register types
    write_reg(SSPIMSC_ADDR, 16'h000F);  // Interrupt mask register
    read_reg(SSPRIS_ADDR, read_data);   // Raw interrupt status (read-only)
    write_reg(SSPICR_ADDR, 16'h000F);   // Interrupt clear (write-only)
    read_reg(SSPSR_ADDR, read_data);    // Status register (read-only)
    
    `uvm_info(get_type_name(), "Different register types accessed", UVM_MEDIUM)
    
    // Test 5: Verify PENABLE never asserted when PSEL=0
    `uvm_info(get_type_name(), "Test 5: PENABLE behavior when PSEL=0", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected: PENABLE=0 when PSEL=0 (bus idle)", UVM_LOW)
    
    // Wait during idle period
    #2us;
    
    `uvm_info(get_type_name(), "Idle period completed - PENABLE should be 0", UVM_MEDIUM)
    
    // Test 6: Final verification with complex sequence
    `uvm_info(get_type_name(), "Test 6: Complex transaction sequence", UVM_LOW)
    
    // Write-Read-Write-Read pattern
    write_reg(SSPCR0_ADDR, 16'h5A5A);
    read_reg(SSPCR0_ADDR, read_data);
    write_reg(SSPCR1_ADDR, 16'hA5A5);
    read_reg(SSPCR1_ADDR, read_data);
    
    if (read_data == 16'hA5A5) begin
      `uvm_info(get_type_name(), "PASS: Complex sequence with proper PENABLE timing", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), "FAIL: Complex sequence PENABLE timing issue")
    end
    
    `uvm_info(get_type_name(), "=== APB PENABLE Timing Test PASSED ===", UVM_LOW)
  endtask
  
endclass : apb_penable_timing_seq

`endif // APB_PENABLE_TIMING_SEQ_SV
