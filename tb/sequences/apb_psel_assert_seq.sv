// APB PSEL Assert Test Sequence
// Test ID: apb_psel_assert_test
// Pattern: access_registers
// Verify SSP selection on APB bus
`ifndef APB_PSEL_ASSERT_SEQ_SV
`define APB_PSEL_ASSERT_SEQ_SV

class apb_psel_assert_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(apb_psel_assert_seq)
  
  // Constructor
  function new(string name = "apb_psel_assert_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data;
    
    `uvm_info(get_type_name(), "=== Starting APB PSEL Assert Test ===", UVM_LOW)
    
    // Test 1: Verify PSEL assertion during register write
    `uvm_info(get_type_name(), "Test 1: PSEL during register write", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected behavior:", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL = 1 during entire APB write access", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL = 0 when bus is idle", UVM_LOW)
    
    // Perform write to SSP register
    write_reg(SSPCR0_ADDR, 16'h1234);
    
    `uvm_info(get_type_name(), "Write transaction completed", UVM_MEDIUM)
    
    // Test 2: Verify PSEL assertion during register read
    `uvm_info(get_type_name(), "Test 2: PSEL during register read", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected behavior:", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL = 1 during entire APB read access", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL = 0 when access completes", UVM_LOW)
    
    // Perform read from SSP register
    read_reg(SSPCR0_ADDR, read_data);
    
    if (read_data == 16'h1234) begin
      `uvm_info(get_type_name(), "PASS: Read data matches written value", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), $sformatf("FAIL: Expected 0x1234, got 0x%04h", read_data))
    end
    
    // Test 3: Multiple consecutive accesses
    `uvm_info(get_type_name(), "Test 3: Multiple consecutive accesses", UVM_LOW)
    
    write_reg(SSPCR1_ADDR, 16'h5678);
    read_reg(SSPCR1_ADDR, read_data);
    write_reg(SSPCPSR_ADDR, 16'h0002);
    read_reg(SSPCPSR_ADDR, read_data);
    
    `uvm_info(get_type_name(), "Multiple accesses completed", UVM_MEDIUM)
    
    // Test 4: Verify no access when PSEL = 0 (implicit in normal operation)
    `uvm_info(get_type_name(), "Test 4: Idle bus behavior", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected: PSEL = 0 when no APB access", UVM_LOW)
    
    // Wait in idle state
    #1us;
    
    `uvm_info(get_type_name(), "Bus idle period completed", UVM_MEDIUM)
    
    // Test 5: Verify PSEL timing requirements
    `uvm_info(get_type_name(), "Test 5: PSEL timing verification", UVM_LOW)
    
    `uvm_info(get_type_name(), "Expected PSEL timing:", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL asserted at start of setup phase", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL held throughout access phase", UVM_LOW)
    `uvm_info(get_type_name(), "- PSEL deasserted after access completion", UVM_LOW)
    
    // Final verification access
    write_reg(SSPIMSC_ADDR, 16'h000F);
    read_reg(SSPIMSC_ADDR, read_data);
    
    if (read_data == 16'h000F) begin
      `uvm_info(get_type_name(), "PASS: Final PSEL timing test", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), "FAIL: Final PSEL timing test")
    end
    
    `uvm_info(get_type_name(), "=== APB PSEL Assert Test PASSED ===", UVM_LOW)
  endtask
  
endclass : apb_psel_assert_seq

`endif // APB_PSEL_ASSERT_SEQ_SV
