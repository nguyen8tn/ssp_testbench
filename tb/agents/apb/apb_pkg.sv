// APB Agent Package
`ifndef APB_PKG_SV
`define APB_PKG_SV

package apb_pkg;
  
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  `include "spi_reg_defines.svh"
  
  // Include APB agent files
  `include "apb_seq_item.sv"
  `include "apb_driver.sv"
  `include "apb_monitor.sv"
  `include "apb_sequencer.sv"
  `include "apb_agent.sv"
  
endpackage : apb_pkg

`endif // APB_PKG_SV
