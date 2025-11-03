// Testbench Top Module
`timescale 1ns/1ps

module tb_top;
  
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  
  import apb_pkg::*;
  import spi_pkg::*;
  import spi_tb_pkg::*;
  
  // Clock and reset signals
  logic pclk;
  logic presetn;
  logic sspclk;
  
  // Instantiate interfaces
  apb_if apb_vif(pclk);
  spi_if spi_vif(sspclk);
  
  // Clock generation
  initial begin
    pclk = 0;
    forever #5ns pclk = ~pclk;  // 100 MHz
  end
  
  initial begin
    sspclk = 0;
    forever #20ns sspclk = ~sspclk;  // 25 MHz
  end
  
  // Reset generation
  initial begin
    presetn = 0;
    apb_vif.presetn = 0;
    #100ns;
    presetn = 1;
    apb_vif.presetn = 1;
  end
  
  // DUT instantiation - Using dummy behavioral model for testing
  // Replace with your actual RTL when ready
  spi_controller_dummy dut (
    // APB Interface
    .pclk(pclk),
    .presetn(apb_vif.presetn),
    .psel(apb_vif.psel),
    .penable(apb_vif.penable),
    .pwrite(apb_vif.pwrite),
    .paddr(apb_vif.paddr),
    .pwdata(apb_vif.pwdata),
    .prdata(apb_vif.prdata),
    .pready(apb_vif.pready),
    .pslverr(apb_vif.pslverr),
    
    // SPI Interface
    .sspclk(sspclk),
    .sspclkout(spi_vif.sspclkout),
    .ssptxd(spi_vif.ssptxd),
    .ssprxd(spi_vif.ssprxd),
    .sspfssout(spi_vif.sspfssout),
    
    // Interrupts
    .ssptxintr(spi_vif.ssptxintr),
    .ssprxintr(spi_vif.ssprxintr),
    .sspintr(spi_vif.sspintr),
    .ssprorintr(spi_vif.ssprorintr),
    .ssprtintr(spi_vif.ssprtintr)
  );
  
  // Simple loopback for testing
  assign spi_vif.ssprxd = spi_vif.ssptxd;
  
  // Set interfaces in config DB
  initial begin
    uvm_config_db#(virtual apb_if)::set(null, "*", "vif", apb_vif);
    uvm_config_db#(virtual spi_if)::set(null, "*", "vif", spi_vif);
  end
  
  // VCD dump for waveform viewing
  initial begin
    $dumpfile("spi_tb.vcd");
    $dumpvars(0, tb_top);
  end
  
  // Run test
  initial begin
    run_test();
  end
  
  // Timeout watchdog
  initial begin
    #1ms;
    `uvm_fatal("TIMEOUT", "Test timeout - simulation ran too long")
  end
  
endmodule : tb_top
