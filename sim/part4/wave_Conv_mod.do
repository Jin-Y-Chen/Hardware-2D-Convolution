onerror {resume}
quietly WaveActivateNextPane {} 0

# Colors: Cyan = address/control, Magenta = value, LimeGreen = output
# Part4 Conv_mod — one copy of each net; lower-level port preferred.

# --- Clock / scoreboard ---
add wave -noupdate -expand -group {Clock} -color Cyan /Conv_tb/clk
add wave -noupdate -group {Clock} -color Cyan /Conv_tb/reset
add wave -noupdate -expand -group {Status} -color LimeGreen -radix unsigned /Conv_tb/errors
add wave -noupdate -group {Status} -color Cyan -radix unsigned /Conv_tb/cycle_count

# --- FSM_ctrl (walk); S / image_start / stall from axis_in & axis_out ---
add wave -noupdate -expand -group {FSM_ctrl} -group {Control} -color Cyan /Conv_tb/dut/FSM_ctrl/input_valid
add wave -noupdate -group {FSM_ctrl} -group {Control} -color LimeGreen /Conv_tb/dut/FSM_ctrl/memory_fetched
add wave -noupdate -expand -group {FSM_ctrl} -group {Walk} -color Cyan -radix unsigned /Conv_tb/dut/FSM_ctrl/row
add wave -noupdate -group {FSM_ctrl} -group {Walk} -color Cyan -radix unsigned /Conv_tb/dut/FSM_ctrl/col
add wave -noupdate -group {FSM_ctrl} -group {Walk} -color Cyan /Conv_tb/dut/FSM_ctrl/active
add wave -noupdate -group {FSM_ctrl} -group {Walk} -color Cyan /Conv_tb/dut/FSM_ctrl/fit_col
add wave -noupdate -group {FSM_ctrl} -group {Walk} -color Cyan /Conv_tb/dut/FSM_ctrl/fit_row
add wave -noupdate -group {FSM_ctrl} -group {Walk} -color Cyan /Conv_tb/dut/FSM_ctrl/is_last
add wave -noupdate -expand -group {FSM_ctrl} -group {Read} -color Cyan -radix hexadecimal /Conv_tb/dut/FSM_ctrl/X_read_addr

# --- axis_in ---
add wave -noupdate -expand -group {axis_in} -group {AXIS} -color Magenta -radix hexadecimal /Conv_tb/dut/axis_in/AXIS_TDATA
add wave -noupdate -group {axis_in} -group {AXIS} -color Cyan /Conv_tb/dut/axis_in/AXIS_TVALID
add wave -noupdate -group {axis_in} -group {AXIS} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/AXIS_TUSER
add wave -noupdate -group {axis_in} -group {AXIS} -color LimeGreen /Conv_tb/dut/axis_in/AXIS_TREADY
add wave -noupdate -expand -group {axis_in} -group {Status} -color LimeGreen /Conv_tb/dut/axis_in/image_go
add wave -noupdate -group {axis_in} -group {Status} -color Cyan /Conv_tb/dut/axis_in/image_start
add wave -noupdate -group {axis_in} -group {Status} -color Cyan /Conv_tb/dut/axis_in/compute_finished
add wave -noupdate -group {axis_in} -group {Status} -color LimeGreen /Conv_tb/dut/axis_in/inputs_loaded
add wave -noupdate -expand -group {axis_in} -group {Config} -color Cyan -radix unsigned /Conv_tb/dut/axis_in/S
add wave -noupdate -group {axis_in} -group {Config} -color Magenta -radix decimal /Conv_tb/dut/axis_in/B
add wave -noupdate -group {axis_in} -group {Config} -color Cyan -radix unsigned /Conv_tb/dut/axis_in/Q
add wave -noupdate -expand -group {axis_in} -group {Data} -color LimeGreen -radix decimal /Conv_tb/dut/axis_in/X_data
add wave -noupdate -group {axis_in} -group {Data} -color LimeGreen -radix decimal /Conv_tb/dut/axis_in/W_data
add wave -noupdate -expand -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/state
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/next_state
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/new_W
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/rst_addr
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/loading_new_w
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/have_w
add wave -noupdate -group {axis_in} -group {FSM} -color Cyan /Conv_tb/dut/axis_in/commit
add wave -noupdate -expand -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/rd_x
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/rd_w
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/wr_x
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/wr_w
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/x_full0
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/x_full1
add wave -noupdate -group {axis_in} -group {Banks} -color Cyan /Conv_tb/dut/axis_in/last_w
add wave -noupdate -expand -group {axis_in} -group {address_counter} -color Cyan /Conv_tb/dut/axis_in/address_counter/inc_en
add wave -noupdate -group {axis_in} -group {address_counter} -color Cyan -radix hexadecimal /Conv_tb/dut/axis_in/address_counter/new_count

# --- mac_unit (Pipe X_input0/W_input1/B1/Q1 == these inputs) ---
add wave -noupdate -expand -group {mac_unit} -group {Control} -color Cyan /Conv_tb/dut/mac_unit/input_valid
add wave -noupdate -expand -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/input0
add wave -noupdate -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/input1
add wave -noupdate -group {mac_unit} -group {Inputs} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/init_value
add wave -noupdate -group {mac_unit} -group {Inputs} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/Q
add wave -noupdate -expand -group {mac_unit} -group {Outputs} -color LimeGreen -radix decimal /Conv_tb/dut/mac_unit/out
add wave -noupdate -group {mac_unit} -group {Outputs} -color LimeGreen /Conv_tb/dut/mac_unit/y_valid
add wave -noupdate -expand -group {mac_unit} -group {Align} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/bias_aligned
add wave -noupdate -group {mac_unit} -group {Align} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/shift_aligned
add wave -noupdate -group {mac_unit} -group {Align} -color Cyan /Conv_tb/dut/mac_unit/valid_aligned
add wave -noupdate -expand -group {mac_unit} -group {Multiply} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/product
add wave -noupdate -expand -group {mac_unit} -group {Reduce} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/product_array
add wave -noupdate -group {mac_unit} -group {Reduce} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/sum_with_bias
add wave -noupdate -group {mac_unit} -group {Reduce} -color Magenta -radix decimal /Conv_tb/dut/mac_unit/sum_reg
add wave -noupdate -group {mac_unit} -group {Reduce} -color Cyan -radix unsigned /Conv_tb/dut/mac_unit/shift_reg

# --- axis_out (stall_bar == IN_AXIS_TREADY; OUT_* == TB OUTPUT_*) ---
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
