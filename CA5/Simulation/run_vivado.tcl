# Run from the Vivado Tcl console: source /path/to/CA5/Simulation/run_vivado.tcl
# Or: vivado -mode batch -source /path/to/CA5/Simulation/run_vivado.tcl
# Uses behavioral ROM/RAM; no board, ILA IP, or VHDL debouncer is needed.
set sim_dir [file dirname [file normalize [info script]]]
set code_dir [file normalize [file join $sim_dir ../code]]
create_project -force ca5_sim [file join $sim_dir vivado_sim]
set_property target_simulator XSim [current_project]
foreach source_file [glob [file join $code_dir *.v]] {
    if {[file tail $source_file] ni {ARM_FPGA_wrapper.v ARM_tb.v}} {
        add_files -norecurse $source_file
    }
}
set tb [file join $code_dir ARM_tb.v]
add_files -fileset sim_1 -norecurse $tb
set_property file_type SystemVerilog [get_files $tb]
set_property top ARM_tb [get_filesets sim_1]
set_property xsim.simulate.runtime 0ns [get_filesets sim_1]
launch_simulation -simset sim_1 -mode behavioral
log_wave -r /ARM_tb/*
add_wave /ARM_tb/clk /ARM_tb/rst /ARM_tb/IF_pc /ARM_tb/ID_pc /ARM_tb/EXE_pc
add_wave /ARM_tb/Hazard_Detected /ARM_tb/freeze
add_wave /ARM_tb/dut/id_WB_EN /ARM_tb/dut/id_MEM_R_EN /ARM_tb/dut/id_MEM_W_EN
add_wave /ARM_tb/WB_EN /ARM_tb/MEM_R_EN /ARM_tb/MEM_W_EN /ARM_tb/B /ARM_tb/S
add_wave /ARM_tb/ALU_res /ARM_tb/SR /ARM_tb/WB_Value
add_wave /ARM_tb/R0 /ARM_tb/R1 /ARM_tb/R2 /ARM_tb/R3 /ARM_tb/R4 /ARM_tb/R5 /ARM_tb/R6
run all
