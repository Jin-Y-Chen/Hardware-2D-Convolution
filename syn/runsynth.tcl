##############################################
# Setup: vsyn <top> fills these for the current top.
# SRC_FILE paths are relative to syn/.
# ELAB_PARAMS is empty except for Conv, where vsyn writes design.* from config/param.json.
set TOP_MOD_NAME "Conv";
set SRC_FILE [list "../sim/part4/params.sv" "../rtl/part4/fifo_out.sv" "../rtl/part4/input_mems.sv" "../rtl/part4/mac_pipe.sv" "../rtl/part4/control.sv" "../rtl/part4/Conv.sv"];
# Multiple sources: set SRC_FILE [list "file1.sv" "file2.sv"];
set ELAB_PARAMS "WIDTH=24,R=16,C=17,K=9";
###############################################
set CLK_NAME   "clk";
set RST_NAME   "reset";
set CLK_PERIOD 1.1;

# setup
source setupdc.tcl
file mkdir work_synth
date
pid
pwd
getenv USER
catch {getenv HOSTNAME}


# optimize FSMs
set fsm_auto_inferring "true"; 
set fsm_enable_state_minimization "true";

define_design_lib WORK -path work_synth
analyze $SRC_FILE -format sverilog
# sim/partN/params.sv in SRC_FILE carries the values from config/param.json.
# Conv's WIDTH, R, C, and K come from ELAB_PARAMS so the module defaults are not used.
if {$ELAB_PARAMS eq ""} {
    elaborate -work WORK $TOP_MOD_NAME
} else {
    elaborate -work WORK $TOP_MOD_NAME -parameters $ELAB_PARAMS
}

###### CLOCKS AND PORTS #######
set CLK_PORT [get_ports $CLK_NAME]
create_clock -period $CLK_PERIOD $CLK_PORT


###### OPTIMIZATION #######
set_max_area 0 

###### RUN #####
compile_ultra 
report_area
report_power
report_timing
report_timing -loops
date
write -f verilog $TOP_MOD_NAME -output gates.v -hierarchy

quit

