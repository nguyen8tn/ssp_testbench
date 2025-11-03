// APB Base Sequence
`ifndef APB_BASE_SEQ_SV
`define APB_BASE_SEQ_SV

class apb_base_seq extends uvm_sequence #(apb_seq_item);
  
  // UVM Factory registration
  `uvm_object_utils(apb_base_seq)
  
  // Constructor
  function new(string name = "apb_base_seq");
    super.new(name);
  endfunction
  
  // Task to write to APB register
  task write_reg(input logic [11:0] addr, input logic [15:0] data);
    apb_seq_item req;
    
    req = apb_seq_item::type_id::create("req");
    start_item(req);
    req.trans_type = APB_WRITE;
    req.addr = addr;
    req.data = data;
    finish_item(req);
    
    `uvm_info(get_type_name(), $sformatf("APB Write: addr=0x%0h, data=0x%0h", addr, data), UVM_MEDIUM)
  endtask
  
  // Task to read from APB register
  task read_reg(input logic [11:0] addr, output logic [15:0] data);
    apb_seq_item req;
    
    req = apb_seq_item::type_id::create("req");
    start_item(req);
    req.trans_type = APB_READ;
    req.addr = addr;
    finish_item(req);
    get_response(req);
    
    data = req.rdata;
    `uvm_info(get_type_name(), $sformatf("APB Read: addr=0x%0h, data=0x%0h", addr, data), UVM_MEDIUM)
  endtask
  
  // Task to configure SPI controller
  task configure_spi(input int data_size = 16, input int clock_rate = 2);
    logic [15:0] cr0_val, cr1_val, cpsr_val;
    
    // Configure SSPCR0
    cr0_val = {clock_rate[7:0], 2'b00, 2'b00, (data_size-1)[3:0]};
    write_reg(SSPCR0_ADDR, cr0_val);
    
    // Configure clock prescaler
    cpsr_val = 16'h02;  // Divide by 2
    write_reg(SSPCPSR_ADDR, cpsr_val);
    
    // Enable SSP
    cr1_val = 16'h0002;  // SSE=1, Master mode
    write_reg(SSPCR1_ADDR, cr1_val);
    
    `uvm_info(get_type_name(), "SPI configured", UVM_LOW)
  endtask
  
  // Task to write data to SPI data register
  task write_spi_data(input logic [15:0] data);
    write_reg(SSPDR_ADDR, data);
  endtask
  
  // Task to read data from SPI data register
  task read_spi_data(output logic [15:0] data);
    read_reg(SSPDR_ADDR, data);
  endtask
  
  // Task to check status register
  task check_status(output logic tfe, tnf, rne, rff, bsy);
    logic [15:0] status;
    
    read_reg(SSPSR_ADDR, status);
    tfe = status[0];  // TX FIFO empty
    tnf = status[1];  // TX FIFO not full
    rne = status[2];  // RX FIFO not empty
    rff = status[3];  // RX FIFO full
    bsy = status[4];  // Busy
    
    `uvm_info(get_type_name(), $sformatf("Status: TFE=%0b, TNF=%0b, RNE=%0b, RFF=%0b, BSY=%0b", 
              tfe, tnf, rne, rff, bsy), UVM_MEDIUM)
  endtask
  
  // Task to wait for SPI to be idle
  task wait_for_idle();
    logic tfe, tnf, rne, rff, bsy;
    
    do begin
      check_status(tfe, tnf, rne, rff, bsy);
      if (bsy) #100ns;
    end while (bsy);
    
    `uvm_info(get_type_name(), "SPI is idle", UVM_MEDIUM)
  endtask
  
endclass : apb_base_seq

`endif // APB_BASE_SEQ_SV
