// SPI Scoreboard
`ifndef SPI_SCOREBOARD_SV
`define SPI_SCOREBOARD_SV

`include "uvm_analysis_imp_decl.svh"

class spi_scoreboard extends uvm_scoreboard;
  
  // Analysis imports
  uvm_analysis_imp_apb #(apb_seq_item, spi_scoreboard) apb_imp;
  uvm_analysis_imp_spi_tx #(spi_seq_item, spi_scoreboard) spi_tx_imp;
  uvm_analysis_imp_spi_rx #(spi_seq_item, spi_scoreboard) spi_rx_imp;
  
  // Queues to store expected data
  logic [15:0] tx_fifo_queue[$];
  logic [15:0] rx_fifo_queue[$];
  
  // Statistics
  int apb_transactions;
  int spi_tx_transactions;
  int spi_rx_transactions;
  int matches;
  int mismatches;
  
  // UVM Factory registration
  `uvm_component_utils(spi_scoreboard)
  
  // Constructor
  function new(string name = "spi_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    apb_imp = new("apb_imp", this);
    spi_tx_imp = new("spi_tx_imp", this);
    spi_rx_imp = new("spi_rx_imp", this);
  endfunction
  
  // Write function for APB transactions
  virtual function void write_apb(apb_seq_item trans);
    apb_transactions++;
    
    `uvm_info(get_type_name(), $sformatf("Received APB transaction:\n%s", trans.sprint()), UVM_HIGH)
    
    // Check if this is a write to data register
    if (trans.trans_type == APB_WRITE && trans.addr == SSPDR_ADDR) begin
      tx_fifo_queue.push_back(trans.data);
      `uvm_info(get_type_name(), $sformatf("Added 0x%0h to TX FIFO queue (size=%0d)", 
                trans.data, tx_fifo_queue.size()), UVM_MEDIUM)
    end
    
    // Check if this is a read from data register
    if (trans.trans_type == APB_READ && trans.addr == SSPDR_ADDR) begin
      if (rx_fifo_queue.size() > 0) begin
        logic [15:0] expected_data = rx_fifo_queue.pop_front();
        if (trans.rdata == expected_data) begin
          matches++;
          `uvm_info(get_type_name(), $sformatf("MATCH: APB read data 0x%0h matches expected 0x%0h", 
                    trans.rdata, expected_data), UVM_LOW)
        end else begin
          mismatches++;
          `uvm_error(get_type_name(), $sformatf("MISMATCH: APB read data 0x%0h, expected 0x%0h", 
                     trans.rdata, expected_data))
        end
      end
    end
  endfunction
  
  // Write function for SPI TX transactions
  virtual function void write_spi_tx(spi_seq_item trans);
    spi_tx_transactions++;
    
    `uvm_info(get_type_name(), $sformatf("Received SPI TX transaction:\n%s", trans.sprint()), UVM_HIGH)
    
    // Check against expected data in TX queue
    if (tx_fifo_queue.size() > 0) begin
      logic [15:0] expected_data = tx_fifo_queue.pop_front();
      logic [15:0] masked_expected = expected_data & ((1 << trans.data_size) - 1);
      logic [15:0] masked_actual = trans.data & ((1 << trans.data_size) - 1);
      
      if (masked_actual == masked_expected) begin
        matches++;
        `uvm_info(get_type_name(), $sformatf("MATCH: SPI TX data 0x%0h matches expected 0x%0h", 
                  masked_actual, masked_expected), UVM_LOW)
      end else begin
        mismatches++;
        `uvm_error(get_type_name(), $sformatf("MISMATCH: SPI TX data 0x%0h, expected 0x%0h", 
                   masked_actual, masked_expected))
      end
    end else begin
      `uvm_warning(get_type_name(), "SPI TX data received but TX queue is empty")
    end
  endfunction
  
  // Write function for SPI RX transactions
  virtual function void write_spi_rx(spi_seq_item trans);
    spi_rx_transactions++;
    
    `uvm_info(get_type_name(), $sformatf("Received SPI RX transaction:\n%s", trans.sprint()), UVM_HIGH)
    
    // Store received data for later comparison with APB reads
    rx_fifo_queue.push_back(trans.data);
    `uvm_info(get_type_name(), $sformatf("Added 0x%0h to RX FIFO queue (size=%0d)", 
              trans.data, rx_fifo_queue.size()), UVM_MEDIUM)
  endfunction
  
  // Report phase
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    
    `uvm_info(get_type_name(), "========== Scoreboard Report ==========", UVM_NONE)
    `uvm_info(get_type_name(), $sformatf("APB Transactions: %0d", apb_transactions), UVM_NONE)
    `uvm_info(get_type_name(), $sformatf("SPI TX Transactions: %0d", spi_tx_transactions), UVM_NONE)
    `uvm_info(get_type_name(), $sformatf("SPI RX Transactions: %0d", spi_rx_transactions), UVM_NONE)
    `uvm_info(get_type_name(), $sformatf("Matches: %0d", matches), UVM_NONE)
    `uvm_info(get_type_name(), $sformatf("Mismatches: %0d", mismatches), UVM_NONE)
    
    if (tx_fifo_queue.size() > 0)
      `uvm_warning(get_type_name(), $sformatf("TX FIFO queue not empty: %0d items remaining", 
                   tx_fifo_queue.size()))
    
    if (rx_fifo_queue.size() > 0)
      `uvm_warning(get_type_name(), $sformatf("RX FIFO queue not empty: %0d items remaining", 
                   rx_fifo_queue.size()))
    
    if (mismatches > 0)
      `uvm_error(get_type_name(), "Test FAILED: Mismatches detected")
    else
      `uvm_info(get_type_name(), "Test PASSED: No mismatches", UVM_NONE)
    
    `uvm_info(get_type_name(), "=======================================", UVM_NONE)
  endfunction
  
endclass : spi_scoreboard

`endif // SPI_SCOREBOARD_SV
