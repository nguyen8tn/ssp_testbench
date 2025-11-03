// SPI Slave Driver (for simulating SPI slave device)
`ifndef SPI_DRIVER_SV
`define SPI_DRIVER_SV

class spi_driver extends uvm_driver #(spi_seq_item);
  
  // Virtual interface handle
  virtual spi_if vif;
  
  // UVM Factory registration
  `uvm_component_utils(spi_driver)
  
  // Constructor
  function new(string name = "spi_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual spi_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "Virtual interface not found in config DB")
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    // Initialize signals
    reset_signals();
    
    forever begin
      // Get next transaction from sequencer
      seq_item_port.get_next_item(req);
      
      // Drive the transaction (simulate slave response)
      drive_transaction(req);
      
      // Acknowledge completion
      seq_item_port.item_done();
    end
  endtask
  
  // Reset signals
  task reset_signals();
    vif.drv_cb.ssprxd <= 1'b0;
  endtask
  
  // Drive SPI slave transaction
  task drive_transaction(spi_seq_item trans);
    int bit_count;
    logic [15:0] shift_data;
    
    `uvm_info(get_type_name(), $sformatf("Driving SPI slave response:\n%s", trans.sprint()), UVM_HIGH)
    
    shift_data = trans.data;
    bit_count = 0;
    
    // Wait for frame sync to go active
    @(negedge vif.drv_cb.sspfssout);
    
    // Shift out data on SPI clock edges
    while (bit_count < trans.data_size) begin
      @(vif.drv_cb);
      // Drive data on falling edge (read on rising edge by master)
      vif.drv_cb.ssprxd <= shift_data[trans.data_size - 1 - bit_count];
      bit_count++;
    end
    
    `uvm_info(get_type_name(), "SPI slave transaction complete", UVM_HIGH)
  endtask
  
endclass : spi_driver

`endif // SPI_DRIVER_SV
