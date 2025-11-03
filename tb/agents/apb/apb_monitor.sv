// APB Monitor
`ifndef APB_MONITOR_SV
`define APB_MONITOR_SV

class apb_monitor extends uvm_monitor;
  
  // Virtual interface handle
  virtual apb_if vif;
  
  // Analysis port to broadcast transactions
  uvm_analysis_port #(apb_seq_item) ap;
  
  // UVM Factory registration
  `uvm_component_utils(apb_monitor)
  
  // Constructor
  function new(string name = "apb_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if(!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "Virtual interface not found in config DB")
  endfunction
  
  // Run phase
  task run_phase(uvm_phase phase);
    apb_seq_item trans;
    
    forever begin
      // Wait for transaction start (PSEL && !PENABLE)
      @(vif.mon_cb);
      if (vif.mon_cb.psel && !vif.mon_cb.penable) begin
        trans = apb_seq_item::type_id::create("trans");
        
        // Capture setup phase
        trans.addr = vif.mon_cb.paddr;
        trans.trans_type = vif.mon_cb.pwrite ? APB_WRITE : APB_READ;
        if (vif.mon_cb.pwrite)
          trans.data = vif.mon_cb.pwdata;
        
        // Wait for access phase (PSEL && PENABLE)
        @(vif.mon_cb);
        while (vif.mon_cb.psel && vif.mon_cb.penable && !vif.mon_cb.pready) begin
          @(vif.mon_cb);
        end
        
        // Capture response
        if (!vif.mon_cb.pwrite)
          trans.rdata = vif.mon_cb.prdata;
        trans.slverr = vif.mon_cb.pslverr;
        
        // Send transaction to analysis port
        `uvm_info(get_type_name(), $sformatf("Monitored transaction:\n%s", trans.sprint()), UVM_HIGH)
        ap.write(trans);
      end
    end
  endtask
  
endclass : apb_monitor

`endif // APB_MONITOR_SV
