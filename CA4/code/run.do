# ModelSim script: in the ModelSim Transcript run   do run.do
# (first cd to this folder:  cd C:/path/to/CA2)

if {[file exists work]} { vdel -lib work -all }
vlib work

# board-only files (ARM_FPGA_wrapper.v, debouncer.vhd) are NOT compiled
vlog Instruction_Memory.v IF_Stage.v IF_Stage_Reg.v \
     RegisterFile.v ControlUnit.v ConditionCheck.v ID_Stage.v ID_Stage_Reg.v \
     ALU.v Val2Generator.v StatusRegister.v EXE_Stage.v EXE_Stage_Reg.v MEM_Stage.v MEM_Stage_Reg.v WB_Stage.v \
     ARM.v ARM_tb.v

vsim -voptargs=+acc work.ARM_tb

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

add wave -divider "ID/EXE register outputs"
add wave -radix hexadecimal sim:/ARM_tb/dut/EXE_instruction
add wave sim:/ARM_tb/dut/EXE_B
add wave sim:/ARM_tb/dut/EXE_S
add wave sim:/ARM_tb/dut/EXE_imm
add wave sim:/ARM_tb/dut/EXE_WB_EN
add wave sim:/ARM_tb/dut/EXE_MEM_W_EN
add wave sim:/ARM_tb/dut/EXE_MEM_R_EN
add wave -radix unsigned    sim:/ARM_tb/dut/EXE_Dest
add wave -radix binary      sim:/ARM_tb/dut/EXE_EXE_CMD
add wave -radix hexadecimal sim:/ARM_tb/dut/EXE_Shift_operand
add wave -radix hexadecimal sim:/ARM_tb/dut/EXE_Signed_imm_24
add wave -radix decimal     sim:/ARM_tb/dut/EXE_Val_Rn
add wave -radix decimal     sim:/ARM_tb/dut/EXE_Val_Rm

add wave -divider "EXE stage"
add wave -radix decimal     sim:/ARM_tb/dut/exe_stage/Val2
add wave -radix decimal     sim:/ARM_tb/dut/EXE_ALU_res
add wave -radix binary      sim:/ARM_tb/dut/EXE_status_bits
add wave -radix binary      sim:/ARM_tb/dut/SR
add wave -radix unsigned    sim:/ARM_tb/dut/EXE_Branch_address

add wave -divider "EXE/MEM register outputs"
add wave -radix hexadecimal sim:/ARM_tb/dut/MEM_instruction
add wave sim:/ARM_tb/dut/MEM_WB_EN
add wave sim:/ARM_tb/dut/MEM_MEM_R_EN
add wave sim:/ARM_tb/dut/MEM_MEM_W_EN
add wave -radix decimal     sim:/ARM_tb/dut/MEM_ALU_res
add wave -radix decimal     sim:/ARM_tb/dut/MEM_Val_Rm
add wave -radix unsigned    sim:/ARM_tb/dut/MEM_Dest

run -all
wave zoom full
