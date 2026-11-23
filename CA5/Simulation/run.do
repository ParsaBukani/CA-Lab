# ModelSim script (CA5).  In the ModelSim Transcript:
#   cd <path>/CA5/Simulation
#   do run.do
cd [file dirname [file normalize [info script]]]
catch {quit -sim}
if {[file exists work]} { vdel -lib [file normalize work] -all }
vlib work
vmap work [file normalize work]

# board-only files (ARM_FPGA_wrapper.v, debouncer.vhd) are NOT compiled
set C ../code
vlog $C/Instruction_Memory.v $C/IF_Stage.v $C/IF_Stage_Reg.v \
     $C/RegisterFile.v $C/ControlUnit.v $C/ConditionCheck.v $C/ID_Stage.v $C/ID_Stage_Reg.v \
     $C/Val2Generator.v $C/ALU.v $C/StatusRegister.v $C/EXE_Stage.v $C/EXE_Stage_Reg.v \
     $C/Data_Memory.v $C/MEM_Stage.v $C/MEM_Stage_Reg.v $C/WB_Stage.v \
     $C/Hazard_Detection_Unit.v \
     $C/ARM.v $C/ARM_tb.v

# Legacy ModelSim workaround for "Vopt Compiler ... Unexpected signal: 11".
# Skip optimization and keep internal register-file signals visible.
vsim -novopt -onfinish stop work.ARM_tb

add wave -divider "Clock / Reset"
add wave sim:/ARM_tb/clk
add wave sim:/ARM_tb/rst

add wave -divider "IF / ID"
add wave -radix unsigned    sim:/ARM_tb/dut/IF_pc
add wave -radix hexadecimal sim:/ARM_tb/dut/IF_instruction
add wave -radix unsigned    sim:/ARM_tb/dut/ID_pc
add wave -radix hexadecimal sim:/ARM_tb/dut/ID_instruction
add wave -radix unsigned    sim:/ARM_tb/dut/ID_src1
add wave -radix unsigned    sim:/ARM_tb/dut/ID_src2
add wave                    sim:/ARM_tb/dut/ID_Two_src

add wave -divider "Hazard Detection Unit"
add wave -color yellow      sim:/ARM_tb/dut/Hazard_Detected
add wave                    sim:/ARM_tb/dut/freeze
add wave -radix unsigned    sim:/ARM_tb/dut/EXE_Dest
add wave                    sim:/ARM_tb/dut/EXE_WB_EN
add wave -radix unsigned    sim:/ARM_tb/dut/MEM_Dest
add wave                    sim:/ARM_tb/dut/MEM_WB_EN
add wave -divider "Bubble: control entering ID/EXE"
add wave                    sim:/ARM_tb/dut/id_WB_EN
add wave                    sim:/ARM_tb/dut/id_MEM_R_EN
add wave                    sim:/ARM_tb/dut/id_MEM_W_EN
add wave -radix binary      sim:/ARM_tb/dut/id_EXE_CMD

add wave -divider "EXE"
add wave -radix unsigned    sim:/ARM_tb/dut/EXE_pc
add wave -radix hexadecimal sim:/ARM_tb/dut/EXE_instruction
add wave -radix binary      sim:/ARM_tb/dut/EXE_EXE_CMD
add wave -radix decimal     sim:/ARM_tb/dut/EXE_ALU_res
add wave -radix binary      sim:/ARM_tb/dut/SR

add wave -divider "MEM"
add wave -radix unsigned    sim:/ARM_tb/dut/MEM_pc
add wave                    sim:/ARM_tb/dut/MEM_MEM_R_EN
add wave                    sim:/ARM_tb/dut/MEM_MEM_W_EN
add wave -radix decimal     sim:/ARM_tb/dut/MEM_ALU_res
add wave -radix decimal     sim:/ARM_tb/dut/MEM_Val_Rm
add wave -radix decimal     sim:/ARM_tb/dut/MEM_Mem_res

add wave -divider "WB"
add wave -radix unsigned    sim:/ARM_tb/dut/WB_pc
add wave                    sim:/ARM_tb/dut/WB_WB_EN
add wave                    sim:/ARM_tb/dut/WB_MEM_R_EN
add wave -radix unsigned    sim:/ARM_tb/dut/WB_Dest
add wave -radix decimal     sim:/ARM_tb/dut/WB_Value

add wave -divider "Register file"
add wave -radix decimal sim:/ARM_tb/dut/id_stage/rf/regs

run 4 us
wave zoom full
