#!/usr/bin/env bash
set -euo pipefail

# Portable simulation script for Synchronous FIFO UVM 1.2 Testbench
# Usage: ./sim/run_sim.sh [questa|vcs]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TOOL="${1:-questa}"

cd "${ROOT_DIR}"

case "${TOOL}" in
  questa)
    echo "[INFO] Running Siemens QuestaSim (qrun) with UVM 1.2..."
    qrun -batch -access=rw+/. -uvmhome uvm-1.2 -timescale 1ns/1ns -mfcu       +incdir+rtl +incdir+tb +incdir+tb/uvm       tb/testbench.sv       -l sim/qrun.log       -do "run -all; exit"
    if [[ -f fifo.vcd ]]; then
      mv -f fifo.vcd waveforms/fifo.vcd
    fi
    ;;
  vcs)
    echo "[INFO] Running Synopsys VCS with UVM 1.2..."
    vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ns       +incdir+rtl +incdir+tb +incdir+tb/uvm       tb/testbench.sv -o simv
    ./simv +UVM_TESTNAME=fifo_test | tee sim/vcs.log
    if [[ -f fifo.vcd ]]; then
      mv -f fifo.vcd waveforms/fifo.vcd
    fi
    ;;
  *)
    echo "Usage: $0 [questa|vcs]" >&2
    exit 1
    ;;
esac
