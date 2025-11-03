// SPI Register Address Definitions
`ifndef SPI_REG_DEFINES_SVH
`define SPI_REG_DEFINES_SVH

// Register addresses (based on typical SPI controller - adjust as needed)
typedef enum logic [11:0] {
  SSPCR0_ADDR   = 12'h000,  // Control Register 0
  SSPCR1_ADDR   = 12'h004,  // Control Register 1
  SSPDR_ADDR    = 12'h008,  // Data Register
  SSPSR_ADDR    = 12'h00C,  // Status Register
  SSPCPSR_ADDR  = 12'h010,  // Clock Prescale Register
  SSPIMSC_ADDR  = 12'h014,  // Interrupt Mask Set/Clear Register
  SSPRIS_ADDR   = 12'h018,  // Raw Interrupt Status Register
  SSPMIS_ADDR   = 12'h01C,  // Masked Interrupt Status Register
  SSPICR_ADDR   = 12'h020,  // Interrupt Clear Register
  SSPDMACR_ADDR = 12'h024   // DMA Control Register
} spi_reg_addr_e;

// SSPCR0 bit fields
typedef struct packed {
  logic [15:8] scr;    // Serial Clock Rate
  logic [7:7]  sph;    // SSPCLKOUT phase
  logic [6:6]  spo;    // SSPCLKOUT polarity
  logic [5:4]  frf;    // Frame format
  logic [3:0]  dss;    // Data size select
} sspcr0_reg_s;

// SSPCR1 bit fields
typedef struct packed {
  logic [15:4] reserved;
  logic [3:3]  sod;    // Slave-mode output disable
  logic [2:2]  ms;     // Master or slave mode select
  logic [1:1]  sse;    // Synchronous serial port enable
  logic [0:0]  lbm;    // Loop back mode
} sspcr1_reg_s;

// SSPSR bit fields
typedef struct packed {
  logic [15:5] reserved;
  logic [4:4]  bsy;    // Busy flag
  logic [3:3]  rff;    // Receive FIFO full
  logic [2:2]  rne;    // Receive FIFO not empty
  logic [1:1]  tnf;    // Transmit FIFO not full
  logic [0:0]  tfe;    // Transmit FIFO empty
} sspsr_reg_s;

// SSPDMACR bit fields
typedef struct packed {
  logic [15:2] reserved;
  logic [1:1]  txdmae;  // Transmit DMA enable
  logic [0:0]  rxdmae;  // Receive DMA enable
} sspdmacr_reg_s;

// Transaction types
typedef enum {
  APB_WRITE,
  APB_READ
} apb_trans_type_e;

typedef enum {
  SPI_MOTOROLA,
  SPI_TI,
  SPI_MICROWIRE
} spi_frame_format_e;

`endif // SPI_REG_DEFINES_SVH
