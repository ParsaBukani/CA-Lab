# CA5 simulation

ARM has only `clk` and `rst` ports. The testbench generates a 10 ns clock,
releases reset at 21 ns, and pauses after 4 us. There are no result checks or
register copies. Inspect the actual register file: `ARM_tb/dut/id_stage/rf/regs`.

In ModelSim's Transcript (use your repository path):

```tcl
cd C:/path/to/CA-Lab/CA5/Simulation
do run.do
```

The script runs 4 us and adds the register array to the waveform. Expand `regs`
and use signed decimal radix. Expected final R0–R6 from the PDF:

```text
1024, -2147483648, -1073741824, 41, 8192, -123, 10
```

In a fresh Vivado Tcl session:

```tcl
source C:/path/to/CA-Lab/CA5/Simulation/run_vivado.tcl
```

It runs the same stimulus and shows the actual register array. For manual setup,
use ARM_tb as the simulation top and run 4 us. Exclude ARM_FPGA_wrapper.v and
debouncer.vhd from behavioral simulation. The board wrapper now connects only
the debounced reset and clock; the previous debug-port ILA instance is removed.

Icarus compile/run: `sh CA5/Simulation/run_iverilog.sh` (Icarus must be on PATH).
ModelSim/Vivado execution and FPGA synthesis were not verified here.
