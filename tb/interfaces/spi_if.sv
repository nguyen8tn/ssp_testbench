// SPI Interface
interface spi_if(input logic sspclk);
  
  // SPI signals
  logic        sspclkout;    // SPI clock output
  logic        ssptxd;       // SPI transmit data
  logic        ssprxd;       // SPI receive data
  logic        sspfssout;    // Frame synchronization output
  
  // SPI interrupt signals
  logic        ssptxintr;    // Transmit interrupt
  logic        ssprxintr;    // Receive interrupt
  logic        sspintr;      // Combined interrupt
  logic        ssprorintr;   // Receive overrun interrupt
  logic        ssprtintr;    // Receive timeout interrupt
  logic        nsspoe;       // Output enable
  
  // Clock signals
  logic        sspclkin;     // SPI clock input
  logic        nsspctloe;    // Control output enable
  
  // Clocking block for monitor
  clocking mon_cb @(posedge sspclkout);
    default input #1ns output #1ns;
    input sspclkout;
    input ssptxd;
    input ssprxd;
    input sspfssout;
    input ssptxintr;
    input ssprxintr;
    input sspintr;
    input ssprorintr;
    input ssprtintr;
  endclocking
  
  // Clocking block for driver (for SPI slave simulation)
  clocking drv_cb @(posedge sspclkout);
    default input #1ns output #1ns;
    output ssprxd;  // Slave sends data back on this line
    input  ssptxd;
    input  sspclkout;
    input  sspfssout;
  endclocking
  
  // Modports
  modport MON (clocking mon_cb);
  modport DRV (clocking drv_cb);
  
endinterface : spi_if
