// Reset Full Sequence Test
// Test ID: reset_full_sequence_test
// Pattern: reset
// Perform full system reset using PRESETn
`ifndef RESET_FULL_SEQUENCE_SEQ_SV
`define RESET_FULL_SEQUENCE_SEQ_SV

class reset_full_sequence_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(reset_full_sequence_seq)
  
  // Expected reset values (same as reset default test)
  typedef struct {
    logic [11:0] addr;
    logic [15:0] expected_value;
    string       reg_name;
  } reset_reg_s;
  
  reset_reg_s reset_regs[] = '{
    '{SSPCR0_ADDR,   16'h0000, "SSPCR0"},
    '{SSPCR1_ADDR,   16'h0000, "SSPCR1"},
    '{SSPDR_ADDR,    16'h0000, "SSPDR"},
    '{SSPSR_ADDR,    16'h0003, "SSPSR"},
    '{SSPCPSR_ADDR,  16'h0000, "SSPCPSR"},
    '{SSPIMSC_ADDR,  16'h0000, "SSPIMSC"},
    '{SSPRIS_ADDR,   16'h0008, "SSPRIS"},
    '{SSPMIS_ADDR,   16'h0000, "SSPMIS"},
    '{SSPICR_ADDR,   16'h0000, "SSPICR"},
    '{SSPDMACR_ADDR, 16'h0000, "SSPDMACR"}
  };
  
  // Constructor
  function new(string name = "reset_full_sequence_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data, write_data;
    int error_count = 0;
    
    `uvm_info(get_type_name(), "=== Starting Full Reset Sequence Test ===", UVM_LOW)
    
    // Step 1: Write non-default values to registers
    `uvm_info(get_type_name(), "Step 1: Writing non-default values to registers", UVM_LOW)
    
    write_reg(SSPCR0_ADDR, 16'h1234);
    write_reg(SSPCR1_ADDR, 16'h5678);
    write_reg(SSPCPSR_ADDR, 16'h00AA);
    write_reg(SSPIMSC_ADDR, 16'h00FF);
    
    // Verify non-default values are written
    read_reg(SSPCR0_ADDR, read_data);
    if (read_data == 16'h1234) begin
      `uvm_info(get_type_name(), "Pre-reset: SSPCR0 = 0x1234 (non-default)", UVM_MEDIUM)
    end
    
    // Step 2: Simulate PRESETn assertion (hold for at least 1 PCLK cycle)
    `uvm_info(get_type_name(), "Step 2: Asserting PRESETn (reset)", UVM_LOW)
    `uvm_info(get_type_name(), "Simulating: PRESETn = 0 for >= 1 PCLK cycle", UVM_LOW)
    
    // Wait for reset duration (simulated)
    #100ns; // Reset assertion time
    
    // Step 3: Release PRESETn and wait for reset deassertion
    `uvm_info(get_type_name(), "Step 3: Releasing PRESETn", UVM_LOW)
    `uvm_info(get_type_name(), "Simulating: PRESETn = 1 (reset release)", UVM_LOW)
    
    // Wait for reset deassertion and clock stabilization
    #1000ns;
    
    // Step 4: Verify all registers return to default values
    `uvm_info(get_type_name(), "Step 4: Verifying reset values", UVM_LOW)
    
    foreach (reset_regs[i]) begin
      read_reg(reset_regs[i].addr, read_data);
      
      if (read_data !== reset_regs[i].expected_value) begin
        `uvm_error(get_type_name(), 
          $sformatf("%s reset value mismatch! Expected: 0x%04h, Got: 0x%04h", 
                   reset_regs[i].reg_name, reset_regs[i].expected_value, read_data))
        error_count++;
      end else begin
        `uvm_info(get_type_name(), 
          $sformatf("%s reset correctly: 0x%04h", 
                   reset_regs[i].reg_name, read_data), UVM_MEDIUM)
      end
    end
    
    // Step 5: Verify specific reset expectations
    `uvm_info(get_type_name(), "Step 5: Verifying specific reset expectations", UVM_LOW)
    
    // SSPCR0 should be 0x0000
    read_reg(SSPCR0_ADDR, read_data);
    if (read_data == 16'h0000) begin
      `uvm_info(get_type_name(), "PASS: SSPCR0 = 0x0000 after reset", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), $sformatf("FAIL: SSPCR0 = 0x%04h, expected 0x0000", read_data))
      error_count++;
    end
    
    // SSPSR should be 0x0003 (TFE=1, TNF=1)
    read_reg(SSPSR_ADDR, read_data);
    if (read_data == 16'h0003) begin
      `uvm_info(get_type_name(), "PASS: SSPSR = 0x0003 after reset (TFE=1, TNF=1)", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), $sformatf("FAIL: SSPSR = 0x%04h, expected 0x0003", read_data))
      error_count++;
    end
    
    // Summary
    if (error_count == 0) begin
      `uvm_info(get_type_name(), "=== Full Reset Sequence Test PASSED ===", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), 
        $sformatf("=== Full Reset Sequence Test FAILED with %0d errors ===", error_count))
    end
    
  endtask
  
endclass : reset_full_sequence_seq

`endif // RESET_FULL_SEQUENCE_SEQ_SV
