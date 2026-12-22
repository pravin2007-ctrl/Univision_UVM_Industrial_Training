module fifo_sva (
    input logic clk,
    input logic rst,
    input logic wr_en,
    input logic rd_en,
    input logic full,
    input logic empty
);

    //FIFO cannot be FULL and EMPTY together
    a_full_empty_exclusive:
    assert property (
        @(posedge clk)
        disable iff (rst)
      !(full && empty))
    else
        $error("FIFO cannot be FULL and EMPTY together");

    //Read request when FIFO is empty must be rejected
    a_rejected_empty_read:
    assert property (
        @(posedge clk)
        disable iff (rst)
        (empty && rd_en && !wr_en)
        |=> empty)
    else
        $error("FIFO EMPTY read assertion FAILED");

    //Write request when FIFO is full must be rejected
    a_rejected_full_write:
    assert property (
        @(posedge clk)
        disable iff (rst)
        (full && wr_en && !rd_en)
        |=> full)
    else
        $error("FIFO FULL write assertion FAILED");

    // =========================================
    // COVER PROPERTIES
    // =========================================
      
    c_write:
    cover property (
        @(posedge clk)
        disable iff (rst)
        wr_en && !full);

    c_read:
    cover property (
        @(posedge clk)
        disable iff (rst)
        rd_en && !empty);

    c_full:
    cover property (
        @(posedge clk)
        disable iff (rst)
        full);

    c_empty:
    cover property (
        @(posedge clk)
        disable iff (rst)
        empty);

    c_simultaneous:
    cover property (
        @(posedge clk)
        disable iff (rst)
        wr_en && rd_en && !full && !empty);

endmodule