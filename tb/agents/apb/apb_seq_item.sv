// APB Sequence Item
`ifndef APB_SEQ_ITEM_SV
`define APB_SEQ_ITEM_SV

class apb_seq_item extends uvm_sequence_item;
  
  // Transaction fields
  rand apb_trans_type_e trans_type;
  rand logic [11:0]     addr;
  rand logic [15:0]     data;
  logic [15:0]          rdata;
  logic                 slverr;
  
  // Constraints
  constraint addr_c {
    addr[1:0] == 2'b00;  // Word aligned addresses
  }
  
  // UVM Factory registration
  `uvm_object_utils_begin(apb_seq_item)
    `uvm_field_enum(apb_trans_type_e, trans_type, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(data, UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(rdata, UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(slverr, UVM_ALL_ON)
  `uvm_object_utils_end
  
  // Constructor
  function new(string name = "apb_seq_item");
    super.new(name);
  endfunction
  
  // Convert to string for printing
  function string convert2string();
    string s;
    s = super.convert2string();
    s = {s, $sformatf("\nType: %s", trans_type.name())};
    s = {s, $sformatf("\nAddr: 0x%0h", addr)};
    if (trans_type == APB_WRITE)
      s = {s, $sformatf("\nData: 0x%0h", data)};
    else
      s = {s, $sformatf("\nRData: 0x%0h", rdata)};
    s = {s, $sformatf("\nSlvErr: %0b", slverr)};
    return s;
  endfunction
  
endclass : apb_seq_item

`endif // APB_SEQ_ITEM_SV
