// System Tests Collection
// Tests for PCLK, Reset functionality
`ifndef SYSTEM_TESTS_SV
`define SYSTEM_TESTS_SV

// System PCLK Toggle Test
class system_pclk_toggle_test extends spi_base_test;
  `uvm_component_utils(system_pclk_toggle_test)
  
  function new(string name = "system_pclk_toggle_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    system_pclk_toggle_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting System PCLK Toggle Test", UVM_LOW)
    seq = system_pclk_toggle_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

// Reset Full Sequence Test
class reset_full_sequence_test extends spi_base_test;
  `uvm_component_utils(reset_full_sequence_test)
  
  function new(string name = "reset_full_sequence_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    reset_full_sequence_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting Reset Full Sequence Test", UVM_LOW)
    seq = reset_full_sequence_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

`endif // SYSTEM_TESTS_SV
