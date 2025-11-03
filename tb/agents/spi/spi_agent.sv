// SPI Agent
`ifndef SPI_AGENT_SV
`define SPI_AGENT_SV

class spi_agent extends uvm_agent;
  
  // Agent components
  spi_driver    driver;
  spi_monitor   monitor;
  spi_sequencer sequencer;
  
  // Configuration
  uvm_active_passive_enum is_active = UVM_PASSIVE;  // Usually passive for monitoring SPI master
  
  // UVM Factory registration
  `uvm_component_utils_begin(spi_agent)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
  `uvm_component_utils_end
  
  // Constructor
  function new(string name = "spi_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Create monitor
    monitor = spi_monitor::type_id::create("monitor", this);
    
    // Create driver and sequencer if agent is active (for slave simulation)
    if (is_active == UVM_ACTIVE) begin
      driver = spi_driver::type_id::create("driver", this);
      sequencer = spi_sequencer::type_id::create("sequencer", this);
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
  
endclass : spi_agent

`endif // SPI_AGENT_SV
