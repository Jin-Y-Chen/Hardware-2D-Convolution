onerror {resume}
quietly WaveActivateNextPane {} 0

# Colors: Cyan = address (in/out), Magenta = value, LimeGreen = output
# DUT: mac_pipe (PIPELINED=1)

# --- Clock / reset ---
add wave -noupdate -expand -group {Clock} -color Cyan /mac_tb/clk
add wave -noupdate -group {Clock} -color Cyan /mac_tb/reset

# --- Control ---
add wave -noupdate -expand -group {Control} -color Cyan /mac_tb/input_valid
add wave -noupdate -group {Control} -color Cyan /mac_tb/init_acc

# --- Inputs: Q = address, data = value ---
add wave -noupdate -expand -group {Inputs} -color Magenta -radix decimal /mac_tb/input0
add wave -noupdate -group {Inputs} -color Magenta -radix decimal /mac_tb/input1
add wave -noupdate -group {Inputs} -color Magenta -radix decimal /mac_tb/init_value
add wave -noupdate -group {Inputs} -color Cyan -radix unsigned /mac_tb/Q

# --- Outputs ---
add wave -noupdate -expand -group {Outputs} -color LimeGreen -radix decimal /mac_tb/out
add wave -noupdate -group {Outputs} -color LimeGreen -radix decimal /mac_tb/out_exp
add wave -noupdate -group {Outputs} -color LimeGreen -radix decimal /mac_tb/out_exp_d
add wave -noupdate -group {Outputs} -color LimeGreen -radix unsigned /mac_tb/errors

# --- DUT Multiply ---
add wave -noupdate -expand -group {DUT Multiply} -color Magenta -radix decimal /mac_tb/genblk1/dut/product
add wave -noupdate -group {DUT Multiply} -color Magenta -radix decimal /mac_tb/genblk1/dut/out_product
add wave -noupdate -group {DUT Multiply} -color Cyan /mac_tb/genblk1/dut/out_valid
add wave -noupdate -group {DUT Multiply} -color Cyan -radix unsigned /mac_tb/genblk1/dut/out1_Q

# --- DUT Accum ---
add wave -noupdate -expand -group {DUT Accum} -color Magenta -radix decimal /mac_tb/genblk1/dut/accum
add wave -noupdate -group {DUT Accum} -color Magenta -radix decimal /mac_tb/genblk1/dut/post_accum
add wave -noupdate -group {DUT Accum} -color Cyan -radix unsigned /mac_tb/genblk1/dut/out2_Q

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 248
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
