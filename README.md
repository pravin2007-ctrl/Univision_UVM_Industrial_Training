# Synchronous FIFO RTL & UVM 1.2 Verification Environment

Parameterized synchronous **First-In, First-Out (FIFO)** RTL design (`DATA_WIDTH = 8`, `DEPTH = 16`, First-Word Fall-Through) verified with a layered **UVM 1.2** testbench, **SystemVerilog Assertions (SVA)**, functional coverage (`fifo_cg`), and a self-checking golden reference scoreboard in **Siemens QuestaSim-64 2025.2**.

**EDA Playground Project:** https://www.edaplayground.com/x/j_qG

---

## Verification Sign-Off Summary

| Metric | Result |
|---|---|
| **Simulator** | Siemens QuestaSim-64 2025.2 (`qrun`, UVM 1.2 / `QUESTA_UVM-1.2.3`) |
| **Clock / Run Time** | 100 MHz (`10 ns` period, `1ns/1ns` timescale), `0 – 765 ns` |
| **Transactions Verified** | 36 directed boundary transactions (`fifo_boundary_seq`) |
| **Scoreboard Checks** | **52 PASS / 0 FAIL** (36 flag checks + 16 read data checks; final occupancy = `0`) |
| **Functional Coverage** | **100.00%** (`fifo_cg`: 5 coverpoints, 11/11 bins hit by `t = 405 ns`) |
| **SVA Assertions** | 3 concurrent assertions — **0 failures** |
| **UVM Report Summary** | `UVM_INFO: 153`, `UVM_WARNING: 0`, `UVM_ERROR: 0`, `UVM_FATAL: 0` |

---

## Repository Structure

```text
fifo-uvm-verification/
├── rtl/
│   └── fifo_design.v                        # Parameterized synchronous FWFT FIFO RTL
├── tb/
│   ├── fifo_interface.sv                    # Virtual interface (fifo_if) with valid strobe
│   ├── fifo_sva.sv                          # 3 SVA assertions + 5 cover properties
│   ├── fifo_pkg.sv                          # UVM verification package
│   ├── testbench.sv                         # Top module (fifo_top): DUT, SVA, clock, VCD, run_test
│   └── uvm/
│       ├── fifo_seq_item.svh                # Transaction item + constrained-random distributions
│       ├── fifo_seq.svh                     # Directed boundary sequence (36 txns)
│       ├── fifo_sequencer.svh               # UVM sequencer
│       ├── fifo_driver.svh                  # Negedge-drive / posedge-sample driver
│       ├── fifo_monitor.svh                 # Passive monitor + fifo_cg functional covergroup
│       ├── fifo_sb.svh                      # Queue-based golden reference scoreboard
│       ├── fifo_agent.svh                   # Active UVM agent (seqr + drv + mon)
│       ├── fifo_env.svh                     # Verification environment (agent + scoreboard)
│       └── fifo_test.svh                    # Top-level UVM test (reset + boundary sequence)
├── sim/
│   ├── qrun.log                             # Full QuestaSim-64 2025.2 simulation output log
│   └── run_sim.sh                           # Portable QuestaSim/VCS simulation runner
├── waveforms/
│   ├── fifo.vcd                             # Raw VCD waveform (0–765 ns)
│   └── waveform.png                         # EPWave waveform capture
├── docs/
│   ├── FIFO_UVM_Verification_Documentation.pdf  # Complete 8-page technical report
│   └── documentation.md                     # Markdown technical documentation
├── .gitignore
└── README.md
```

---

## DUT Specification (`rtl/fifo_design.v`)

| Signal / Parameter | Direction / Kind | Width / Default | Description |
|---|---|---|---|
| `DATA_WIDTH` | Parameter | `8` | Data bus width |
| `DEPTH` | Parameter | `16` | Number of circular storage entries |
| `PTR_WIDTH` | Parameter | `$clog2(DEPTH) = 4` | Write/read pointer width |
| `clk` | Input | 1 | System clock (rising-edge triggered) |
| `rst` | Input | 1 | Synchronous active-high reset |
| `wr_en` | Input | 1 | Write enable (gated internally by `!full`) |
| `rd_en` | Input | 1 | Read enable (gated internally by `!empty`) |
| `din` | Input | `[7:0]` | Input write data |
| `dout` | Output | `[7:0]` | Combinational FWFT read data (`mem[rd_ptr]`) |
| `full` | Output | 1 | High when `count == DEPTH` (16) |
| `empty` | Output | 1 | High when `count == 0` |

---

## Output Waveform (`0 ns – 765 ns`)

![FIFO UVM Simulation Waveform](waveforms/waveform.png)

*Raw VCD available at [`waveforms/fifo.vcd`](waveforms/fifo.vcd) (open with GTKWave or EPWave). Orange cursor at `425 ns` marks the first read (`0x10`) from full capacity, transitioning `full: 1 → 0`, `count: 0x10 → 0x0F`, and `dout: 0x10 → 0x11`.*

---

## Simulation Output Excerpt

Full simulation transcript available in [`sim/qrun.log`](sim/qrun.log).

```text
UVM_INFO fifo_monitor.svh(108) @ 765: uvm_test_top.env.agent.mon [COVERAGE] FIFO Functional Coverage = 100.00%
UVM_INFO fifo_sb.svh(90) @ 765: uvm_test_top.env.scb [SCB] PASS=52 FAIL=0
UVM_INFO fifo_sb.svh(95) @ 765: uvm_test_top.env.scb [SCB] Final model occupancy=0
--- UVM Report Summary ---
UVM_INFO    : 153
UVM_WARNING :   0
UVM_ERROR   :   0
UVM_FATAL   :   0
```

---

## Documentation

- **Full Technical Verification Report (8 pages, PDF):** [`docs/FIFO_UVM_Verification_Documentation.pdf`](docs/FIFO_UVM_Verification_Documentation.pdf) — Includes RTL & UVM architecture diagrams, truth tables, SVA matrix, coverage & occupancy telemetry plots, waveform walkthrough, and verification closure roadmap.
- **Markdown Reference Documentation:** [`docs/documentation.md`](docs/documentation.md)

---

## How to Run

### 1. EDA Playground (Zero Setup)
Open [https://www.edaplayground.com/x/j_qG](https://www.edaplayground.com/x/j_qG) and click **Run**.

### 2. Local Simulation (Siemens QuestaSim)
```bash
chmod +x sim/run_sim.sh
./sim/run_sim.sh
```
Or invoke `qrun` directly from the repository root:
```bash
qrun -batch -access=rw+/. -uvmhome uvm-1.2 -timescale 1ns/1ns -mfcu \
  +incdir+rtl +incdir+tb +incdir+tb/uvm tb/testbench.sv -do "run -all; exit"
```

### 3. Local Simulation (Synopsys VCS)
```bash
vcs -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ns \
  +incdir+rtl +incdir+tb +incdir+tb/uvm tb/testbench.sv -o simv
./simv +UVM_TESTNAME=fifo_test
```

### 4. View Waveform Locally
```bash
gtkwave waveforms/fifo.vcd
```
