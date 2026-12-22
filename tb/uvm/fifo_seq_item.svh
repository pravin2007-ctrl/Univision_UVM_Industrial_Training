class fifo_seq_item extends uvm_sequence_item;

        rand bit wr_en;
        rand bit rd_en;
        rand bit [7:0] din;

        bit [7:0] dout;
        bit full;
        bit empty;

        `uvm_object_utils_begin(fifo_seq_item)
            `uvm_field_int(wr_en, UVM_ALL_ON)
            `uvm_field_int(rd_en, UVM_ALL_ON)
            `uvm_field_int(din, UVM_ALL_ON)
            `uvm_field_int(dout, UVM_ALL_ON)
            `uvm_field_int(full, UVM_ALL_ON)
            `uvm_field_int(empty, UVM_ALL_ON)
        `uvm_object_utils_end

        function new(string name = "fifo_seq_item");
            super.new(name);
        endfunction

        constraint control_c {
            wr_en dist {0 := 40, 1 := 60};
            rd_en dist {0 := 40, 1 := 60};
        }

        constraint data_c {
            din dist {
                8'h00 := 10,
                8'hFF := 10,
                [8'h01:8'hFE] :/ 80
            };
        }

 endclass

