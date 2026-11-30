# From the ModelSim Transcript in CA6/Simulation: do run.do
cd [file dirname [file normalize [info script]]]
catch {quit -sim}
if {![file isdirectory ca6_work]} {vlib ca6_work}
vmap ca6_work [file normalize ca6_work]
vlog -work ca6_work -f rtl.f
vlog -sv -work ca6_work ../code/ARM_tb.v Forwarding_tb.v

# Preserve the CA5 workaround for older optimizers. Newer Questa uses +acc.
if {[catch {vsim -novopt -onfinish stop ca6_work.ARM_tb}]} {
    vsim -voptargs=+acc -onfinish stop ca6_work.ARM_tb
}

set tb sim:/ARM_tb
set dut $tb/dut
view wave
add wave -divider "Mode and progress"
add wave $tb/clk $tb/rst $tb/Forwarding_EN
add wave -radix unsigned $tb/cycles $tb/stalls
add wave -divider "Fetch and stalls"
add wave -radix unsigned $dut/if_stage/PC_reg $dut/ID_pc
add wave -radix hexadecimal $dut/ID_instruction
add wave $dut/freeze $dut/Hazard_Detected $dut/flush $dut/EXE_MEM_R_EN
add wave $dut/id_WB_EN $dut/id_MEM_R_EN $dut/id_MEM_W_EN
add wave -divider "EXE operands"
add wave -radix hexadecimal $dut/EXE_instruction
add wave $dut/EXE_Forwarding_EN
add wave -radix unsigned $dut/EXE_src1 $dut/EXE_src2
add wave -radix binary $dut/Sel_Src1 $dut/Sel_Src2
add wave -radix decimal $dut/EXE_Val_Rn $dut/Forwarded_Rn $dut/EXE_Val_Rm $dut/Forwarded_Rm
add wave -radix decimal $dut/exe_stage/Val2 $dut/EXE_ALU_res
add wave -divider "Forwarding sources and store data"
add wave $dut/MEM_WB_EN $dut/MEM_MEM_R_EN $dut/MEM_MEM_W_EN
add wave -radix unsigned $dut/MEM_Dest $dut/WB_Dest
add wave -radix decimal $dut/MEM_ALU_res $dut/MEM_Val_Rm
add wave $dut/WB_WB_EN
add wave -radix decimal $dut/WB_Value
add wave -divider "Register file (expand for R0 through R6)"
add wave -radix decimal $dut/id_stage/rf/regs
run -all
wave zoom full
