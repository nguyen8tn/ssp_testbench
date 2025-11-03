// Communication Tests Collection
// Tests for SSP communication functionality
`ifndef COMMUNICATION_TESTS_SV
`define COMMUNICATION_TESTS_SV

// SSP Clock Output Toggle Test
class comm_sspclkout_toggle_test extends spi_base_test;
  `uvm_component_utils(comm_sspclkout_toggle_test)
  
  function new(string name = "comm_sspclkout_toggle_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  task run_phase(uvm_phase phase);
    comm_sspclkout_toggle_seq seq;
    phase.raise_objection(this);
    
    `uvm_info(get_type_name(), "Starting SSP Clock Output Toggle Test", UVM_LOW)
    seq = comm_sspclkout_toggle_seq::type_id::create("seq");
    seq.start(env.apb_agt.sequencer);
    
    phase.drop_objection(this);
  endtask
endclass

`endif // COMMUNICATION_TESTS_SV
