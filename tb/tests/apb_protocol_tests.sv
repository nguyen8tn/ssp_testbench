// APB Protocol Tests Collection
// Tests for APB bus protocol compliance
`ifndef APB_PROTOCOL_TESTS_SV
`define APB_PROTOCOL_TESTS_SV

// APB PSEL Assert Test
class apb_psel_assert_test extends spi_base_test;
  `uvm_component_utils(apb_psel_assert_test)
  
  function new(string name = "apb_psel_assert_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    apb_psel_assert_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting APB PSEL Assert Test", UVM_LOW)
    seq = apb_psel_assert_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

// APB PENABLE Timing Test
class apb_penable_timing_test extends spi_base_test;
  `uvm_component_utils(apb_penable_timing_test)
  
  function new(string name = "apb_penable_timing_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    apb_penable_timing_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting APB PENABLE Timing Test", UVM_LOW)
    seq = apb_penable_timing_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

`endif // APB_PROTOCOL_TESTS_SV
