// UVM Analysis Port Import Macro Declarations
// This file defines custom analysis import ports for the scoreboard

`ifndef UVM_ANALYSIS_IMP_DECL_SVH
`define UVM_ANALYSIS_IMP_DECL_SVH

// Define analysis import for APB transactions
`uvm_analysis_imp_decl(_apb)

// Define analysis import for SPI TX transactions
`uvm_analysis_imp_decl(_spi_tx)

// Define analysis import for SPI RX transactions
`uvm_analysis_imp_decl(_spi_rx)

`endif // UVM_ANALYSIS_IMP_DECL_SVH
