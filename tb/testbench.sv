// Code your testbench here
// or browse Examples

`include "fifo_design.v"
`include "fifo_interface.sv"
`include "fifo_sva.sv"
`include "fifo_pkg.sv"

module fifo_top;

    import uvm_pkg::*;
    import fifo_pkg::*;

    bit clk = 0;

    fifo_if vif(clk);

    // DUT
    fifo #(
        .DATA_WIDTH(8),
        .DEPTH(16)
    ) dut (
        .clk(clk),
        .rst(vif.rst),
        .wr_en(vif.wr_en),
        .rd_en(vif.rd_en),
        .din(vif.din),
        .dout(vif.dout),
        .full(vif.full),
        .empty(vif.empty)
    );

    // Assertions
    fifo_sva assert_inst (
        .clk(clk),
        .rst(vif.rst),
        .wr_en(vif.wr_en),
        .rd_en(vif.rd_en),
        .full(vif.full),
        .empty(vif.empty)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Initialize interface signals at time 0
    initial begin
        vif.rst   = 1'b1;
        vif.wr_en = 1'b0;
        vif.rd_en = 1'b0;
        vif.din   = 0;
        vif.valid = 1'b0;
    end

    // Start UVM at time 0
    initial begin
        $display("TOP: run_test called at time %0t", $time);

        uvm_config_db #(virtual fifo_if)::set(
            null, "*", "vif", vif
        );

        run_test("fifo_test");
    end
  
    initial begin
      $dumpfile("fifo.vcd");
      $dumpvars(0,fifo_top);
    end
  
endmodule