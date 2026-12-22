class fifo_driver extends uvm_driver #(fifo_seq_item);

        `uvm_component_utils(fifo_driver)

        virtual fifo_if vif;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if (!uvm_config_db #(virtual fifo_if)::get(
                this, "", "vif", vif
            ))
                `uvm_fatal("DRV", "Virtual interface not found")
        endfunction

        task run_phase(uvm_phase phase);
            fifo_seq_item tr;

            vif.wr_en = 0;
            vif.rd_en = 0;
            vif.din   = 0;
            vif.valid = 0;

            forever begin
                seq_item_port.get_next_item(tr);

                @(negedge vif.clk);

                vif.wr_en = tr.wr_en;
                vif.rd_en = tr.rd_en;
                vif.din   = tr.din;
                vif.valid = 1;

                `uvm_info("DRV",
                    $sformatf("WRITE=%0b READ=%0b DIN=%h",
                    tr.wr_en, tr.rd_en, tr.din),
                    UVM_MEDIUM)

                // Allow DUT and monitor to sample this transaction
                @(posedge vif.clk);

                seq_item_port.item_done();

                // Insert an idle cycle between transactions
                @(negedge vif.clk);

                vif.wr_en = 0;
                vif.rd_en = 0;
                vif.valid = 0;
            end
        endtask

 endclass
