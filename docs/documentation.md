# Synchronous FIFO RTL & UVM 1.2 Verification Documentation

> **PDF Version:** For the complete formatted 8-page technical verification report (including vector RTL/UVM block diagrams and Matplotlib coverage/occupancy plots), see [`FIFO_UVM_Verification_Documentation.pdf`](FIFO_UVM_Verification_Documentation.pdf).

## 1. Overview & Verification Summary
- **DUT:** Parameterized synchronous circular-buffer FIFO (`rtl/fifo_design.v`), instantiated with `DATA_WIDTH = 8`, `DEPTH = 16`, `PTR_WIDTH = 4`.
- **Methodology:** IEEE 1800.2 / UVM 1.2 + Concurrent SystemVerilog Assertions (`tb/fifo_sva.sv`).
- **Simulator:** Siemens QuestaSim-64 2025.2 (`qrun`), `1ns/1ns` timescale, 100 MHz clock (`10 ns` period).
- **Simulation Result:** **52 / 52** scoreboard checks passed (`0` failures), **100.00%** functional coverage (`fifo_cg`), **0** SVA failures, **0** `UVM_ERROR`/`UVM_WARNING`/`UVM_FATAL`, final occupancy `0` at `765 ns`.

## 2. FIFO RTL Microarchitecture
- **Storage:** `logic [DATA_WIDTH-1:0] mem [0:DEPTH-1]` (16 x 8-bit circular array).
- **Pointers & Occupancy Counter:** `wr_ptr[3:0]` and `rd_ptr[3:0]` wrap explicitly at `DEPTH - 1`; 5-bit `count[4:0]` tracks `0..16` occupancy states unambiguously.
- **Combinational Status & FWFT Output:**
  - `full = (count == DEPTH)`
  - `empty = (count == 0)`
  - `dout = mem[rd_ptr]` (First-Word Fall-Through)
- **Protection Logic:** Writes execute only when `wr_en && !full`; reads execute only when `rd_en && !empty`. Simultaneous read/write (`2'b11`) advances both pointers while holding `count` constant.

## 3. UVM 1.2 Testbench Hierarchy
- `fifo_top` (`tb/testbench.sv`): Instantiates DUT, `fifo_if`, `fifo_sva`, 100 MHz clock, VCD dump (`fifo.vcd`), publishes virtual interface via `uvm_config_db`, and calls `run_test("fifo_test")`.
- `fifo_test` (`tb/uvm/fifo_test.svh`): Holds synchronous reset (`rst = 1`) for 2 `negedge clk` cycles (`0–20 ns`), starts `fifo_boundary_seq`, and drains 2 rising edges before dropping objection (`765 ns`).
- `fifo_env` (`tb/uvm/fifo_env.svh`): Instantiates `fifo_agent` and `fifo_scoreboard`, connecting `agent.mon.ap` to `scb.analysis_export`.
- `fifo_agent` (`tb/uvm/fifo_agent.svh`): Active agent connecting `drv.seq_item_port` to `seqr.seq_item_export`.
- `fifo_driver` (`tb/uvm/fifo_driver.svh`): Negedge-drive (`valid = 1`), posedge-sample hold, followed by a 1-cycle idle spacer (`valid = 0`).
- `fifo_monitor` (`tb/uvm/fifo_monitor.svh`): Samples on `posedge clk` when `!vif.rst && vif.valid`, updates `fifo_cg`, and broadcasts transactions via `uvm_analysis_port`.
- `fifo_scoreboard` (`tb/uvm/fifo_sb.svh`): Golden queue model (`bit [7:0] model_queue[$]`) checking `full`/`empty` flags (36 checks) and FWFT read data (`model_queue[0]`, 16 checks) using 4-state equality (`===`).

## 4. Boundary Sequence (`fifo_boundary_seq`) Phases

| Phase | Samples | Time Window | Stimulus & Verification Goal |
|---|---|---|---|
| **P0: Reset** | — | `0 – 20 ns` | `rst = 1` clears pointers/counter (`empty=1, full=0`). |
| **P1: Underflow Guard** | #1 | `40 – 45 ns` | Read on empty FIFO (`wr=0, rd=1`); rejected cleanly. Coverage: `46.67%`. |
| **P2: Full Fill** | #2 – #17 | `60 – 365 ns` | 16 writes (`0x10..0x1F`); `wr_ptr` wraps `F -> 0`, `full` asserts. Coverage: `83.33%`. |
| **P3: Overflow Guard** | #18 – #19 | `380 – 405 ns` | 2 full-state writes (`0xAA`, `0xFF`); rejected cleanly without corrupting `mem[0]`. Coverage: `93.33% -> 100.00%`. |
| **P4: Full Drain** | #20 – #35 | `420 – 725 ns` | 16 reads verify exact FIFO order `0x10..0x1F` (`16/16 DATA CHECK PASS`); `rd_ptr` wraps `F -> 0`. |
| **P5: Post-Drain Guard** | #36 | `740 – 745 ns` | Read on empty FIFO rejected; final occupancy = `0`. |

## 5. SVA Assertions & Functional Coverage

### Concurrent Assertions (`tb/fifo_sva.sv`)
- `a_full_empty_exclusive`: `!(full && empty)` — **PASS (0 failures)**
- `a_rejected_empty_read`: `(empty && rd_en && !wr_en) |=> empty` — **PASS (0 failures)**
- `a_rejected_full_write`: `(full && wr_en && !rd_en) |=> full` — **PASS (0 failures)**
- Cover properties: `c_write`, `c_read`, `c_full`, `c_empty`, `c_simultaneous`.

### Functional Covergroup (`fifo_cg`)
- `cp_wr` (`write_off`, `write_on`): **100%**
- `cp_rd` (`read_off`, `read_on`): **100%**
- `cp_full` (`not_full`, `full_bin`): **100%**
- `cp_empty` (`not_empty`, `empty_bin`): **100%**
- `cp_data` (`zero=8'h00`, `max=8'hFF`, `middle=[8'h01:8'hFE]`): **100%**

## 6. Known Warnings & Future Enhancements
1. **Lint Warning `(vlog-2240)` at `tb/uvm/fifo_sb.svh:78`:** Cast `model_queue.pop_front()` to `void'(model_queue.pop_front());` to achieve zero compile/optimize warnings.
2. **Constrained-Random Regression:** Add a random sequence exercising `fifo_seq_item`'s existing `control_c` and `data_c` constraints to hit `c_simultaneous` (`wr_en && rd_en && !full && !empty`).
3. **Cross-Coverage & Write-Gated Data Coverage:** Add `cross cp_wr, cp_rd, cp_full, cp_empty` and gate `cp_data` with `iff (wr && !f)`.
4. **Mid-Operation Reset & Parameter Sweeps:** Verify reset mid-fill and non-power-of-two depths (`DEPTH = 6, 10, 12`).
