// SPI Sequence Item
`ifndef SPI_SEQ_ITEM_SV
`define SPI_SEQ_ITEM_SV

class spi_seq_item extends uvm_sequence_item;
  
  // Transaction fields
  rand logic [15:0] data;        // SPI data
  rand int          data_size;   // Data size (4-16 bits)
  logic             frame_sync;  // Frame synchronization signal
  time              timestamp;   // Transaction timestamp
  
  // Constraints
  constraint data_size_c {
    data_size inside {[4:16]};
  }
  
  // UVM Factory registration
  `uvm_object_utils_begin(spi_seq_item)
    `uvm_field_int(data, UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(data_size, UVM_ALL_ON)
    `uvm_field_int(frame_sync, UVM_ALL_ON)
  `uvm_object_utils_end
  
  // Constructor
  function new(string name = "spi_seq_item");
    super.new(name);
  endfunction
  
  // Convert to string
  function string convert2string();
    string s;
    s = super.convert2string();
    s = {s, $sformatf("\nData: 0x%0h", data)};
    s = {s, $sformatf("\nData Size: %0d bits", data_size)};
    s = {s, $sformatf("\nFrame Sync: %0b", frame_sync)};
    return s;
  endfunction
  
endclass : spi_seq_item

`endif // SPI_SEQ_ITEM_SV
