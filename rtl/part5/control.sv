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
    input image_go, image_start, step,
    input [S_BITS-1:0] S,
    output logic win_valid,
    output logic memory_fetched,
    output logic [X_ADDR_BITS-1:0] x_addr [N]
);
    logic [R_BITS-1:0] row;
    logic [C_BITS-1:0] col;
    logic active;
    logic [31:0] col_next, row_next;
    logic fit_col, fit_row, is_last;
    genvar rr, cc;

    assign col_next = col + S;
    assign row_next = row + S;
    assign fit_col = (col_next + K) <= C;
    assign fit_row = (row_next + K) <= R;
    assign is_last = !(fit_col || fit_row);
    assign win_valid = active && step;
    assign memory_fetched = win_valid && is_last;

    generate
        for (rr = 0; rr < K; rr = rr + 1) begin : row_tap
            for (cc = 0; cc < K; cc = cc + 1) begin : col_tap
                assign x_addr[rr*K+cc] = (row + rr) * C + (col + cc);
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (reset) begin
            row <= '0;
            col <= '0;
            active <= 1'b0;
        end else if (image_start) begin
            row <= '0;
            col <= '0;
            active <= 1'b1;
        end else if (win_valid && !is_last) begin
            if (fit_col)
                col <= col_next[C_BITS-1:0];
            else begin
                row <= row_next[R_BITS-1:0];
                col <= '0;
            end
        end else if (memory_fetched) begin
            active <= 1'b0;
        end
    end
endmodule
