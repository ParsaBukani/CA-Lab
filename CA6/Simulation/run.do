# From the ModelSim Transcript in CA6/Simulation: do run.do
cd [file dirname [file normalize [info script]]]
catch {quit -sim}
if {[file isdirectory work]} {vdel -lib [file normalize work] -all}
vlib work
vlog -modelsimini ca6.ini -work work -f rtl.f
vlog -modelsimini ca6.ini -work work -sv ../code/ARM_tb.v Forwarding_tb.v

# ModelSim SE 2020.4: bypass the crashing optimizer for waveform debugging.
vsim -modelsimini ca6.ini -suppress 12110 -novopt -onfinish stop work.ARM_tb
view wave

add wave -divider "Clock / Reset"
add wave sim:/ARM_tb/clk
add wave sim:/ARM_tb/rst
add wave sim:/ARM_tb/Forwarding_EN
add wave -radix unsigned sim:/ARM_tb/cycles sim:/ARM_tb/stalls

add wave -divider "IF / ID"
add wave -radix unsigned    sim:/ARM_tb/dut/IF_pc sim:/ARM_tb/dut/if_stage/PC_reg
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
add wave                    sim:/ARM_tb/dut/EXE_MEM_R_EN
add wave                    sim:/ARM_tb/dut/flush

add wave -divider "Bubble: control entering ID/EXE"
add wave                    sim:/ARM_tb/dut/id_WB_EN
add wave                    sim:/ARM_tb/dut/id_MEM_R_EN
add wave                    sim:/ARM_tb/dut/id_MEM_W_EN
add wave -radix binary      sim:/ARM_tb/dut/id_EXE_CMD

add wave -divider "Forwarding Unit"
add wave sim:/ARM_tb/dut/EXE_Forwarding_EN
add wave -radix unsigned sim:/ARM_tb/dut/EXE_src1 sim:/ARM_tb/dut/EXE_src2
add wave -radix binary sim:/ARM_tb/dut/Sel_Src1 sim:/ARM_tb/dut/Sel_Src2
add wave -radix decimal sim:/ARM_tb/dut/EXE_Val_Rn sim:/ARM_tb/dut/Forwarded_Rn
add wave -radix decimal sim:/ARM_tb/dut/EXE_Val_Rm sim:/ARM_tb/dut/Forwarded_Rm
add wave -radix decimal sim:/ARM_tb/dut/exe_stage/Val2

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

run -all
wave zoom full
