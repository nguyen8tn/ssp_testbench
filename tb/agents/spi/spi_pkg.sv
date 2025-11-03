// SPI Agent Package
`ifndef SPI_PKG_SV
`define SPI_PKG_SV

package spi_pkg;
  
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  // Include SPI agent files
  `include "spi_seq_item.sv"
  `include "spi_driver.sv"
  `include "spi_monitor.sv"
  `include "spi_sequencer.sv"
  `include "spi_agent.sv"
  
endpackage : spi_pkg

`endif // SPI_PKG_SV
