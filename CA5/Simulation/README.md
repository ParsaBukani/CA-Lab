# CA5 simulation

Reviewed against `CA5/Description/04_Hazard_session.pdf` and the supplied
`01-ARM.pdf`, pages 16–17 (کد ماشین به همراه اسمبلی و نتایج).
All **47 machine-code words already matched the appendix bit for bit**.
`Instruction_Memory.v` now includes the corresponding assembly and expected
results as comments; instruction encodings are unchanged.

Two CA5 ALU corrections were necessary:

- SBC computes `A - B - (1 - C)` using a one-bit carry. Previously it complemented
  a zero-extended 32-bit carry, producing 12 instead of 10 at appendix line 7.
  This also made the intermediate MVN result and stored R6 value incorrect.
- SUB/CMP sets carry when there is **no borrow**. Appendix line 12 now produces
  `C=V=1, N=Z=0`, matching the printed result.

The RAM's zero initialization was removed to match CA5's uninitialized-memory
requirement. The benchmark writes every location before loading it. The existing
64-word RAM uses `ALU_res[5:0]`, as allowed by the CA5 handout's selectable depth;
benchmark word addresses 1024–1030 map to RAM indices 0–6. This simulation model
does not implement the general handout's full 2048-word address space.

## Run

With Icarus Verilog on `PATH`, from the repository root:

```sh
sh CA5/Simulation/run_iverilog.sh +vcd
```

In this workspace, first run `source /workspace/ca-lab-tools/activate.sh`.
The script runs 11 focused ALU tests and then the complete benchmark. Failures and
timeouts exit with a nonzero status. Outputs are `CA5/Simulation/ARM_tb.vcd`,
`arm_sim`, and `alu_sim`; generated artifacts are ignored by Git.

In ModelSim/Questa's Transcript:

```tcl
do /path/to/CA-Lab/CA5/Simulation/run.do
```

In a fresh Vivado Tcl session:

```tcl
source /path/to/CA-Lab/CA5/Simulation/run_vivado.tcl
```

The Vivado script creates a simulation project in `Simulation/vivado_sim` and
runs to completion with the hazard, bubble, and register signals visible.
Alternatively, add the Verilog files in `CA5/code` except `ARM_FPGA_wrapper.v`,
set `ARM_tb.v` to SystemVerilog and simulation top `ARM_tb`, then **Run All**.
Behavioral simulation uses plain Verilog ROM/RAM; it needs neither `ila_0` nor
the VHDL debouncer. Board implementation still requires the wrapper's ILA IP.

## Expected results and checks

| Register | Signed decimal | Hex |
|---|---:|---|
| R0 | 1024 | 00000400 |
| R1 | -2147483648 | 80000000 |
| R2 | -1073741824 | C0000000 |
| R3 | 41 | 00000029 |
| R4 | 8192 | 00002000 |
| R5 | -123 | FFFFFF85 |
| R6 | 10 | 0000000A |

Only R1–R4 are the sorted sequence, exactly as in the PDF. R5 and R6 load the
unchanged trailing values. Final memory words 1024–1029 match R1–R6; word 1030
remains -123.

`ARM_tb` checks 24 annotated writeback locations (including repeated visits),
all seven initial stores, the final memory contents, ADDS/CMP/TST flags, skipped
ADDEQ, the R0–R6 debug mirror, PC/IF-ID freezing, zeroed controls, EXE bubbles,
and branch redirection/flushing. Coverage checks require these events to occur.
Pipeline PC outputs carry the instruction address **plus one**, so PDF line 47
has ROM address 46 and appears as `EXE_pc=47`.

Verified with Icarus Verilog: all checks pass; 285 cycles through the final
checks, including 100 hazard cycles. The PC first reaches the final branch at
cycle 278; it first enters EXE at cycle 280. Cycles count rising edges after
reset deassertion; the final check occurs at 2872 ns with a 10 ns clock.

Regression checks also confirmed that the original ALU fails at PDF line 7,
and restoring only the old subtraction carry fails at the PDF's CMP flags.
Vivado, ModelSim, synthesis, and FPGA execution were not run in this environment.
Earlier CA folders are unchanged.
