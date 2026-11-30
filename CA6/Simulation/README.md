# CA6 forwarding in ModelSim

Open ModelSim and enter these commands in the Transcript, substituting the path to your checkout.

```tcl
cd {C:/path/to/CA-Lab/CA6/Simulation}
do run.do
```

The script rebuilds the local `work` library using `ca6.ini` and groups the waves by pipeline stage as in CA5. The Forwarding Unit group shows both operand selectors and bypass values.

The script compiles the CA6 CPU and testbenches, opens the Wave window, and runs `ARM_tb` to completion. The clock period is 10 ns. The bench runs the CA5 sort ROM with `Forwarding_EN=0`, resets the processor, and runs it again with `Forwarding_EN=1`. Both runs fit in one waveform. The FPGA wrapper, VIO, and ILA are outside the behavioral simulation.

| Forwarding_EN | Clocks to the terminal branch in WB | Clocks with freeze asserted |
| --- | ---: | ---: |
| 0 | 282 | 99 |
| 1 | 195 | 12 |

These counts were measured with Icarus Verilog. At the end of each run, expand `dut/id_stage/rf/regs` and read R0 through R6 in signed decimal. The expected values are `1024, -2147483648, -1073741824, 41, 8192, -123, 10`. The Transcript reports the counts and a PASS after checking both runs.

## Reading the waves

- Find the first `ADDS R3,R2,R2` (EXE instruction `E0923002`). In the enabled run, both selectors are `01` and both operands come from `MEM_ALU_res`. With forwarding off the selectors are `00`, and decode waits for R2.
- Find the first `CMP R5,R6` (ID instruction `E1550006`). The preceding LDR supplies R6. With forwarding on, `freeze` holds the fetch PC for one clock. When CMP reaches EXE, `Sel_Src2=10` selects the loaded `WB_Value`. The sort encounters this dependency 12 times.
- `Sel_Src1` feeds the ALU's first input. `Sel_Src2` feeds the shifter and store-data path. For either selector, `00` uses ID/EXE, `01` uses MEM, and `10` uses WB. The enable travels with the issued instruction into EXE so a mode change cannot withdraw a bypass already needed by that instruction.

## Directed pipeline test

After `do run.do`, run the short test separately to examine simultaneous MEM/WB matches, split operand sources, an immediate load-to-store, and a live enable change.

```tcl
quit -sim
vsim -modelsimini ca6.ini -suppress 12110 -novopt -onfinish stop work.Forwarding_tb
add wave -r sim:/Forwarding_tb/dut/*
run -all
```

Both tests can also be run from the repository root with `sh CA6/Simulation/run_iverilog.sh`.

## Later Vivado step

The CA6 board wrapper connects the one-bit output of `vio_0` (`probe_out0`) to `Forwarding_EN` and retains the CA5 ILA wiring for reset, clock, and R0 through R6. For the hardware comparison, configure two ILA capture windows and trigger once per reset-and-run with VIO set to 0 and then 1. IP generation, board captures, and Vivado verification belong to the hardware step.
