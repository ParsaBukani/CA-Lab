# Five-Stage Pipelined ARM Processor

This repository contains the projects we developed for the    
**Computer Architecture Laboratory** course      
at the **School of Electrical and Computer Engineering,    
University of Tehran –    
Fall 2026**.

[Final Report (PDF, Persian)](./CA-Lab-Final-Report.pdf) · [Processor Source](./CA6/code) · [Simulation Guide](./CA6/Simulation/README.md) · [FPGA Results](./CA6/Screenshots)

## Overview

We built a 32-bit processor in Verilog that executes a subset of the ARM instruction set. After a short FPGA warm-up, **each assignment extended the previous design**. We started by tracing instructions through the pipeline, then added decoding, execution, memory access, and write-back.

In CA5, the processor could run a bubble sort benchmark by stalling whenever an instruction needed a pending result. In CA6, we added forwarding and ran the same program twice. **Forwarding eliminated 87 stall cycles** while preserving the final values of all seven monitored registers.

> **Code navigation:** Start with [CA6/code/ARM.v](./CA6/code/ARM.v) to follow the complete datapath. The [MAIN](./MAIN) directory contains the integrated Vivado project for the Zynq FPGA.

## The Complete Processor (CA6)

* **Five-stage pipeline**
  * Instruction Fetch (IF), Instruction Decode (ID), Execute (EXE), Memory Access (MEM), and Write-Back (WB).
  * Separate instruction and data memories with word addressing.
* **Instruction execution**
  * Fifteen general-purpose registers, a dedicated program counter, and a four-bit status register.
  * Arithmetic and logical operations, shifts, rotated immediates, conditional execution, loads, stores, and branches.
* **Hazard handling**
  * The processor freezes fetch and decode and inserts a bubble when a required operand is unavailable.
  * Taken branches flush the two younger instructions in the pipeline.
  * Independent forwarding paths supply both ALU operands and store data. When two pending writes match, the newer result takes priority.
* **FPGA debugging**
  * Virtual I/O (VIO) switches forwarding on or off without rebuilding the design.
  * The Integrated Logic Analyzer (ILA) captures registers `R0` through `R6` for comparison across runs.

## List of Assignments

| Lab | Project Title | Description | Link |
|:---:|---|---|---|
| **CA1** | FPGA Warm-Up | Control an LED with two push buttons and set up the Vivado board project. | [View](./CA1) |
| **CA2** | Instruction Fetch | Implement the program counter and instruction memory, then trace instructions through the pipeline registers. | [View](./CA2) |
| **CA3** | Instruction Decode | Build the register file, control unit, and condition checker. | [View](./CA3) |
| **CA4** | Execution Stage | Implement the ALU, second operand generator, status flags, and branch target calculation. | [View](./CA4) |
| **CA5** | Memory, Write-Back & Hazards | Complete the datapath and run bubble sort with hazard detection, stalls, and branch flushing. | [View](./CA5) |
| **CA6** | Data Forwarding | Bypass pending results to the execution stage and measure the reduction in stalls. | [View](./CA6) |

## Benchmark Results

The [CA6 testbench](./CA6/code/ARM_tb.v) counts rising clock edges until the terminal branch reaches WB. The FPGA measurements use the distance between the start and finish markers in each ILA capture.

| Forwarding | Simulation cycles | Stall cycles | FPGA marker interval |
|---|---:|---:|---:|
| Disabled | 282 | 99 | [281 cycles](./CA6/Screenshots/window1.png) |
| Enabled | 195 | 12 | [194 cycles](./CA6/Screenshots/window2.png) |

Both measurements show the same **87-cycle reduction**, equivalent to about **1.45× speedup** at a fixed clock rate. The 12 remaining stalls come from a load immediately followed by a comparison. The comparison needs the loaded value before it is available, once per inner-loop iteration across four passes of three comparisons each.

## How to Reproduce and Run

### 1. Install Icarus Verilog and clone the repository

On Ubuntu or Debian, run the following commands.

```bash
sudo apt-get update
sudo apt-get install git iverilog
git clone https://github.com/ParsaBukani/CA-Lab.git
cd CA-Lab
```

### 2. Run both CA6 testbenches

```bash
sh CA6/Simulation/run_iverilog.sh
```

The first test runs the benchmark in both modes and checks the final register values. The [second test](./CA6/Simulation/Forwarding_tb.v) checks forwarding priority, independent operand selection, load-use stalls, store data, and a mode change during execution.

```text
Forwarding_EN=0  cycles=282  stalls=99
Forwarding_EN=1  cycles=195  stalls=12
PASS: both runs produced the expected R0..R6.
PASS: MEM priority, independent operands, load-use, stores and mode change.
```

### 3. Inspect waveforms or run on the FPGA

* **ModelSim:** Open the Transcript in [CA6/Simulation](./CA6/Simulation) and run `do run.do`. Follow the [waveform guide](./CA6/Simulation/README.md) to trace the forwarding selectors and the load-use stall.
* **Vivado:** Open [MAIN/main/main.xpr](./MAIN/main/main.xpr) in Vivado 2018.3. On the target Zynq board, set `Forwarding_EN` through VIO, reset the processor, and capture the register values with ILA. Repeat with the other setting.

## Contributors

<div align="center">
<a href="https://github.com/ParsaBukani">Parsa Bukani</a> &nbsp;&nbsp;|&nbsp;&nbsp;
<a href="https://github.com/mhieir">Mahdis Mirzaei</a>
</div>

## Join the Project

Contributions are welcome! Open an issue or submit a pull request with new instruction tests, additional benchmarks, or improvements to the processor design.
