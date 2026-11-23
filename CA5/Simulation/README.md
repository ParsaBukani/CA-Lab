# CA5 simulation

`ARM_tb.v` resets the processor, runs the 47-instruction PDF program, waits for
its final branch, and prints actual versus expected R0–R6 values with PASS/FAIL.
The processor and instruction ROM are unchanged by the testbench simplification.

Expected final signed values:

```text
R0=1024  R1=-2147483648  R2=-1073741824
R3=41    R4=8192         R5=-123  R6=10
```

Only R1–R4 form the sorted sequence. Intermediate instructions, writeback values,
flags, and hazard signals can be inspected in the waveform; the automatic check
covers final registers only.

## ModelSim / Questa

In the Transcript, use your local repository path:

```tcl
cd C:/path/to/CA-Lab/CA5/Simulation
do run.do
```

Look for PASS in the Transcript. The wave window shows the registers and pipeline
signals. Use signed decimal radix to compare negative values with the PDF.

## Vivado

In a fresh Vivado Tcl session:

```tcl
source C:/path/to/CA-Lab/CA5/Simulation/run_vivado.tcl
```

The script creates a behavioral simulation project and runs the same testbench.
Look for PASS and inspect R0–R6. No ILA IP or FPGA wrapper is needed for simulation.

## Icarus

From the repository root, with Icarus on PATH:

```sh
sh CA5/Simulation/run_iverilog.sh +vcd
```

In the provided workspace, first source `/workspace/ca-lab-tools/activate.sh`.
The simplified testbench passes with Icarus. ModelSim and Vivado were not run here.
