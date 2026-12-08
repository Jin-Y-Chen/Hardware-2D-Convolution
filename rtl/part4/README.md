part 4 of the project

stall_bar is the FIFO ready. Low holds the window and every MAC register, or the sums already in product_array are dropped.

image_go is wired to control as en and is not read there. image_start arms the walk, and it wins over memory_fetched.

S == 0 never leaves a window that still fits. A reused-weight image does not resample S or Q; it points at last_w.

The image read is combinational and does not forward a write. The bank being written must not be the bank being read.