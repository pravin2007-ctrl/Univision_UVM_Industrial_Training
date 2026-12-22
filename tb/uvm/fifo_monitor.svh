class fifo_monitor extends uvm_monitor;
  
        int unsigned sample_count = 0;

        `uvm_component_utils(fifo_monitor)

        virtual fifo_if vif;    

        uvm_analysis_port #(fifo_seq_item) ap;

        covergroup fifo_cg with function sample(
            bit wr, bit rd,
            bit f, bit e,
            bit [7:0] data
        );

            option.per_instance = 1;

            cp_wr: coverpoint wr {
                bins write_off = {0};
                bins write_on  = {1};
            }

            cp_rd: coverpoint rd {
                bins read_off = {0};
                bins read_on  = {1};
            }

            cp_full: coverpoint f {
                bins not_full = {0};
                bins full_bin = {1};
            }

            cp_empty: coverpoint e {
                bins not_empty = {0};
                bins empty_bin = {1};
            }

            cp_data: coverpoint data {
                bins zero = {8'h00};
                bins max  = {8'hFF};
                bins middle = {[8'h01:8'hFE]};
            }

        endgroup

        function new(string name, uvm_component parent);
            super.new(name, parent);

            ap = new("ap", this);
            fifo_cg = new();
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if (!uvm_config_db #(virtual fifo_if)::get(
                this, "", "vif", vif
            ))
                `uvm_fatal("MON", "Virtual interface not found")
        endfunction

        task run_phase(uvm_phase phase);

          fifo_seq_item tr;

          forever begin

          @(posedge vif.clk);

            if (!vif.rst && vif.valid) begin
              tr = fifo_seq_item::type_id::create("tr");

              tr.wr_en = vif.wr_en;
              tr.rd_en = vif.rd_en;
              tr.din   = vif.din;

              tr.dout  = vif.dout;
              tr.full  = vif.full;
              tr.empty = vif.empty;

              // Sample functional coverage
              fifo_cg.sample(
                tr.wr_en,
                tr.rd_en,
                tr.full,
                tr.empty,
                tr.din
              );

              sample_count++;

              `uvm_info("MON_DEBUG",
                 $sformatf(
                 " SAMPLE COUNT=%0d COVERAGE=%0.2f%%",
                 sample_count,
                 fifo_cg.get_coverage()),
                 UVM_NONE)

              ap.write(tr);
           end
         end          
      endtask
          
        function void report_phase(uvm_phase phase);
            super.report_phase(phase);

            `uvm_info("COVERAGE",
                $sformatf("FIFO Functional Coverage = %0.2f%%",
                fifo_cg.get_coverage()),
                UVM_NONE)
        endfunction

 endclass
