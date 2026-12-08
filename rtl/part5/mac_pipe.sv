// One registered multiply. K*K of these run in parallel.
module mac_tap #(
    parameter W = 8
) (
    input clk, reset, step,
    input signed [W-1:0] a, b,
    output logic signed [2*W-1:0] p
);
    always_ff @(posedge clk) begin
        if (reset)
            p <= '0;
        else if (step)
            p <= a * b;
    end
endmodule

// One registered sum of a pair. Every level of the adder tree is this module.
module pair_sum #(
    parameter ACCW = 24
) (
    input clk, reset, step,
    input signed [ACCW-1:0] a, b,
    output logic signed [ACCW-1:0] s
);
    always_ff @(posedge clk) begin
        if (reset)
            s <= '0;
        else if (step)
            s <= a + b;
    end
endmodule

// K*K multipliers, then a pairwise adder tree, then shift and saturate.
module mac_array #(
    parameter WIDTH = 24,
    parameter K     = 9,
    parameter ACCW  = 54,
    localparam P = K * K,
    localparam signed [ACCW-1:0] MAXOUT = (1 <<< (WIDTH-1)) - 1,
    localparam signed [ACCW-1:0] MINOUT = -(1 <<< (WIDTH-1)),
    // Values entering each level of the tree. The last count is 1.
    localparam integer C0 = P,
    localparam integer C1 = (C0 + 1) / 2,
    localparam integer C2 = (C1 + 1) / 2,
    localparam integer C3 = (C2 + 1) / 2,
    localparam integer C4 = (C3 + 1) / 2,
    localparam integer C5 = (C4 + 1) / 2,
    localparam integer C6 = (C5 + 1) / 2,
    localparam integer C7 = (C6 + 1) / 2,
    localparam integer C8 = (C7 + 1) / 2,
    localparam integer C9 = (C8 + 1) / 2,
    localparam integer C10 = (C9 + 1) / 2,
    localparam integer C11 = (C10 + 1) / 2,
    localparam integer C12 = (C11 + 1) / 2,
    localparam integer HOP_N [0:12] = '{C0, C1, C2, C3, C4, C5, C6, C7, C8, C9, C10, C11, C12},
    localparam integer STAGES =
        (C0 <= 1) ? 0 :
        (C1 <= 1) ? 1 :
        (C2 <= 1) ? 2 :
        (C3 <= 1) ? 3 :
        (C4 <= 1) ? 4 :
        (C5 <= 1) ? 5 :
        (C6 <= 1) ? 6 :
        (C7 <= 1) ? 7 :
        (C8 <= 1) ? 8 :
        (C9 <= 1) ? 9 :
        (C10 <= 1) ? 10 :
        (C11 <= 1) ? 11 : 12,
    localparam integer DLY = (STAGES == 0) ? 1 : STAGES
) (
    input clk, reset, step,
    input signed [WIDTH-1:0] x_in [P],
    input signed [WIDTH-1:0] w_in [P],
    input signed [WIDTH-1:0] bias,
    input [6:0] Q,
    input in_valid,
    output logic signed [WIDTH-1:0] out,
    output logic out_valid
);
    logic signed [WIDTH-1:0] x_r [P];
    logic signed [WIDTH-1:0] w_r [P];
    logic signed [2*WIDTH-1:0] prod [P];
    logic signed [WIDTH-1:0] bias_r, bias_r2;
    logic [6:0] q_r, q_r2;
    logic v_r, v_r2;
    // hop[0] is the products. hop[STAGES] is their sum.
    logic signed [ACCW-1:0] hop [0:STAGES][0:P-1];
    // Bias, shift, and valid travel beside the tree so they arrive with the sum.
    logic signed [WIDTH-1:0] bias_pipe [DLY];
    logic [6:0] q_pipe [DLY];
    logic v_pipe [DLY];
    logic signed [WIDTH-1:0] bias_aln;
    logic [6:0] q_aln;
    logic v_aln;
    logic signed [ACCW-1:0] sum_c, sum_q;
    logic [6:0] q_q;
    genvar i, lv, p;

    // Hold the window in registers before the multipliers.
    always_ff @(posedge clk) begin
        if (reset)
            v_r <= 1'b0;
        else if (step) begin
            for (int n = 0; n < P; n = n + 1) begin
                x_r[n] <= x_in[n];
                w_r[n] <= w_in[n];
            end
            bias_r <= bias;
            q_r <= Q;
            v_r <= in_valid;
        end
    end

    generate
        for (i = 0; i < P; i = i + 1) begin : loopName
            mac_tap #(.W(WIDTH)) s (
                .clk(clk), .reset(reset), .step(step),
                .a(x_r[i]), .b(w_r[i]),
                .p(prod[i])
            );
        end
    endgenerate

    // Bias and valid line up with the registered products.
    always_ff @(posedge clk) begin
        if (reset)
            v_r2 <= 1'b0;
        else if (step) begin
            bias_r2 <= bias_r;
            q_r2 <= q_r;
            v_r2 <= v_r;
        end
    end

    generate
        for (p = 0; p < P; p = p + 1) begin : hop_in
            assign hop[0][p] = signed'(prod[p]);
        end
    endgenerate

    // Adder tree: each level pairs the values from the level above.
    generate
        for (lv = 0; lv < STAGES; lv = lv + 1) begin : adder_tree
            for (p = 0; p < (HOP_N[lv] / 2); p = p + 1) begin : pair
                pair_sum #(.ACCW(ACCW)) u (
                    .clk(clk), .reset(reset), .step(step),
                    .a(hop[lv][2*p]),
                    .b(hop[lv][2*p+1]),
                    .s(hop[lv+1][p])
                );
            end
            // Odd count: register the leftover so it stays in step with the pairs.
            if ((HOP_N[lv] % 2) != 0) begin : odd
                always_ff @(posedge clk) begin
                    if (reset)
                        hop[lv+1][HOP_N[lv] / 2] <= '0;
                    else if (step)
                        hop[lv+1][HOP_N[lv] / 2] <= hop[lv][HOP_N[lv] - 1];
                end
            end
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (reset) begin
            for (int n = 0; n < DLY; n = n + 1)
                v_pipe[n] <= 1'b0;
        end else if (step && STAGES != 0) begin
            bias_pipe[0] <= bias_r2;
            q_pipe[0] <= q_r2;
            v_pipe[0] <= v_r2;
            for (int n = 1; n < STAGES; n = n + 1) begin
                bias_pipe[n] <= bias_pipe[n-1];
                q_pipe[n] <= q_pipe[n-1];
                v_pipe[n] <= v_pipe[n-1];
            end
        end
    end

    generate
        if (STAGES == 0) begin : flat
            assign bias_aln = bias_r2;
            assign q_aln = q_r2;
            assign v_aln = v_r2;
        end else begin : piped
            assign bias_aln = bias_pipe[STAGES-1];
            assign q_aln = q_pipe[STAGES-1];
            assign v_aln = v_pipe[STAGES-1];
        end
    endgenerate

    // The tree summed the products. Add the bias on the aligned cycle.
    assign sum_c = hop[STAGES][0] + ACCW'(bias_aln);

    always_ff @(posedge clk) begin
        if (reset) begin
            sum_q <= '0;
            q_q <= '0;
            out_valid <= 1'b0;
        end else if (step) begin
            sum_q <= sum_c;
            q_q <= q_aln;
            out_valid <= v_aln;
        end
    end

    always_comb begin
        if ((sum_q >>> q_q) > MAXOUT)
            out = signed'(MAXOUT[WIDTH-1:0]);
        else if ((sum_q >>> q_q) < MINOUT)
            out = signed'(MINOUT[WIDTH-1:0]);
        else
            out = signed'((sum_q >>> q_q));
    end
endmodule
