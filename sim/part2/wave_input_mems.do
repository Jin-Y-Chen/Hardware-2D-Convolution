onerror {resume}
quietly WaveActivateNextPane {} 0

# Colors: Cyan = address/control, Magenta = value, LimeGreen = output
# Groups follow module definition order; shared nets use the lower-level port.

# =============================================================================
# DUT ports / internals (Clock, AXIS, Status, Config, Read, FSM)
# =============================================================================
add wave -noupdate -expand -group {Clock} -color Cyan /input_mems_tb/dut/clk
add wave -noupdate -group {Clock} -color Cyan /input_mems_tb/dut/reset

add wave -noupdate -expand -group {AXIS} -color Magenta -radix hexadecimal /input_mems_tb/dut/AXIS_TDATA
add wave -noupdate -group {AXIS} -color Cyan /input_mems_tb/dut/AXIS_TVALID
add wave -noupdate -group {AXIS} -color Cyan -radix hexadecimal /input_mems_tb/dut/AXIS_TUSER
add wave -noupdate -group {AXIS} -color LimeGreen /input_mems_tb/dut/AXIS_TREADY

add wave -noupdate -expand -group {Status} -color LimeGreen /input_mems_tb/dut/inputs_loaded
add wave -noupdate -group {Status} -color Cyan /input_mems_tb/dut/compute_finished

add wave -noupdate -expand -group {Config} -color Cyan -radix unsigned /input_mems_tb/dut/S
add wave -noupdate -group {Config} -color Magenta -radix decimal /input_mems_tb/dut/B
add wave -noupdate -group {Config} -color Cyan -radix unsigned /input_mems_tb/dut/Q

# Read addresses; X_data/W_data shown as memory data_out below
add wave -noupdate -expand -group {Read} -color Cyan -radix hexadecimal /input_mems_tb/dut/X_read_addr
add wave -noupdate -group {Read} -color Cyan -radix hexadecimal /input_mems_tb/dut/W_read_addr

add wave -noupdate -expand -group {FSM} -color Cyan /input_mems_tb/dut/state
add wave -noupdate -group {FSM} -color Cyan /input_mems_tb/dut/next_state
add wave -noupdate -group {FSM} -color Cyan /input_mems_tb/dut/new_W
add wave -noupdate -group {FSM} -color Cyan /input_mems_tb/dut/rst_addr
add wave -noupdate -group {FSM} -color Cyan /input_mems_tb/dut/check_once

# =============================================================================
# counter address_counter (ports in declaration order)
# mem_addr is the same net as prev_count/new_count — show counter only
# =============================================================================
add wave -noupdate -expand -group {address_counter} -color Cyan /input_mems_tb/dut/address_counter/clk
add wave -noupdate -group {address_counter} -color Cyan /input_mems_tb/dut/address_counter/reset
add wave -noupdate -group {address_counter} -color Cyan /input_mems_tb/dut/address_counter/inc_en
add wave -noupdate -group {address_counter} -color Cyan -radix hexadecimal /input_mems_tb/dut/address_counter/prev_count
add wave -noupdate -group {address_counter} -color Cyan -radix hexadecimal /input_mems_tb/dut/address_counter/new_count

# =============================================================================
# memory W_memory (ports in declaration order; W_data == data_out)
# =============================================================================
add wave -noupdate -expand -group {W_memory} -color Cyan /input_mems_tb/dut/W_memory/clk
add wave -noupdate -group {W_memory} -color Cyan /input_mems_tb/dut/W_memory/wr_en
add wave -noupdate -group {W_memory} -color Cyan -radix hexadecimal /input_mems_tb/dut/W_memory/addr
add wave -noupdate -group {W_memory} -color Magenta -radix hexadecimal /input_mems_tb/dut/W_memory/data_in
add wave -noupdate -group {W_memory} -color LimeGreen -radix decimal /input_mems_tb/dut/W_memory/data_out
add wave -noupdate -group {W_memory} -color Magenta -radix hexadecimal /input_mems_tb/dut/W_memory/mem

# =============================================================================
# memory X_memory (ports in declaration order; X_data == data_out)
# =============================================================================
add wave -noupdate -expand -group {X_memory} -color Cyan /input_mems_tb/dut/X_memory/clk
add wave -noupdate -group {X_memory} -color Cyan /input_mems_tb/dut/X_memory/wr_en
add wave -noupdate -group {X_memory} -color Cyan -radix hexadecimal /input_mems_tb/dut/X_memory/addr
add wave -noupdate -group {X_memory} -color Magenta -radix hexadecimal /input_mems_tb/dut/X_memory/data_in
add wave -noupdate -group {X_memory} -color LimeGreen -radix decimal /input_mems_tb/dut/X_memory/data_out
add wave -noupdate -group {X_memory} -color Magenta -radix hexadecimal /input_mems_tb/dut/X_memory/mem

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
WaveRestoreZoom {0 ns} {901 ns}
