class fifo_boundary_seq extends uvm_sequence #(fifo_seq_item);
  `uvm_object_utils(fifo_boundary_seq)

  function new(string name = "fifo_boundary_seq");
    super.new(name);
  endfunction

  task body();
    fifo_seq_item tr;
    `uvm_info("SEQ", "FIFO boundary sequence started", UVM_MEDIUM)

    // 1. Perform a read operation when FIFO is empty (after reset)
    tr = fifo_seq_item::type_id::create("tr");
    start_item(tr);
    tr.wr_en = 0;
    tr.rd_en = 1;
    tr.din   = 0;
    finish_item(tr);

    // 2. Write 16 different data values into FIFO (fills a 16-deep FIFO)
    for (int i = 0; i < 16; i++) begin
      tr = fifo_seq_item::type_id::create("tr");
      start_item(tr);
      tr.wr_en = 1;
      tr.rd_en = 0;
      tr.din   = 8'h10 + i; // 16 distinct values (0x10 to 0x1F)
      finish_item(tr);
    end

    // 3. Attempt one additional write when FIFO is full
    tr = fifo_seq_item::type_id::create("tr");
    start_item(tr);
    tr.wr_en = 1;
    tr.rd_en = 0;
    tr.din   = 8'hAA;
    finish_item(tr);
    
    
    tr = fifo_seq_item::type_id::create("tr");
    start_item(tr);
    tr.wr_en = 1;
    tr.rd_en = 0;
    tr.din   = 8'hFF;
    finish_item(tr);

    // 4. Read all 16 values
    for (int i = 0; i < 16; i++) begin
      tr = fifo_seq_item::type_id::create("tr");
      start_item(tr);
      tr.wr_en = 0;
      tr.rd_en = 1;
      tr.din   = 0;
      finish_item(tr);
    end

    // 5. Attempt another read when FIFO is empty
    tr = fifo_seq_item::type_id::create("tr");
    start_item(tr);
    tr.wr_en = 0;
    tr.rd_en = 1;
    tr.din   = 0;
    finish_item(tr);

    `uvm_info("SEQ", "FIFO boundary sequence completed", UVM_MEDIUM)
  endtask
endclass
