onerror {resume}
quietly WaveActivateNextPane {} 0

# Colors: Cyan = address/control, Magenta = value, LimeGreen = output
# Groups follow Conv.sv instantiation order; shared nets use the lower-level port.

# =============================================================================
# Clock + TB scoreboard
# =============================================================================
add wave -noupdate -expand -group {Clock} -color Cyan /Conv_tb/clk
add wave -noupdate -group {Clock} -color Cyan /Conv_tb/reset

add wave -noupdate -expand -group {Status} -color LimeGreen -radix unsigned /Conv_tb/errors
add wave -noupdate -group {Status} -color Cyan -radix unsigned /Conv_tb/cycle_count

# =============================================================================
# control FSM_ctrl (ports, then FSM / window, then counters)
# =============================================================================
add wave -noupdate -expand -group {FSM_ctrl} -group {Control} -color Cyan /Conv_tb/dut/FSM_ctrl/en
add wave -noupdate -group {FSM_ctrl} -group {Control} -color Cyan /Conv_tb/dut/FSM_ctrl/stall_bar
add wave -noupdate -group {FSM_ctrl} -group {Control} -color Cyan -radix unsigned /Conv_tb/dut/FSM_ctrl/S
add wave -noupdate -group {FSM_ctrl} -group {Control} -color Cyan /Conv_tb/dut/FSM_ctrl/init_acc
add wave -noupdate -group {FSM_ctrl} -group {Control} -color Cyan /Conv_tb/dut/FSM_ctrl/input_valid
add wave -noupdate -group {FSM_ctrl} -group {Control} -color LimeGreen /Conv_tb/dut/FSM_ctrl/y_valid
add wave -noupdate -group {FSM_ctrl} -group {Control} -color LimeGreen /Conv_tb/dut/FSM_ctrl/memory_fetched

add wave -noupdate -expand -group {FSM_ctrl} -group {FSM} -color Cyan /Conv_tb/dut/FSM_ctrl/state
add wave -noupdate -group {FSM_ctrl} -group {FSM} -color Cyan /Conv_tb/dut/FSM_ctrl/next_state
add wave -noupdate -group {FSM_ctrl} -group {FSM} -color Cyan /Conv_tb/dut/FSM_ctrl/window_op
add wave -noupdate -group {FSM_ctrl} -group {FSM} -color Cyan /Conv_tb/dut/FSM_ctrl/next_window_op

add wave -noupdate -expand -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/delta_R
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/next_R_ptr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/next_C_ptr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/X_next_addr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/this_array
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/this_slice
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/next_window_addr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/next_slice_addr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan /Conv_tb/dut/FSM_ctrl/set_X_addr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan /Conv_tb/dut/FSM_ctrl/reset_W_addr
add wave -noupdate -group {FSM_ctrl} -group {Window} -color Cyan /Conv_tb/dut/FSM_ctrl/reset_X_addr

# W_read_addr / X_read_addr == counter new_count — show counters only
add wave -noupdate -expand -group {FSM_ctrl} -group {w_ptr} -color Cyan /Conv_tb/dut/FSM_ctrl/w_ptr/inc_en
add wave -noupdate -group {FSM_ctrl} -group {w_ptr} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/w_ptr/prev_count
add wave -noupdate -group {FSM_ctrl} -group {w_ptr} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/w_ptr/new_count

add wave -noupdate -expand -group {FSM_ctrl} -group {x_ptr} -color Cyan /Conv_tb/dut/FSM_ctrl/x_ptr/inc_en
add wave -noupdate -group {FSM_ctrl} -group {x_ptr} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/x_ptr/prev_count
add wave -noupdate -group {FSM_ctrl} -group {x_ptr} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/x_ptr/new_count

# =============================================================================
# input_mems axis_in (same structure as part2; no outer input_mems label)
# INPUT_* TB ports are the same nets as AXIS_* here
# =============================================================================
add wave -noupdate -expand -group {axis_in} -group {AXIS} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/AXIS_TDATA
add wave -noupdate -group {axis_in} -group {AXIS} -color Cyan /Conv_tb/dut/axis_in/AXIS_TVALID
add wave -noupdate -group {axis_in} -group {AXIS} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/AXIS_TUSER
add wave -noupdate -group {axis_in} -group {AXIS} -color LimeGreen /Conv_tb/dut/axis_in/AXIS_TREADY

add wave -noupdate -expand -group {axis_in} -group {Status} -color LimeGreen /Conv_tb/dut/axis_in/inputs_loaded
add wave -noupdate -group {axis_in} -group {Status} -color Cyan /Conv_tb/dut/axis_in/compute_finished

add wave -noupdate -expand -group {axis_in} -group {Config} -color Cyan -radix unsigned /Conv_tb/dut/axis_in/S
add wave -noupdate -group {axis_in} -group {Config} -color Magenta -radix decimal /Conv_tb/dut/axis_in/B
add wave -noupdate -group {axis_in} -group {Config} -color Cyan -radix unsigned /Conv_tb/dut/axis_in/Q

add wave -noupdate -expand -group {axis_in} -group {Read} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/X_read_addr
add wave -noupdate -group {axis_in} -group {Read} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/W_read_addr

add wave -noupdate -expand -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/state
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/next_state
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/new_W
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/rst_addr
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/check_once

add wave -noupdate -expand -group {axis_in} -group {address_counter} -color Cyan /Conv_tb/dut/axis_in/address_counter/inc_en
add wave -noupdate -group {axis_in} -group {address_counter} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/address_counter/prev_count
add wave -noupdate -group {axis_in} -group {address_counter} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/address_counter/new_count

