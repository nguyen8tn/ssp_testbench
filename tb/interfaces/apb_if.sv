// APB Interface
interface apb_if(input logic pclk);
  
  // APB3 signals
  logic        presetn;      // Reset signal (active low)
  logic        psel;         // Select signal
  logic        penable;      // Enable signal
  logic        pwrite;       // Write enable (1=write, 0=read)
  logic [11:0] paddr;        // Address bus
  logic [15:0] pwdata;       // Write data bus
  logic [15:0] prdata;       // Read data bus
  logic        pready;       // Ready signal
  logic        pslverr;      // Slave error signal
  
  // Clocking blocks for driver and monitor
  clocking drv_cb @(posedge pclk);
    default input #1ns output #1ns;
    output presetn;
    output psel;
    output penable;
    output pwrite;
    output paddr;
    output pwdata;
    input  prdata;
    input  pready;
    input  pslverr;
  endclocking
  
  clocking mon_cb @(posedge pclk);
    default input #1ns output #1ns;
    input presetn;
    input psel;
    input penable;
    input pwrite;
    input paddr;
    input pwdata;
    input prdata;
    input pready;
    input pslverr;
  endclocking
  
  // Modports
  modport DRV (clocking drv_cb, input pclk);
  modport MON (clocking mon_cb, input pclk);
  
endinterface : apb_if
