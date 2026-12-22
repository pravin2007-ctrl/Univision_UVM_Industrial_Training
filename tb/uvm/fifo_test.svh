class fifo_test extends uvm_test;

  `uvm_component_utils(fifo_test)

  fifo_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = fifo_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    fifo_boundary_seq seq; // Updated class name

    phase.raise_objection(this);

    `uvm_info("TEST", "FIFO TEST STARTED", UVM_NONE)

    // Assert reset
    env.agent.drv.vif.rst = 1'b1;

    // Hold reset for two clock cycles
    repeat (2)
      @(negedge env.agent.drv.vif.clk);

    // Deassert reset
    env.agent.drv.vif.rst = 1'b0;

    `uvm_info("TEST", "RESET DEASSERTED", UVM_NONE)

    // Wait one clock edge
    @(negedge env.agent.drv.vif.clk);

    // Start boundary sequence
    seq = fifo_boundary_seq::type_id::create("seq"); // Updated class name
    seq.start(env.agent.seqr);

    // Allow final transactions to complete
    repeat (2)
      @(posedge env.agent.drv.vif.clk);

    `uvm_info("TEST", "FIFO TEST COMPLETED", UVM_NONE)

    phase.drop_objection(this);
  endtask

endclass
