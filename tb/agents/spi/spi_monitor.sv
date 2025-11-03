// SPI Monitor
`ifndef SPI_MONITOR_SV
`define SPI_MONITOR_SV

class spi_monitor extends uvm_monitor;
  
  // Virtual interface handle
  virtual spi_if vif;
  
  // Analysis ports
  uvm_analysis_port #(spi_seq_item) tx_ap;  // For transmitted data
  uvm_analysis_port #(spi_seq_item) rx_ap;  // For received data
  
  // Configuration
  int data_size = 16;  // Default data size
  
  // UVM Factory registration
  `uvm_component_utils(spi_monitor)
  
  // Constructor
  function new(string name = "spi_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    tx_ap = new("tx_ap", this);
    rx_ap = new("rx_ap", this);
    if(!uvm_config_db#(virtual spi_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "Virtual interface not found in config DB")
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    fork
      monitor_tx_data();
      monitor_rx_data();
      monitor_interrupts();
    join_none
  endtask
  
  // Monitor transmitted data on MOSI line
  task monitor_tx_data();
    spi_seq_item trans;
    logic [15:0] tx_data;
    int bit_count;
    
    forever begin
      // Wait for frame sync
      @(negedge vif.mon_cb.sspfssout);
      
      trans = spi_seq_item::type_id::create("tx_trans");
      tx_data = 0;
      bit_count = 0;
      trans.frame_sync = 1'b1;
      trans.data_size = data_size;
      trans.timestamp = $time;
      
      // Collect data bits
      while (bit_count < data_size && !vif.mon_cb.sspfssout) begin
        @(posedge vif.mon_cb.sspclkout);
        tx_data[data_size - 1 - bit_count] = vif.mon_cb.ssptxd;
        bit_count++;
      end
      
      trans.data = tx_data;
      
      `uvm_info(get_type_name(), $sformatf("Monitored TX data:\n%s", trans.sprint()), UVM_MEDIUM)
      tx_ap.write(trans);
    end
  endtask
  
  // Monitor received data on MISO line
  task monitor_rx_data();
    spi_seq_item trans;
    logic [15:0] rx_data;
    int bit_count;
    
    forever begin
      // Wait for frame sync
      @(negedge vif.mon_cb.sspfssout);
      
      trans = spi_seq_item::type_id::create("rx_trans");
      rx_data = 0;
      bit_count = 0;
      trans.frame_sync = 1'b1;
      trans.data_size = data_size;
      trans.timestamp = $time;
      
      // Collect data bits
      while (bit_count < data_size && !vif.mon_cb.sspfssout) begin
        @(posedge vif.mon_cb.sspclkout);
        rx_data[data_size - 1 - bit_count] = vif.mon_cb.ssprxd;
        bit_count++;
      end
      
      trans.data = rx_data;
      
      `uvm_info(get_type_name(), $sformatf("Monitored RX data:\n%s", trans.sprint()), UVM_MEDIUM)
      rx_ap.write(trans);
    end
  endtask
  
  // Monitor interrupts
  task monitor_interrupts();
    forever begin
      @(vif.mon_cb);
      
      if (vif.mon_cb.ssptxintr)
        `uvm_info(get_type_name(), "TX Interrupt asserted", UVM_LOW)
      
      if (vif.mon_cb.ssprxintr)
        `uvm_info(get_type_name(), "RX Interrupt asserted", UVM_LOW)
      
      if (vif.mon_cb.ssprorintr)
        `uvm_info(get_type_name(), "RX Overrun Interrupt asserted", UVM_LOW)
      
      if (vif.mon_cb.ssprtintr)
        `uvm_info(get_type_name(), "RX Timeout Interrupt asserted", UVM_LOW)
    end
  endtask
  
endclass : spi_monitor

`endif // SPI_MONITOR_SV
