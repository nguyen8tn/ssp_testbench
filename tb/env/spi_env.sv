// SPI Environment
`ifndef SPI_ENV_SV
`define SPI_ENV_SV

class spi_env extends uvm_env;
  
  // Environment components
  apb_agent       apb_agt;
  spi_agent       spi_agt;
  spi_scoreboard  scb;
  
  // UVM Factory registration
  `uvm_component_utils(spi_env)
  
  // Constructor
  function new(string name = "spi_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    // Create APB agent (active)
    apb_agt = apb_agent::type_id::create("apb_agt", this);
    apb_agt.is_active = UVM_ACTIVE;
    
    // Create SPI agent (passive for monitoring)
    spi_agt = spi_agent::type_id::create("spi_agt", this);
    spi_agt.is_active = UVM_PASSIVE;
    
    // Create scoreboard
    scb = spi_scoreboard::type_id::create("scb", this);
  endfunction
  
  // Connect phase
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    
    // Connect monitors to scoreboard
    apb_agt.monitor.ap.connect(scb.apb_imp);
    spi_agt.monitor.tx_ap.connect(scb.spi_tx_imp);
    spi_agt.monitor.rx_ap.connect(scb.spi_rx_imp);
    
    `uvm_info(get_type_name(), "Environment connections established", UVM_LOW)
  endfunction
  
endclass : spi_env

`endif // SPI_ENV_SV
