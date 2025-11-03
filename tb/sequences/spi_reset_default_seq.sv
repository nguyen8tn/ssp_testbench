// SPI Reset Default Value Sequence
// Test case: Read default value after reset
// Verify reset state per TRM 3.3
`ifndef SPI_RESET_DEFAULT_SEQ_SV
`define SPI_RESET_DEFAULT_SEQ_SV

class spi_reset_default_seq extends apb_base_seq;
  
  // UVM Factory registration 
  `uvm_object_utils(spi_reset_default_seq)
  
  // Expected reset values based on TRM and RTL analysis
  typedef struct {
    logic [11:0] addr;
    logic [15:0] expected_value;
    string       reg_name;
  } reset_reg_s;
  
  // Reset register table
  reset_reg_s reset_regs[] = '{
    '{SSPCR0_ADDR,   16'h0000, "SSPCR0"},    // Control Register 0
    '{SSPCR1_ADDR,   16'h0000, "SSPCR1"},    // Control Register 1
    '{SSPDR_ADDR,    16'h0000, "SSPDR"},     // Data Register (read returns 0)
    '{SSPSR_ADDR,    16'h0003, "SSPSR"},     // Status Register (TFE=1, TNF=1)
    '{SSPCPSR_ADDR,  16'h0000, "SSPCPSR"},   // Clock Prescale Register
    '{SSPIMSC_ADDR,  16'h0000, "SSPIMSC"},   // Interrupt Mask Set/Clear
    '{SSPRIS_ADDR,   16'h0008, "SSPRIS"},    // Raw Interrupt Status (TXRIS=1)
    '{SSPMIS_ADDR,   16'h0000, "SSPMIS"},    // Masked Interrupt Status
    '{SSPICR_ADDR,   16'h0000, "SSPICR"},    // Interrupt Clear (write-only)
    '{SSPDMACR_ADDR, 16'h0000, "SSPDMACR"}   // DMA Control Register
  };
  
  // Peripheral ID registers (ARM PL022 specific)
  reset_reg_s periph_id_regs[] = '{
    '{12'hFE0, 16'h0022, "PeriphID0"},  // Part number [7:0]
    '{12'hFE4, 16'h0010, "PeriphID1"},  // Part number [11:8], Designer [3:0]
    '{12'hFE8, 16'h0004, "PeriphID2"},  // Revision [7:4], Designer [7:4]
    '{12'hFEC, 16'h0000, "PeriphID3"}   // Configuration
  };
  
  // PrimeCell ID registers (fixed values)
  reset_reg_s pcell_id_regs[] = '{
    '{12'hFF0, 16'h000D, "PCellID0"},
    '{12'hFF4, 16'h00F0, "PCellID1"},
    '{12'hFF8, 16'h0005, "PCellID2"},
    '{12'hFFC, 16'h00B1, "PCellID3"}
  };
  
  // Constructor
  function new(string name = "spi_reset_default_seq");
    super.new(name);
  endfunction
  
  // Main sequence body
  task body();
    logic [15:0] read_data;
    int error_count = 0;
    
    `uvm_info(get_type_name(), "=== Starting Reset Default Value Test ===", UVM_LOW)
    
    // Step 1: Wait for reset and clock stable
    `uvm_info(get_type_name(), "Step 1: Waiting for reset and clock stable", UVM_LOW)
    #1000ns; // Wait for reset deassertion and clock stabilization
    
    // Step 2: Read all main registers and verify default values
    `uvm_info(get_type_name(), "Step 2: Reading main registers", UVM_LOW)
    foreach (reset_regs[i]) begin
      read_reg(reset_regs[i].addr, read_data);
      
      if (read_data !== reset_regs[i].expected_value) begin
        `uvm_error(get_type_name(), 
          $sformatf("%s reset value mismatch! Expected: 0x%04h, Got: 0x%04h", 
                   reset_regs[i].reg_name, reset_regs[i].expected_value, read_data))
        error_count++;
      end else begin
        `uvm_info(get_type_name(), 
          $sformatf("%s reset value correct: 0x%04h", 
                   reset_regs[i].reg_name, read_data), UVM_MEDIUM)
      end
    end
    
    // Step 3: Read Peripheral ID registers
    `uvm_info(get_type_name(), "Step 3: Reading Peripheral ID registers", UVM_LOW)
    foreach (periph_id_regs[i]) begin
      read_reg(periph_id_regs[i].addr, read_data);
      
      if (read_data !== periph_id_regs[i].expected_value) begin
        `uvm_warning(get_type_name(), 
          $sformatf("%s value mismatch! Expected: 0x%04h, Got: 0x%04h", 
                   periph_id_regs[i].reg_name, periph_id_regs[i].expected_value, read_data))
      end else begin
        `uvm_info(get_type_name(), 
          $sformatf("%s value correct: 0x%04h", 
                   periph_id_regs[i].reg_name, read_data), UVM_MEDIUM)
      end
    end
    
    // Step 4: Read PrimeCell ID registers
    `uvm_info(get_type_name(), "Step 4: Reading PrimeCell ID registers", UVM_LOW)
    foreach (pcell_id_regs[i]) begin
      read_reg(pcell_id_regs[i].addr, read_data);
      
      if (read_data !== pcell_id_regs[i].expected_value) begin
        `uvm_warning(get_type_name(), 
          $sformatf("%s value mismatch! Expected: 0x%04h, Got: 0x%04h", 
                   pcell_id_regs[i].reg_name, pcell_id_regs[i].expected_value, read_data))
      end else begin
        `uvm_info(get_type_name(), 
          $sformatf("%s value correct: 0x%04h", 
                   pcell_id_regs[i].reg_name, read_data), UVM_MEDIUM)
      end
    end
    
    // Summary
    if (error_count == 0) begin
      `uvm_info(get_type_name(), "=== Reset Default Value Test PASSED ===", UVM_LOW)
    end else begin
      `uvm_error(get_type_name(), 
        $sformatf("=== Reset Default Value Test FAILED with %0d errors ===", error_count))
    end
    
  endtask
  
endclass : spi_reset_default_seq

`endif // SPI_RESET_DEFAULT_SEQ_SV
