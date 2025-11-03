// APB Agent
`ifndef APB_AGENT_SV
`define APB_AGENT_SV

class apb_agent extends uvm_agent;
  
  // Agent components
  apb_driver    driver;
  apb_monitor   monitor;
  apb_sequencer sequencer;
  
  // Configuration
  uvm_active_passive_enum is_active = UVM_ACTIVE;
  
  // UVM Factory registration
  `uvm_component_utils_begin(apb_agent)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
  `uvm_component_utils_end
  
  // Constructor
  function new(string name = "apb_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Create monitor
    monitor = apb_monitor::type_id::create("monitor", this);
    
    // Create driver and sequencer if agent is active
    if (is_active == UVM_ACTIVE) begin
      driver = apb_driver::type_id::create("driver", this);
      sequencer = apb_sequencer::type_id::create("sequencer", this);
    end
  endfunction
  
  // Connect phase
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    
    // Connect driver to sequencer if agent is active
    if (is_active == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction
  
endclass : apb_agent

`endif // APB_AGENT_SV
