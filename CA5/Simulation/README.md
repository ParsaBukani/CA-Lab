# CA5 simulation

ARM has only `clk` and `rst` ports. The testbench generates a 10 ns clock,
releases reset at 21 ns, and pauses after 4 us. There are no result checks or
register copies. Inspect the actual register file: `ARM_tb/dut/id_stage/rf/regs`.

In ModelSim's Transcript (use your repository path):

```tcl
cd C:/path/to/CA-Lab/CA5/Simulation
do run.do
```

For paths containing spaces, put braces around the path, for example:
`cd {G:/My Drive/Semester 7/CA Lab/CA-Lab/CA5/Simulation}`.

The script rebuilds and remaps the local work library, and uses `-novopt` to
bypass the optimizer crash reported by older ModelSim installations. Launch it
with `do run.do`, rather than the GUI's default `vsim work.ARM_tb` command.
This is a workaround; the crash's root cause has not been established.
If your version rejects `-novopt`, replace the script's `vsim` line with
`vsim -onfinish stop -voptargs=+acc work.ARM_tb` and use an updated ModelSim/Questa
installation if optimization still crashes. If rebuilding still fails, try a
local checkout such as `C:/CA-Lab` outside Google Drive and provide the ModelSim
version and complete warnings.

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
