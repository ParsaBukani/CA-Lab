#!/bin/sh
# Icarus Verilog run of the CA5 self-checking testbench.
#   sh run_iverilog.sh        (add +vcd to dump ARM_tb.vcd for GTKWave)
set -eu
cd "$(dirname "$0")"
C=../code
iverilog -g2012 -Wall -s ALU_tb -o alu_sim $C/ALU.v ALU_tb.sv
vvp -n alu_sim
iverilog -g2012 -Wall -s ARM_tb -o arm_sim \
  $C/Instruction_Memory.v $C/IF_Stage.v $C/IF_Stage_Reg.v \
  $C/RegisterFile.v $C/ControlUnit.v $C/ConditionCheck.v $C/ID_Stage.v $C/ID_Stage_Reg.v \
  $C/Val2Generator.v $C/ALU.v $C/StatusRegister.v $C/EXE_Stage.v $C/EXE_Stage_Reg.v \
  $C/Data_Memory.v $C/MEM_Stage.v $C/MEM_Stage_Reg.v $C/WB_Stage.v \
  $C/Hazard_Detection_Unit.v $C/Reg_Debug_Mirror.v \
  $C/ARM.v $C/ARM_tb.v && vvp -n arm_sim "$@"
