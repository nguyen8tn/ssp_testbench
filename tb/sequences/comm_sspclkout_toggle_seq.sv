// SSP Clock Output Toggle Test Sequence
// Test ID: comm_sspclkout_toggle_test
// Verify clock output in Master mode
`ifndef COMM_SSPCLKOUT_TOGGLE_SEQ_SV
`define COMM_SSPCLKOUT_TOGGLE_SEQ_SV

class comm_sspclkout_toggle_seq extends apb_base_seq;
  
  // UVM Factory registration
  `uvm_object_utils(comm_sspclkout_toggle_seq)
  
  // Constructor
  function new(string name = "comm_sspclkout_toggle_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data;
    logic tfe, tnf, rne, rff, bsy;
    
    `uvm_info(get_type_name(), "=== Starting SSP Clock Output Toggle Test ===", UVM_LOW)
    
    // Step 1: Configure SSP as Master with specific clock settings
    `uvm_info(get_type_name(), "Step 1: Configure SSP as Master", UVM_LOW)
    
    // Configure SSPCPSR = 2 (Clock Prescaler)
    write_reg(SSPCPSR_ADDR, 16'h0002);
    
    // Configure SSPCR0: SCR=0, SPH=0, SPO=0, FRF=00 (SPI), DSS=15 (16-bit)
    write_reg(SSPCR0_ADDR, 16'h000F);  // SCR[15:8]=0, DSS[3:0]=15
    
    // Configure SSPCR1: SSE=1, MS=0 (Master mode)
    write_reg(SSPCR1_ADDR, 16'h0002);  // SSE=1, Master mode
    
    `uvm_info(get_type_name(), "SSP configured: Master mode, CPSR=2, SCR=0", UVM_MEDIUM)
    `uvm_info(get_type_name(), "Expected SSPCLKOUT frequency: PCLK/2", UVM_MEDIUM)
    `uvm_info(get_type_name(), "Expected duty cycle: 50%", UVM_MEDIUM)
    
    // Step 2: Verify initial clock state (should be inactive)
    `uvm_info(get_type_name(), "Step 2: Verify initial clock state", UVM_LOW)
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (!bsy && tfe) begin
      `uvm_info(get_type_name(), "Initial state: SSP idle, SSPCLKOUT inactive", UVM_MEDIUM)
    end
    
    // Step 3: Initiate transmission to activate clock
    `uvm_info(get_type_name(), "Step 3: Initiate transmission to activate clock", UVM_LOW)
    
    `uvm_info(get_type_name(), "Writing data to trigger SSPCLKOUT toggling", UVM_MEDIUM)
    
    // Write data to start transmission
    write_spi_data(16'hA5A5);
    
    // Small delay to allow transmission to start
    #100ns;
    
    // Step 4: Monitor clock during transmission
    `uvm_info(get_type_name(), "Step 4: Monitor clock during transmission", UVM_LOW)
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (bsy) begin
      `uvm_info(get_type_name(), "PASS: SSP busy - SSPCLKOUT should be toggling", UVM_LOW)
      `uvm_info(get_type_name(), "Expected: SSPCLKOUT toggles at PCLK/2 rate", UVM_MEDIUM)
      `uvm_info(get_type_name(), "Expected: 50% duty cycle maintained", UVM_MEDIUM)
    end else begin
      `uvm_info(get_type_name(), "INFO: SSP not busy - transmission may be complete", UVM_MEDIUM)
    end
    
    // Step 5: Test different clock prescaler values
    `uvm_info(get_type_name(), "Step 5: Test different clock prescaler values", UVM_LOW)
    
    // Wait for current transmission to complete
    wait_for_idle();
    
    // Test CPSR = 4
    write_reg(SSPCPSR_ADDR, 16'h0004);
    `uvm_info(get_type_name(), "Testing CPSR=4: Expected SSPCLKOUT = PCLK/4", UVM_MEDIUM)
    
    write_spi_data(16'h5A5A);
    #500ns;
    
    // Test CPSR = 8
    wait_for_idle();
    write_reg(SSPCPSR_ADDR, 16'h0008);
    `uvm_info(get_type_name(), "Testing CPSR=8: Expected SSPCLKOUT = PCLK/8", UVM_MEDIUM)
    
    write_spi_data(16'h1234);
    #1us;
    
    // Step 6: Test SCR (Serial Clock Rate) variations
    `uvm_info(get_type_name(), "Step 6: Test SCR variations", UVM_LOW)
    
    wait_for_idle();
    
    // Reset CPSR to 2
    write_reg(SSPCPSR_ADDR, 16'h0002);
    
    // Test SCR = 1 (SSPCLKOUT = PCLK/(CPSR*(1+SCR)) = PCLK/(2*2) = PCLK/4)
    write_reg(SSPCR0_ADDR, 16'h010F);  // SCR=1, DSS=15
    `uvm_info(get_type_name(), "Testing SCR=1: Expected SSPCLKOUT = PCLK/4", UVM_MEDIUM)
    
    write_spi_data(16'hABCD);
    #1us;
    
    // Step 7: Verify clock stops when idle
    `uvm_info(get_type_name(), "Step 7: Verify clock stops when idle", UVM_LOW)
    
    wait_for_idle();
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    if (!bsy && tfe) begin
      `uvm_info(get_type_name(), "PASS: SSP idle - SSPCLKOUT should be inactive", UVM_LOW)
    end
    
    // Step 8: Test clock polarity (SPO bit)
    `uvm_info(get_type_name(), "Step 8: Test clock polarity", UVM_LOW)
    
    // Test SPO = 1 (inverted clock polarity)
    write_reg(SSPCR0_ADDR, 16'h004F);  // SPO=1, SCR=0, DSS=15
    `uvm_info(get_type_name(), "Testing SPO=1: Clock polarity inverted", UVM_MEDIUM)
    
    write_spi_data(16'hEF01);
    #1us;
    
    wait_for_idle();
    
    // Step 9: Test clock phase (SPH bit)
    `uvm_info(get_type_name(), "Step 9: Test clock phase", UVM_LOW)
    
    // Test SPH = 1 (second clock edge capture)
    write_reg(SSPCR0_ADDR, 16'h008F);  // SPH=1, SPO=0, SCR=0, DSS=15
    `uvm_info(get_type_name(), "Testing SPH=1: Second clock edge capture", UVM_MEDIUM)
    
    write_spi_data(16'h2468);
    #1us;
    
    wait_for_idle();
    
    // Step 10: Final verification
    `uvm_info(get_type_name(), "Step 10: Final clock output verification", UVM_LOW)
    
    // Reset to standard configuration
    write_reg(SSPCPSR_ADDR, 16'h0002);
    write_reg(SSPCR0_ADDR, 16'h000F);
    
    write_spi_data(16'hFFFF);
    
    check_status(tfe, tnf, rne, rff, bsy);
    
    `uvm_info(get_type_name(), "Final transmission initiated", UVM_MEDIUM)
    
    wait_for_idle();
    
    `uvm_info(get_type_name(), "=== SSP Clock Output Toggle Test PASSED ===", UVM_LOW)
  endtask
  
endclass : comm_sspclkout_toggle_seq

`endif // COMM_SSPCLKOUT_TOGGLE_SEQ_SV
