// Interrupt Tests Collection
// Tests for SSP interrupt functionality
`ifndef INTERRUPT_TESTS_SV
`define INTERRUPT_TESTS_SV

// SSP TX Interrupt Assert Test
class intr_ssptxintr_assert_test extends spi_base_test;
  `uvm_component_utils(intr_ssptxintr_assert_test)
  
  function new(string name = "intr_ssptxintr_assert_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    intr_ssptxintr_assert_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting SSP TX Interrupt Assert Test", UVM_LOW)
    seq = intr_ssptxintr_assert_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

`endif // INTERRUPT_TESTS_SV
