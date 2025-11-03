// SPI Testbench Package
`ifndef SPI_TB_PKG_SV
`define SPI_TB_PKG_SV

package spi_tb_pkg;
  
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  // Import agent packages
  import apb_pkg::*;
  import spi_pkg::*;
  
  // Include testbench files
  `include "spi_scoreboard.sv"
  `include "spi_env.sv"
  
  // Include sequences
  `include "apb_base_seq.sv"
  `include "spi_basic_seq.sv"
  `include "spi_fifo_test_seq.sv"
  `include "spi_reset_default_seq.sv"
  `include "spi_data_size_seq.sv"
  
  // VPLAN Sheet 2 sequences
  `include "system_pclk_toggle_seq.sv"
  `include "reset_full_sequence_seq.sv"
  `include "apb_psel_assert_seq.sv"
  `include "apb_penable_timing_seq.sv"
  `include "intr_ssptxintr_assert_seq.sv"
  `include "comm_sspclkout_toggle_seq.sv"
  
  // Include tests
  `include "spi_base_test.sv"
  `include "spi_basic_test.sv"
  `include "spi_fifo_test.sv"
  `include "spi_random_test.sv"
  `include "spi_reset_default_test.sv"
  `include "spi_data_size_test.sv"
  
  // VPLAN Sheet 2 tests
  `include "system_tests.sv"
  `include "apb_protocol_tests.sv"
  `include "interrupt_tests.sv"
  `include "communication_tests.sv"
  
endpackage : spi_tb_pkg

`endif // SPI_TB_PKG_SV
