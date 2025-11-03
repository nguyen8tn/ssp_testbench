// APB Master Driver
`ifndef APB_DRIVER_SV
`define APB_DRIVER_SV

class apb_driver extends uvm_driver #(apb_seq_item);
  
  // Virtual interface handle
  virtual apb_if vif;
  
  // UVM Factory registration
  `uvm_component_utils(apb_driver)
  
  // Constructor
  function new(string name = "apb_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "Virtual interface not found in config DB")
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    // Initialize signals
    reset_signals();
    
    forever begin
      // Get next transaction from sequencer
      seq_item_port.get_next_item(req);
      
      // Drive the transaction
      drive_transaction(req);
      
      // Acknowledge completion
      seq_item_port.item_done();
    end
  endtask
  
  // Reset signals to idle state
  task reset_signals();
    vif.drv_cb.psel    <= 1'b0;
    vif.drv_cb.penable <= 1'b0;
    vif.drv_cb.pwrite  <= 1'b0;
    vif.drv_cb.paddr   <= 12'h0;
    vif.drv_cb.pwdata  <= 16'h0;
  endtask
  
  // Drive APB transaction
  task drive_transaction(apb_seq_item trans);
    `uvm_info(get_type_name(), $sformatf("Driving transaction:\n%s", trans.sprint()), UVM_HIGH)
    
    // Setup phase
    @(vif.drv_cb);
    vif.drv_cb.psel   <= 1'b1;
    vif.drv_cb.pwrite <= (trans.trans_type == APB_WRITE);
    vif.drv_cb.paddr  <= trans.addr;
    if (trans.trans_type == APB_WRITE)
      vif.drv_cb.pwdata <= trans.data;
    
    // Access phase
    @(vif.drv_cb);
    vif.drv_cb.penable <= 1'b1;
    
    // Wait for PREADY
    while (!vif.drv_cb.pready) begin
      @(vif.drv_cb);
    end
    
    // Capture read data
    if (trans.trans_type == APB_READ) begin
      trans.rdata = vif.drv_cb.prdata;
    end
    trans.slverr = vif.drv_cb.pslverr;
    
    // Return to idle
    @(vif.drv_cb);
    vif.drv_cb.psel    <= 1'b0;
    vif.drv_cb.penable <= 1'b0;
    
    `uvm_info(get_type_name(), "Transaction complete", UVM_HIGH)
  endtask
  
endclass : apb_driver

`endif // APB_DRIVER_SV
