// One window per cycle. The K*K addresses of that window are presented together.
module control #(
    parameter WIDTH = 16,
    parameter R = 16,
    parameter C = 16,
    parameter K = 3,
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam R_BITS = $clog2(R),
    localparam C_BITS = $clog2(C),
    localparam MAXS = ((R > C) ? R : C) - K + 1,
    localparam S_BITS = $clog2(MAXS+1),
    localparam N = K * K
) (
    input clk, reset,
    input en, image_start, stall_bar, // en is unused; image_start arms the walk
    input [S_BITS-1:0] S,
    output logic input_valid,
    output logic memory_fetched,
    output logic [X_ADDR_BITS-1:0] X_read_addr [N]
);
    logic [R_BITS-1:0] row;
    logic [C_BITS-1:0] col;
    logic active;
    logic [31:0] col_next, row_next;
    logic fit_col, fit_row, is_last;
    genvar rr, cc;

    assign col_next = col + S; // S==0 repeats this column forever; a fitting window never becomes last
    assign row_next = row + S;
    assign fit_col = (col_next + K) <= C;
    assign fit_row = (row_next + K) <= R;
    assign is_last = !(fit_col || fit_row);
    assign input_valid = active && stall_bar; // stall_bar low holds row and col; this window stays on X_read_addr
    assign memory_fetched = input_valid && is_last; // a stalled last window is not released

    // One X address per stored pair: row-major offset from the window origin (row, col).
    generate
        for (rr = 0; rr < K; rr = rr + 1) begin : row_tap
            for (cc = 0; cc < K; cc = cc + 1) begin : col_tap
                assign X_read_addr[rr*K+cc] = (row + rr) * C + (col + cc);
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (reset) begin
            row <= '0;
            col <= '0;
            active <= 1'b0; // no window until image_start
        end else if (image_start) begin // wins over the stride and over memory_fetched; a bank ready on the last window starts at row 0
            row <= '0;
            col <= '0;
            active <= 1'b1;
        end else if (input_valid && !is_last) begin // only step when this window was issued and another fits
            if (fit_col)
                col <= col_next[C_BITS-1:0]; // one stride right in the same row
            else begin
                row <= row_next[R_BITS-1:0]; // one stride down; column returns to 0
                col <= '0;
            end
        end else if (memory_fetched) begin
            active <= 1'b0; // last window issued; wait for the next image_start
        end
    end
endmodule