add wave -noupdate -expand -group {axis_in} -group {W_memory} -color Cyan /Conv_tb/dut/axis_in/W_memory/wr_en
add wave -noupdate -group {axis_in} -group {W_memory} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/W_memory/addr
add wave -noupdate -group {axis_in} -group {W_memory} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/W_memory/data_in
add wave -noupdate -group {axis_in} -group {W_memory} -color LimeGreen -radix decimal /Conv_tb/dut/axis_in/W_memory/data_out
add wave -noupdate -group {axis_in} -group {W_memory} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/W_memory/mem

add wave -noupdate -expand -group {axis_in} -group {X_memory} -color Cyan /Conv_tb/dut/axis_in/X_memory/wr_en
add wave -noupdate -group {axis_in} -group {X_memory} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/X_memory/addr
add wave -noupdate -group {axis_in} -group {X_memory} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/X_memory/data_in
add wave -noupdate -group {axis_in} -group {X_memory} -color LimeGreen -radix decimal /Conv_tb/dut/axis_in/X_memory/data_out
add wave -noupdate -group {axis_in} -group {X_memory} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/X_memory/mem

# =============================================================================
# Conv pipeline registers (unique to top; not duplicated elsewhere)
# =============================================================================
add wave -noupdate -expand -group {Pipe} -color Cyan /Conv_tb/dut/init_acc1
add wave -noupdate -group {Pipe} -color Cyan /Conv_tb/dut/init_acc2
add wave -noupdate -group {Pipe} -color Cyan /Conv_tb/dut/input_valid1
add wave -noupdate -group {Pipe} -color Cyan /Conv_tb/dut/y_valid1
add wave -noupdate -group {Pipe} -color Cyan /Conv_tb/dut/y_valid2
add wave -noupdate -group {Pipe} -color Cyan /Conv_tb/dut/y_valid3

# =============================================================================
# mac_pipe mac_unit (X_data/W_data/B/Q at inputs; out at LimeGreen)
# =============================================================================
add wave -noupdate -expand -group {mac_unit} -group {Control} -color Cyan /Conv_tb/dut/mac_unit/input_valid
add wave -noupdate -group {mac_unit} -group {Control} -color Cyan /Conv_tb/dut/mac_unit/init_acc

add wave -noupdate -expand -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/input0
add wave -noupdate -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/input1
add wave -noupdate -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/init_value
add wave -noupdate -group {mac_unit} -group {Inputs} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/Q

add wave -noupdate -expand -group {mac_unit} -group {Outputs} -color LimeGreen -radix decimal /Conv_tb/dut/mac_unit/out

add wave -noupdate -expand -group {mac_unit} -group {Multiply} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/product
add wave -noupdate -group {mac_unit} -group {Multiply} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/out_product
add wave -noupdate -group {mac_unit} -group {Multiply} -color Cyan /Conv_tb/dut/mac_unit/out_valid
add wave -noupdate -group {mac_unit} -group {Multiply} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/out1_Q

add wave -noupdate -expand -group {mac_unit} -group {Accum} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/accum
add wave -noupdate -group {mac_unit} -group {Accum} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/post_accum
add wave -noupdate -group {mac_unit} -group {Accum} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/out2_Q

# =============================================================================
# fifo_out axis_out (OUT_* == TB OUTPUT_*; stall_bar == IN_AXIS_TREADY)
# =============================================================================
add wave -noupdate -expand -group {axis_out} -group {AXIS_IN} -color Magenta -radix decimal /Conv_tb/dut/axis_out/IN_AXIS_TDATA
add wave -noupdate -group {axis_out} -group {AXIS_IN} -color Cyan /Conv_tb/dut/axis_out/IN_AXIS_TVALID
add wave -noupdate -group {axis_out} -group {AXIS_IN} -color LimeGreen /Conv_tb/dut/axis_out/IN_AXIS_TREADY

add wave -noupdate -expand -group {axis_out} -group {AXIS_OUT} -color LimeGreen -radix decimal /Conv_tb/dut/axis_out/OUT_AXIS_TDATA
add wave -noupdate -group {axis_out} -group {AXIS_OUT} -color LimeGreen /Conv_tb/dut/axis_out/OUT_AXIS_TVALID
add wave -noupdate -group {axis_out} -group {AXIS_OUT} -color Cyan /Conv_tb/dut/axis_out/OUT_AXIS_TREADY

add wave -noupdate -expand -group {axis_out} -group {FIFO} -color Cyan -radix unsigned /Conv_tb/dut/axis_out/capacity
add wave -noupdate -group {axis_out} -group {FIFO} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_out/head
add wave -noupdate -group {axis_out} -group {FIFO} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_out/tail
add wave -noupdate -group {axis_out} -group {FIFO} -color Cyan /Conv_tb/dut/axis_out/wr_en
add wave -noupdate -group {axis_out} -group {FIFO} -color Cyan /Conv_tb/dut/axis_out/rd_en
add wave -noupdate -group {axis_out} -group {FIFO} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_out/rd_addr

add wave -noupdate -expand -group {axis_out} -group {mem} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_out/mem/write_addr
add wave -noupdate -group {axis_out} -group {mem} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_out/mem/read_addr
add wave -noupdate -group {axis_out} -group {mem} -color Cyan /Conv_tb/dut/axis_out/mem/wr_en
add wave -noupdate -group {axis_out} -group {mem} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_out/mem/data_in
add wave -noupdate -group {axis_out} -group {mem} -color LimeGreen -radix decimal /Conv_tb/dut/axis_out/mem/data_out

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 280
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {898 ns}
