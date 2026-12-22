class fifo_scoreboard extends uvm_scoreboard;

        `uvm_component_utils(fifo_scoreboard)

        uvm_analysis_imp #(fifo_seq_item, fifo_scoreboard) analysis_export;

        bit [7:0] model_queue[$];

        int pass_count = 0;
        int fail_count = 0;

        localparam int DEPTH = 16;

        function new(string name, uvm_component parent);
            super.new(name, parent);

            analysis_export = new("analysis_export", this);
        endfunction

        function void write(fifo_seq_item tr);
            bit model_full;
            bit model_empty;

            bit write_accept;
            bit read_accept;

            bit [7:0] expected_data;

            model_full  = (model_queue.size() == DEPTH);
            model_empty = (model_queue.size() == 0);

            // Check status flags
            if ((tr.full === model_full) &&
                (tr.empty === model_empty)) begin
                pass_count++;

                `uvm_info("SCB", "FLAG CHECK PASS", UVM_MEDIUM)
            end
          
            else begin
                fail_count++;

                `uvm_error("SCB",
                    $sformatf(
                    "FLAG MISMATCH DUT FULL/EMPTY=%0b/%0b MODEL=%0b/%0b",
                    tr.full, tr.empty, model_full, model_empty))
            end

            write_accept = tr.wr_en && !model_full;
            read_accept  = tr.rd_en && !model_empty;

            // Check read data
            if (read_accept) begin
                expected_data = model_queue[0];

                if (tr.dout === expected_data) begin
                    pass_count++;

                    `uvm_info("SCB",
                        $sformatf(
                        "DATA CHECK PASS ACTUAL=%h EXPECTED=%h",
                        tr.dout, expected_data),
                        UVM_MEDIUM)
                  `uvm_info("SCBcheck",
                    $sformatf(
                    "\n \n FLAG value DUT FULL/EMPTY=%0b/%0b MODEL=%0b/%0b",
                      tr.full, tr.empty, model_full, model_empty),UVM_MEDIUM)
                end
                else begin
                    fail_count++;

                    `uvm_error("SCB",
                        $sformatf(
                        "DATA MISMATCH ACTUAL=%h EXPECTED=%h",
                        tr.dout, expected_data))
                end

                model_queue.pop_front();
            end

            // Update reference queue
            if (write_accept)
                model_queue.push_back(tr.din);

        endfunction

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);

            `uvm_info("SCB",
                $sformatf("PASS=%0d FAIL=%0d",
                pass_count, fail_count),
                UVM_NONE)

            `uvm_info("SCB",
                $sformatf("Final model occupancy=%0d",
                model_queue.size()),
                UVM_NONE)

            if (fail_count != 0)
                `uvm_error("SCB", "FIFO SCOREBOARD FAILED")
        endfunction

 endclass
